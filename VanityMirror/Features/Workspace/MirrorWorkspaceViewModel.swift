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
    @Published private(set) var frozenFrameImage: CGImage?
    @Published private(set) var lightingAppearance: LightingAppearance = .inactive
    @Published var lightingPanelIntensity = 0.65
    @Published var isLightingPanelVisible = false

    private let camera: CameraSessionControlling
    private let lighting: LightingEngineType
    private let brightness: BrightnessControlling
    private var settings: SettingsStoreType
    private var hasStartedSession = false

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
        lightingPanelIntensity = max(settings.remembersLastWorkspaceState ? workspaceState.lightingIntensity : 0.65, 0.65)
        cameraAuthorizationState = camera.authorizationState
    }

    var previewLayer: AVCaptureVideoPreviewLayer? {
        camera.previewLayer
    }

    var hasFrozenFrame: Bool {
        frozenFrameImage != nil
    }

    func onAppear() {
        guard !hasStartedSession else { return }
        hasStartedSession = true

        Task {
            await camera.requestAccessIfNeeded()
            cameraAuthorizationState = camera.authorizationState

            guard cameraAuthorizationState == .authorized else { return }

            camera.startSession()
            await applyZoomPreset(workspaceState.zoomPreset)
            syncLightingFromWorkspace()
        }
    }

    func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .active:
            cameraAuthorizationState = camera.authorizationState
            camera.startSession()
            Task {
                await applyZoomPreset(workspaceState.zoomPreset)
            }
            syncLightingFromWorkspace()
        case .inactive, .background:
            workspaceState.isFrozen = false
            workspaceState.markup.removeAll()
            frozenFrameImage = nil
            isLightingPanelVisible = false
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
        Task {
            await applyZoomPreset(preset)
        }
    }

    func toggleLightingPanel() {
        if workspaceState.isFrozen {
            workspaceState.isFrozen = false
            workspaceState.markup.removeAll()
            frozenFrameImage = nil
        }

        isLightingPanelVisible.toggle()
        if !isLightingPanelVisible {
            brightness.restoreIfNeeded()
        } else if workspaceState.lightingIntensity > 0 {
            brightness.applyTemporaryBrightness(CGFloat(workspaceState.lightingIntensity))
        }
    }

    func selectLightingPreset(_ preset: LightingPreset) {
        workspaceState.activeLightingPreset = preset
        syncLightingFromWorkspace()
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

    func applyLightingPreset(_ preset: LightingPreset) {
        selectLightingPreset(preset)
        if workspaceState.lightingIntensity <= 0 {
            updateLightingIntensity(lightingPanelIntensity)
        }
    }

    func updateLightingIntensity(_ value: Double) {
        workspaceState.lightingIntensity = min(max(value, 0), 1)
        lightingPanelIntensity = max(workspaceState.lightingIntensity, 0.05)
        syncLightingFromWorkspace()
    }

    func clearLighting() {
        workspaceState.lightingIntensity = 0
        lightingAppearance = lighting.activate(preset: workspaceState.activeLightingPreset, intensity: 0)
        brightness.restoreIfNeeded()
    }

    func toggleFreeze() async {
        if workspaceState.isFrozen {
            workspaceState.isFrozen = false
            workspaceState.markup.removeAll()
            frozenFrameImage = nil
            return
        }

        do {
            let image = try await camera.captureFrozenFrame()
            frozenFrameImage = image
        } catch {
            frozenFrameImage = nil
        }

        workspaceState.isFrozen = true
        isLightingPanelVisible = false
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

private extension MirrorWorkspaceViewModel {
    func applyZoomPreset(_ preset: ZoomPreset) async {
        do {
            try await camera.setZoomPreset(preset)
        } catch {
            return
        }
    }

    func syncLightingFromWorkspace() {
        guard workspaceState.lightingIntensity > 0 else {
            lightingAppearance = lighting.activate(preset: workspaceState.activeLightingPreset, intensity: 0)
            brightness.restoreIfNeeded()
            return
        }

        lightingAppearance = lighting.activate(
            preset: workspaceState.activeLightingPreset,
            intensity: workspaceState.lightingIntensity
        )
        brightness.applyTemporaryBrightness(CGFloat(workspaceState.lightingIntensity))
    }
}
