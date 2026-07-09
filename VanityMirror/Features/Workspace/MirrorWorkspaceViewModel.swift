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
    @Published private(set) var preferredAppLanguage: AppLanguage
    @Published private(set) var remembersLastWorkspaceState: Bool
    @Published private(set) var frozenFrameImage: CGImage?
    @Published private(set) var lightingAppearance: LightingAppearance = .inactive
    @Published private(set) var zoomSliderValue: Double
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
        let storedDefaultZoomPreset = settings.defaultZoomPreset
        let storedDefaultLightingPreset = settings.defaultLightingPreset
        let storedPreferredAppLanguage = settings.preferredAppLanguage
        let storedRemembersLastWorkspaceState = settings.remembersLastWorkspaceState
        let initialWorkspaceState = storedRemembersLastWorkspaceState
            ? settings.lastWorkspaceState ?? Self.defaultWorkspaceState(
                zoomPreset: storedDefaultZoomPreset,
                lightingPreset: storedDefaultLightingPreset
            )
            : Self.defaultWorkspaceState(
                zoomPreset: storedDefaultZoomPreset,
                lightingPreset: storedDefaultLightingPreset
            )

        defaultZoomPreset = storedDefaultZoomPreset
        defaultLightingPreset = storedDefaultLightingPreset
        preferredAppLanguage = storedPreferredAppLanguage
        remembersLastWorkspaceState = storedRemembersLastWorkspaceState
        workspaceState = initialWorkspaceState
        zoomSliderValue = initialWorkspaceState.zoomValue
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
            await applyZoomValueWithRetry(workspaceState.zoomValue)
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
                await applyZoomValueWithRetry(workspaceState.zoomValue)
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
        workspaceState.zoomValue = Double(preset.rawValue)
        zoomSliderValue = workspaceState.zoomValue
        persistWorkspaceStateIfNeeded()
        Task {
            await applyZoomFactor(for: workspaceState.zoomValue)
        }
    }

    func updateZoomSlider(_ value: Double) {
        let clampedValue = min(max(value, Double(ZoomPreset.minusTwo.rawValue)), Double(ZoomPreset.two.rawValue))
        workspaceState.zoomValue = clampedValue
        workspaceState.zoomPreset = ZoomPreset.closest(to: clampedValue)
        zoomSliderValue = clampedValue
        persistWorkspaceStateIfNeeded()
        Task {
            await applyZoomFactor(for: clampedValue)
        }
    }

    func finalizeZoomSlider() {
        persistWorkspaceStateIfNeeded()
    }

    func toggleLightingPanel() {
        if workspaceState.isFrozen {
            workspaceState.isFrozen = false
            workspaceState.markup.removeAll()
            frozenFrameImage = nil
        }

        isLightingPanelVisible.toggle()
        if isLightingPanelVisible, workspaceState.lightingIntensity > 0 {
            syncLightingFromWorkspace()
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

    func setPreferredAppLanguage(_ language: AppLanguage) {
        preferredAppLanguage = language
        settings.preferredAppLanguage = language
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
        state.zoomValue = Double(zoomPreset.rawValue)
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

    func applyZoomValueWithRetry(_ value: Double) async {
        await applyZoomFactor(for: value)
        await applyZoomFactor(for: value)
    }

    func applyZoomFactor(for value: Double) async {
        do {
            try await camera.setZoomFactor(ZoomPreset.zoomFactor(forSliderValue: value))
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
        brightness.applyTemporaryBrightness(
            LightingEngine.recommendedScreenBrightness(for: workspaceState.lightingIntensity)
        )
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
