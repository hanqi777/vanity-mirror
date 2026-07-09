@preconcurrency import AVFoundation
import CoreGraphics
import CoreImage
import Foundation
import UIKit

enum CameraAuthorizationState: Equatable {
    case notDetermined
    case denied
    case authorized
    case restricted
}

protocol CameraSessionControlling: AnyObject {
    var authorizationState: CameraAuthorizationState { get }
    var isMirroredPreviewEnabled: Bool { get }
    var previewLayer: AVCaptureVideoPreviewLayer? { get }

    func refreshAuthorizationState()
    func requestAccessIfNeeded() async
    func startSession()
    func stopSession()
    func setZoomPreset(_ preset: ZoomPreset) async throws
    func setZoomFactor(_ factor: CGFloat) async throws
    func captureFrozenFrame() async throws -> CGImage
}

struct CameraSessionConfiguration {
    static let preferredSharpZoomProductCap: CGFloat = 6
    static let preferredSessionPresets: [AVCaptureSession.Preset] = [
        .hd4K3840x2160,
        .photo,
        .high
    ]
    static let preferredFrontDeviceTypes: [AVCaptureDevice.DeviceType] = [
        .builtInTrueDepthCamera,
        .builtInWideAngleCamera
    ]

    static func preferredFrontDevice() -> AVCaptureDevice? {
        let discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: preferredFrontDeviceTypes,
            mediaType: .video,
            position: .front
        )

        return discoverySession.devices.first
    }

    static func bestFormat(for device: AVCaptureDevice) -> AVCaptureDevice.Format? {
        device.formats
            .filter { format in
                format.videoSupportedFrameRateRanges.contains { $0.maxFrameRate >= 30 }
            }
            .max { lhs, rhs in
                score(for: lhs) < score(for: rhs)
            }
    }

    static func recommendedSharpZoomFactor(
        maxAvailableZoom: CGFloat,
        upscaleThreshold: CGFloat?
    ) -> CGFloat {
        let boundedAvailableZoom = max(1, maxAvailableZoom)
        let boundedThreshold = upscaleThreshold.map { min(max($0, 1), boundedAvailableZoom) }
        let productCap = min(preferredSharpZoomProductCap, boundedAvailableZoom)

        if let boundedThreshold, boundedThreshold > 1 {
            return min(boundedThreshold, productCap)
        }

        return productCap
    }

    private static func score(for format: AVCaptureDevice.Format) -> Int64 {
        let dimensions = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
        let area = Int64(dimensions.width) * Int64(dimensions.height)
        let zoomHeadroom = Int64(format.videoMaxZoomFactor * 100)
        return area * 1_000 + zoomHeadroom
    }
}

final class CameraSessionController: NSObject, CameraSessionControlling {
    private enum CameraError: LocalizedError {
        case zoomUnavailable
        case frameUnavailable

        var errorDescription: String? {
            switch self {
            case .zoomUnavailable:
                return "Front camera zoom is unavailable."
            case .frameUnavailable:
                return "No frame is available yet."
            }
        }
    }

    private static let ciContext = CIContext()

    let session = AVCaptureSession()
    let previewLayer: AVCaptureVideoPreviewLayer?
    private(set) var authorizationState: CameraAuthorizationState
    let isMirroredPreviewEnabled = true

    private let sessionQueue = DispatchQueue(label: "VanityMirror.CameraSession")
    private let videoOutputQueue = DispatchQueue(label: "VanityMirror.CameraFrames")
    private let videoOutput = AVCaptureVideoDataOutput()
    private var configuredDevice: AVCaptureDevice?
    private var isConfigured = false
    private var latestFrameImage: CGImage?
    private let latestFrameImageLock = NSLock()
    private let usesFallbackPreview: Bool

    init(previewLayer: AVCaptureVideoPreviewLayer? = CameraSessionController.makeDefaultPreviewLayer()) {
        self.previewLayer = previewLayer
        authorizationState = CameraSessionController.initialAuthorizationState()
        usesFallbackPreview = previewLayer == nil
        super.init()
        self.previewLayer?.session = session
        self.previewLayer?.videoGravity = .resizeAspectFill
        applyMirroringIfPossible()
    }

    static func makePreviewlessStub() -> CameraSessionController {
        CameraSessionController(previewLayer: nil)
    }

    static func previewAlignedFrozenFrame(from image: CGImage, mirrored: Bool) -> CGImage {
        var ciImage = CIImage(cgImage: image).oriented(.right)

        if mirrored {
            let width = ciImage.extent.width
            let mirrorTransform = CGAffineTransform(scaleX: -1, y: 1)
                .translatedBy(x: -width, y: 0)
            ciImage = ciImage.transformed(by: mirrorTransform)
        }

        let bounds = ciImage.extent.integral
        return Self.ciContext.createCGImage(ciImage, from: bounds) ?? image
    }

    func requestAccessIfNeeded() async {
        if usesFallbackPreview {
            authorizationState = .authorized
            return
        }

        refreshAuthorizationState()

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            authorizationState = granted ? .authorized : .denied
        default:
            break
        }
    }

    func refreshAuthorizationState() {
        if usesFallbackPreview {
            authorizationState = .authorized
            return
        }

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            authorizationState = .authorized
        case .denied:
            authorizationState = .denied
        case .restricted:
            authorizationState = .restricted
        case .notDetermined:
            authorizationState = .notDetermined
        @unknown default:
            authorizationState = .denied
        }
    }

    func startSession() {
        guard authorizationState == .authorized, !usesFallbackPreview else { return }

        configureSessionIfNeeded()
        sessionQueue.async { [session] in
            guard !session.isRunning else { return }
            session.startRunning()
        }
    }

    func stopSession() {
        guard !usesFallbackPreview else { return }

        sessionQueue.async { [session] in
            guard session.isRunning else { return }
            session.stopRunning()
        }
    }

    func setZoomPreset(_ preset: ZoomPreset) async throws {
        try await setZoomFactor(preset.cameraZoomFactor)
    }

    func setZoomFactor(_ factor: CGFloat) async throws {
        let device = try await configuredDeviceForZoom()

        try await withCheckedThrowingContinuation { continuation in
            sessionQueue.async {
                do {
                    try device.lockForConfiguration()
                    let maxZoom = CameraSessionConfiguration.recommendedSharpZoomFactor(
                        maxAvailableZoom: device.activeFormat.videoMaxZoomFactor,
                        upscaleThreshold: device.activeFormat.videoZoomFactorUpscaleThreshold
                    )
                    device.videoZoomFactor = min(max(factor, 1), maxZoom)
                    device.unlockForConfiguration()
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func captureFrozenFrame() async throws -> CGImage {
        if let latestFrameImage = synchronizedLatestFrameImage() {
            return latestFrameImage
        }

        if usesFallbackPreview {
            return Self.makeFallbackFrameImage()
        }

        throw CameraError.frameUnavailable
    }
}

private extension CameraSessionController {
    static func makeDefaultPreviewLayer() -> AVCaptureVideoPreviewLayer? {
        #if targetEnvironment(simulator)
        return nil
        #else
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            return nil
        }
        return AVCaptureVideoPreviewLayer()
        #endif
    }

    static func initialAuthorizationState() -> CameraAuthorizationState {
        #if targetEnvironment(simulator)
        return .authorized
        #else
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            return .authorized
        }

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return .authorized
        case .denied:
            return .denied
        case .restricted:
            return .restricted
        case .notDetermined:
            return .notDetermined
        @unknown default:
            return .denied
        }
        #endif
    }

    func configureSessionIfNeeded() {
        guard !isConfigured else { return }
        isConfigured = true

        sessionQueue.async { [weak self] in
            guard let self else { return }

            session.beginConfiguration()
            if let preset = CameraSessionConfiguration.preferredSessionPresets.first(where: { self.session.canSetSessionPreset($0) }) {
                session.sessionPreset = preset
            }

            defer {
                session.commitConfiguration()
                applyMirroringIfPossible()
            }

            guard let device = CameraSessionConfiguration.preferredFrontDevice() else {
                return
            }

            do {
                try configureMirrorDevice(device)
            } catch {
                return
            }

            do {
                let input = try AVCaptureDeviceInput(device: device)
                if session.canAddInput(input) {
                    session.addInput(input)
                    configuredDevice = device
                }
            } catch {
                return
            }

            videoOutput.alwaysDiscardsLateVideoFrames = true
            videoOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
            videoOutput.setSampleBufferDelegate(self, queue: videoOutputQueue)

            if session.canAddOutput(videoOutput) {
                session.addOutput(videoOutput)
            }

            if let connection = videoOutput.connection(with: .video) {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = isMirroredPreviewEnabled
                applyPortraitRotation(to: connection)
            }
        }
    }

    func configuredDeviceForZoom() async throws -> AVCaptureDevice {
        if usesFallbackPreview {
            throw CameraError.zoomUnavailable
        }

        configureSessionIfNeeded()

        for _ in 0..<20 {
            if let configuredDevice {
                return configuredDevice
            }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        throw CameraError.zoomUnavailable
    }

    func configureMirrorDevice(_ device: AVCaptureDevice) throws {
        try device.lockForConfiguration()
        defer { device.unlockForConfiguration() }

        if let bestFormat = CameraSessionConfiguration.bestFormat(for: device) {
            device.activeFormat = bestFormat
        }

        if device.isFocusModeSupported(.continuousAutoFocus) {
            device.focusMode = .continuousAutoFocus
        }

        if device.isExposureModeSupported(.continuousAutoExposure) {
            device.exposureMode = .continuousAutoExposure
        }

        if device.isWhiteBalanceModeSupported(.continuousAutoWhiteBalance) {
            device.whiteBalanceMode = .continuousAutoWhiteBalance
        }

        if device.isSmoothAutoFocusSupported {
            device.isSmoothAutoFocusEnabled = true
        }

        if device.isLowLightBoostSupported {
            device.automaticallyEnablesLowLightBoostWhenAvailable = true
        }
    }

    func applyMirroringIfPossible() {
        guard let connection = previewLayer?.connection else { return }
        connection.automaticallyAdjustsVideoMirroring = false
        connection.isVideoMirrored = isMirroredPreviewEnabled
        applyPortraitRotation(to: connection)
    }

    func applyPortraitRotation(to connection: AVCaptureConnection) {
        if #available(iOS 17.0, *) {
            if connection.isVideoRotationAngleSupported(90) {
                connection.videoRotationAngle = 90
            }
        } else if connection.isVideoOrientationSupported {
            connection.videoOrientation = .portrait
        }
    }

    func synchronizedLatestFrameImage() -> CGImage? {
        latestFrameImageLock.lock()
        defer { latestFrameImageLock.unlock() }
        return latestFrameImage
    }

    static func makeFallbackFrameImage() -> CGImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 720, height: 960))
        let image = renderer.image { context in
            let rect = CGRect(origin: .zero, size: CGSize(width: 720, height: 960))
            UIColor(white: 0.11, alpha: 1).setFill()
            context.fill(rect)

            UIColor(white: 0.18, alpha: 1).setFill()
            context.fill(CGRect(x: 56, y: 72, width: 608, height: 816))

            UIColor.white.withAlphaComponent(0.9).setStroke()
            context.cgContext.setLineWidth(10)
            context.cgContext.strokeEllipse(in: CGRect(x: 220, y: 210, width: 280, height: 280))

            UIColor.white.withAlphaComponent(0.35).setFill()
            context.fill(CGRect(x: 208, y: 580, width: 304, height: 22))
            context.fill(CGRect(x: 248, y: 632, width: 224, height: 22))
        }

        return image.cgImage!
    }
}

extension CameraSessionController: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let bounds = CGRect(x: 0, y: 0, width: CVPixelBufferGetWidth(pixelBuffer), height: CVPixelBufferGetHeight(pixelBuffer))

        guard let cgImage = Self.ciContext.createCGImage(ciImage, from: bounds) else { return }
        let alignedImage = Self.previewAlignedFrozenFrame(from: cgImage, mirrored: isMirroredPreviewEnabled)
        latestFrameImageLock.lock()
        latestFrameImage = alignedImage
        latestFrameImageLock.unlock()
    }
}
