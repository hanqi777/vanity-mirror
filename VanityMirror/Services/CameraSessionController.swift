import AVFoundation
import CoreGraphics
import Foundation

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

    func requestAccessIfNeeded() async
    func startSession()
    func stopSession()
    func setZoomPreset(_ preset: ZoomPreset) async throws
    func captureFrozenFrame() async throws -> CGImage
}

final class CameraSessionController: NSObject, CameraSessionControlling {
    let session = AVCaptureSession()
    let previewLayer: AVCaptureVideoPreviewLayer?
    private(set) var authorizationState: CameraAuthorizationState = .notDetermined
    let isMirroredPreviewEnabled = true

    init(previewLayer: AVCaptureVideoPreviewLayer? = AVCaptureVideoPreviewLayer()) {
        self.previewLayer = previewLayer
        super.init()
        self.previewLayer?.session = session
        self.previewLayer?.videoGravity = .resizeAspectFill
        self.previewLayer?.connection?.automaticallyAdjustsVideoMirroring = false
        self.previewLayer?.connection?.isVideoMirrored = true
    }

    static func makePreviewlessStub() -> CameraSessionController {
        CameraSessionController(previewLayer: nil)
    }

    func requestAccessIfNeeded() async {}

    func startSession() {}

    func stopSession() {}

    func setZoomPreset(_ preset: ZoomPreset) async throws {}

    func captureFrozenFrame() async throws -> CGImage {
        throw NSError(domain: "CameraSessionController.stub", code: 1)
    }
}
