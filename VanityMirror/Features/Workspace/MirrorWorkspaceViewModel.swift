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
    private var freezeRequestID: UUID?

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
        workspaceState = remembersLastWorkspaceState
            ? settings.lastWorkspaceState ?? Self.defaultWorkspaceState(
                zoomPreset: defaultZoomPreset,
                lightingPreset: defaultLightingPreset
            )
            : Self.defaultWorkspaceState(
                zoomPreset: defaultZoomPreset,
                lightingPreset: defaultLightingPreset
            )
        lightingPanelIntensity = max(workspaceState.lightingIntensity, 0.65)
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
            await applyZoomPresetWithRetry(workspaceState.zoomPreset)
            syncLightingFromWorkspace()
        }
    }

    func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .active:
            Task {
                await camera.requestAccessIfNeeded()
                cameraAuthorizationState = camera.authorizationState

                guard cameraAuthorizationState == .authorized else { return }

                camera.startSession()
                await applyZoomPresetWithRetry(workspaceState.zoomPreset)
                syncLightingFromWorkspace()
            }
        case .inactive, .background:
            freezeRequestID = nil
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
        persistWorkspaceStateIfNeeded()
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
        if isLightingPanelVisible, workspaceState.lightingIntensity > 0 {
            brightness.applyTemporaryBrightness(CGFloat(workspaceState.lightingIntensity))
        }
    }

    func selectLightingPreset(_ preset: LightingPreset) {
        workspaceState.activeLightingPreset = preset
        persistWorkspaceStateIfNeeded()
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
        settings.lastWorkspaceState = remembers ? sanitizedWorkspaceStateForPersistence() : nil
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
        persistWorkspaceStateIfNeeded()
        syncLightingFromWorkspace()
    }

    func clearLighting() {
        workspaceState.lightingIntensity = 0
        persistWorkspaceStateIfNeeded()
        lightingAppearance = lighting.activate(preset: workspaceState.activeLightingPreset, intensity: 0)
        brightness.restoreIfNeeded()
    }

    func toggleFreeze() async {
        if workspaceState.isFrozen {
            freezeRequestID = nil
            workspaceState.isFrozen = false
            workspaceState.markup.removeAll()
            frozenFrameImage = nil
            return
        }

        let requestID = UUID()
        freezeRequestID = requestID

        do {
            let image = try await camera.captureFrozenFrame()
            guard freezeRequestID == requestID else { return }
            frozenFrameImage = image
            workspaceState.isFrozen = true
            isLightingPanelVisible = false
        } catch {
            guard freezeRequestID == requestID else { return }
            frozenFrameImage = nil
        }

        if freezeRequestID == requestID {
            freezeRequestID = nil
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

private extension MirrorWorkspaceViewModel {
    static func defaultWorkspaceState(
        zoomPreset: ZoomPreset,
        lightingPreset: LightingPreset
    ) -> MirrorWorkspaceState {
        var state = MirrorWorkspaceState()
        state.zoomPreset = zoomPreset
        state.activeLightingPreset = lightingPreset
        return state
    }

    func applyZoomPreset(_ preset: ZoomPreset) async {
        do {
            try await camera.setZoomPreset(preset)
        } catch {
            return
        }
    }

    func applyZoomPresetWithRetry(_ preset: ZoomPreset) async {
        await applyZoomPreset(preset)
        await applyZoomPreset(preset)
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

    func persistWorkspaceStateIfNeeded() {
        guard remembersLastWorkspaceState else { return }
        settings.lastWorkspaceState = sanitizedWorkspaceStateForPersistence()
    }

    func sanitizedWorkspaceStateForPersistence() -> MirrorWorkspaceState {
        var persistedState = workspaceState
        persistedState.isFrozen = false
        persistedState.markup = []
        return persistedState
    }
}
