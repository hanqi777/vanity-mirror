import AVFoundation
import CoreGraphics
import SwiftUI
import UIKit

@MainActor
final class MirrorWorkspaceViewModel: ObservableObject {
    @Published private(set) var workspaceState = MirrorWorkspaceState()
    @Published private(set) var cameraAuthorizationState: CameraAuthorizationState = .notDetermined

    private let camera: CameraSessionControlling
    private let lighting: LightingEngineType
    private let brightness: BrightnessControlling
    private var settings: SettingsStoreType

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

    func handleScenePhaseChange(_ phase: ScenePhase) {
        guard phase != .active else { return }
        workspaceState.isFrozen = false
        workspaceState.markup.removeAll()
        brightness.restoreIfNeeded()
        camera.stopSession()
    }

    func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    func selectZoom(_ preset: ZoomPreset) {
        workspaceState.zoomPreset = preset
        settings.defaultZoomPreset = preset
    }

    func selectLightingPreset(_ preset: LightingPreset) {
        workspaceState.activeLightingPreset = preset
        settings.defaultLightingPreset = preset
    }

    func setRemembersLastWorkspaceState(_ remembers: Bool) {
        settings.remembersLastWorkspaceState = remembers
    }

    var remembersLastWorkspaceState: Bool {
        settings.remembersLastWorkspaceState
    }

    func updateLightingIntensity(_ value: Double) {
        workspaceState.lightingIntensity = value
        if value > 0 {
            brightness.applyTemporaryBrightness(CGFloat(value))
        }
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
