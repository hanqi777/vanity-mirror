import AVFoundation
import CoreGraphics
import SwiftUI

@MainActor
final class MirrorWorkspaceViewModel: ObservableObject {
    @Published private(set) var workspaceState = MirrorWorkspaceState()
    @Published private(set) var cameraAuthorizationState: CameraAuthorizationState = .notDetermined

    private let camera: CameraSessionControlling
    private let lighting: LightingEngineType
    private let brightness: BrightnessControlling
    private let settings: SettingsStoreType

    init(
        camera: CameraSessionControlling,
        lighting: LightingEngineType,
        brightness: BrightnessControlling,
        settings: SettingsStoreType
    ) {
        self.camera = camera
        self.lighting = lighting
        self.brightness = brightness
        self.settings = settings
        workspaceState.zoomPreset = settings.defaultZoomPreset
        workspaceState.activeLightingPreset = settings.defaultLightingPreset
    }

    var previewLayer: AVCaptureVideoPreviewLayer? {
        camera.previewLayer
    }

    func onAppear() {
        cameraAuthorizationState = camera.authorizationState
        camera.startSession()
    }

    func selectZoom(_ preset: ZoomPreset) {
        workspaceState.zoomPreset = preset
    }

    func selectLightingPreset(_ preset: LightingPreset) {
        workspaceState.activeLightingPreset = preset
    }

    func updateLightingIntensity(_ value: Double) {
        workspaceState.lightingIntensity = value
    }

    func toggleFreeze() async {
        workspaceState.isFrozen.toggle()
        if !workspaceState.isFrozen {
            workspaceState.markup.removeAll()
        }
    }

    func addPointMarkup(x: CGFloat, y: CGFloat) {
        guard workspaceState.isFrozen else { return }
        workspaceState.markup.append(
            FrozenMarkup(id: UUID(), normalizedX: x, normalizedY: y, tool: .point)
        )
    }

    func addShortLabelMarkup(text: String, x: CGFloat, y: CGFloat) {
        guard workspaceState.isFrozen else { return }
        workspaceState.markup.append(
            FrozenMarkup(id: UUID(), normalizedX: x, normalizedY: y, tool: .shortLabel(text: text))
        )
    }
}
