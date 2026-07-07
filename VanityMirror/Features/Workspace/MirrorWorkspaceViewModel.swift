import AVFoundation
import CoreGraphics
import SwiftUI
import UIKit

@MainActor
final class MirrorWorkspaceViewModel: ObservableObject {
    @Published private(set) var workspaceState = MirrorWorkspaceState()
    @Published private(set) var cameraAuthorizationState: CameraAuthorizationState = .notDetermined
    @Published private(set) var defaultZoomPreset: ZoomPreset
    @Published private(set) var defaultLightingPreset: LightingPreset
    @Published private(set) var remembersLastWorkspaceState: Bool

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
        defaultZoomPreset = settings.defaultZoomPreset
        defaultLightingPreset = settings.defaultLightingPreset
        remembersLastWorkspaceState = settings.remembersLastWorkspaceState
        workspaceState.zoomPreset = defaultZoomPreset
        workspaceState.activeLightingPreset = defaultLightingPreset
    }

    var previewLayer: AVCaptureVideoPreviewLayer? {
        camera.previewLayer
    }

    func onAppear() {
        cameraAuthorizationState = camera.authorizationState
        camera.startSession()
    }

    func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .active:
            cameraAuthorizationState = camera.authorizationState
            camera.startSession()
            if workspaceState.lightingIntensity > 0 {
                brightness.applyTemporaryBrightness(CGFloat(workspaceState.lightingIntensity))
            }
        case .inactive, .background:
            workspaceState.isFrozen = false
            workspaceState.markup.removeAll()
            brightness.restoreIfNeeded()
            camera.stopSession()
        @unknown default:
            break
        }
    }

    func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    func selectZoom(_ preset: ZoomPreset) {
        workspaceState.zoomPreset = preset
    }

    func selectLightingPreset(_ preset: LightingPreset) {
        workspaceState.activeLightingPreset = preset
    }

    func setDefaultZoomPreset(_ preset: ZoomPreset) {
        defaultZoomPreset = preset
        settings.defaultZoomPreset = preset
    }

    func setDefaultLightingPreset(_ preset: LightingPreset) {
        defaultLightingPreset = preset
        settings.defaultLightingPreset = preset
    }

    func setRemembersLastWorkspaceState(_ remembers: Bool) {
        remembersLastWorkspaceState = remembers
        settings.remembersLastWorkspaceState = remembers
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
