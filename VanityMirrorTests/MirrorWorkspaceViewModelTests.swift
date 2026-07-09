import AVFoundation
import UIKit
import XCTest
@testable import VanityMirror

private final class TestBrightnessScreen: BrightnessScreenType {
    init(initial: CGFloat) {
        brightness = initial
    }

    var brightness: CGFloat
}

private final class SpyCameraSessionController: CameraSessionControlling {
    enum CaptureResult {
        case success(CGImage)
        case failure(Error)
        case pending
    }

    var authorizationState: CameraAuthorizationState = .authorized
    var isMirroredPreviewEnabled = true
    var previewLayer: AVCaptureVideoPreviewLayer?
    var captureResult: CaptureResult = .failure(NSError(domain: "SpyCameraSessionController", code: 1))
    var onRequestAccessIfNeeded: (() -> Void)?
    var zoomErrorByPreset: [ZoomPreset: Error] = [:]
    private(set) var startSessionCallCount = 0
    private(set) var stopSessionCallCount = 0
    private(set) var requestedAccessCallCount = 0
    private(set) var setZoomCallPresets: [ZoomPreset] = []
    private(set) var setZoomFactors: [CGFloat] = []
    private var captureContinuation: CheckedContinuation<CGImage, Error>?

    func requestAccessIfNeeded() async {
        requestedAccessCallCount += 1
        onRequestAccessIfNeeded?()
    }

    func refreshAuthorizationState() {}

    func startSession() {
        startSessionCallCount += 1
    }

    func stopSession() {
        stopSessionCallCount += 1
    }

    func setZoomPreset(_ preset: ZoomPreset) async throws {
        setZoomCallPresets.append(preset)
        if let error = zoomErrorByPreset[preset] {
            zoomErrorByPreset[preset] = nil
            throw error
        }
    }

    func setZoomFactor(_ factor: CGFloat) async throws {
        setZoomFactors.append(factor)
    }

    func captureFrozenFrame() async throws -> CGImage {
        switch captureResult {
        case let .success(image):
            return image
        case let .failure(error):
            throw error
        case .pending:
            return try await withCheckedThrowingContinuation { continuation in
                captureContinuation = continuation
            }
        }
    }

    func resetZoomCalls() {
        setZoomCallPresets.removeAll()
        setZoomFactors.removeAll()
    }

    func resolvePendingCapture(with image: CGImage) {
        captureContinuation?.resume(returning: image)
        captureContinuation = nil
        captureResult = .success(image)
    }
}

@MainActor
final class MirrorWorkspaceViewModelTests: XCTestCase {
    override func tearDown() {
        super.tearDown()
        UserDefaults.standard.removeObject(forKey: "defaultZoomPreset")
        UserDefaults.standard.removeObject(forKey: "defaultLightingPreset")
        UserDefaults.standard.removeObject(forKey: "remembersLastWorkspaceState")
        UserDefaults.standard.removeObject(forKey: "lastWorkspaceStateData")
    }

    func test_background_transition_restores_brightness_and_clears_frozen_state() async {
        let camera = SpyCameraSessionController()
        let screen = TestBrightnessScreen(initial: 0.25)
        let brightness = BrightnessController(screen: screen)
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(camera: camera, lighting: LightingEngine(), brightness: brightness, settings: settings)

        viewModel.updateLightingIntensity(0.8)
        await viewModel.toggleFreeze()
        viewModel.handleScenePhaseChange(.background)

        XCTAssertFalse(viewModel.workspaceState.isFrozen)
        XCTAssertEqual(screen.brightness, 0.25, accuracy: 0.001)
        XCTAssertEqual(camera.stopSessionCallCount, 1)
    }

    func test_active_transition_restarts_camera_session_and_reapplies_brightness() async {
        let camera = SpyCameraSessionController()
        let screen = TestBrightnessScreen(initial: 0.25)
        let brightness = BrightnessController(screen: screen)
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(camera: camera, lighting: LightingEngine(), brightness: brightness, settings: settings)

        viewModel.updateLightingIntensity(0.6)
        viewModel.handleScenePhaseChange(.background)
        viewModel.handleScenePhaseChange(.active)
        await waitUntil { camera.startSessionCallCount == 1 }

        XCTAssertEqual(camera.startSessionCallCount, 1)
        XCTAssertGreaterThan(screen.brightness, 0.25)
    }

    func test_active_transition_rechecks_permission_and_recovers_from_denied() async {
        let camera = SpyCameraSessionController()
        camera.authorizationState = .denied
        camera.onRequestAccessIfNeeded = {
            camera.authorizationState = .authorized
        }
        let brightness = BrightnessController(screen: TestBrightnessScreen(initial: 0.25))
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: brightness,
            settings: settings
        )

        viewModel.handleScenePhaseChange(.active)
        await waitUntil {
            camera.requestedAccessCallCount == 1 && viewModel.cameraAuthorizationState == .authorized
        }

        XCTAssertEqual(camera.requestedAccessCallCount, 1)
        XCTAssertEqual(viewModel.cameraAuthorizationState, .authorized)
        XCTAssertEqual(camera.startSessionCallCount, 1)
    }

    func test_selecting_workspace_zoom_does_not_change_default_zoom_setting() {
        let camera = SpyCameraSessionController()
        let settingsDefaults = UserDefaults(suiteName: #function)!
        let settings = SettingsStore(defaults: settingsDefaults)
        settings.defaultZoomPreset = .zero
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: settings
        )

        viewModel.selectZoom(.one)

        XCTAssertEqual(viewModel.workspaceState.zoomPreset, .one)
        XCTAssertEqual(viewModel.workspaceState.zoomValue, 1, accuracy: 0.001)
        XCTAssertEqual(settings.defaultZoomPreset, .zero)
        XCTAssertEqual(viewModel.defaultZoomPreset, .zero)
    }

    func test_active_transition_retries_workspace_zoom_after_session_restart() async {
        let camera = SpyCameraSessionController()
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: settings
        )
        viewModel.selectZoom(.one)
        await waitUntil { camera.setZoomFactors.count == 1 }
        camera.resetZoomCalls()

        viewModel.handleScenePhaseChange(.active)
        await waitUntil { camera.setZoomFactors.count >= 2 }

        XCTAssertEqual(camera.setZoomFactors.count, 2)
        XCTAssertEqual(camera.setZoomFactors[0], ZoomPreset.one.cameraZoomFactor, accuracy: 0.001)
        XCTAssertEqual(camera.setZoomFactors[1], ZoomPreset.one.cameraZoomFactor, accuracy: 0.001)
    }

    func test_updating_zoom_slider_applies_continuous_zoom_factor() async {
        let camera = SpyCameraSessionController()
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        )

        viewModel.updateZoomSlider(0.5)
        await waitUntil { camera.setZoomFactors.isEmpty == false }

        XCTAssertEqual(viewModel.zoomSliderValue, 0.5, accuracy: 0.001)
        XCTAssertEqual(viewModel.workspaceState.zoomValue, 0.5, accuracy: 0.001)
        XCTAssertGreaterThan(camera.setZoomFactors[0], ZoomPreset.zero.cameraZoomFactor)
        XCTAssertLessThan(camera.setZoomFactors[0], ZoomPreset.one.cameraZoomFactor)
    }

    func test_updating_default_settings_persists_without_overwriting_live_workspace() {
        let camera = SpyCameraSessionController()
        let settingsDefaults = UserDefaults(suiteName: #function)!
        let settings = SettingsStore(defaults: settingsDefaults)
        settings.defaultZoomPreset = .zero
        settings.defaultLightingPreset = LightingPreset.releaseOneCatalog[0]
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: settings
        )

        viewModel.selectZoom(.one)
        viewModel.selectLightingPreset(LightingPreset.releaseOneCatalog[1])
        viewModel.setDefaultZoomPreset(.two)
        viewModel.setDefaultLightingPreset(LightingPreset.releaseOneCatalog[2])

        XCTAssertEqual(settings.defaultZoomPreset, .two)
        XCTAssertEqual(settings.defaultLightingPreset.id, LightingPreset.releaseOneCatalog[2].id)
        XCTAssertEqual(viewModel.defaultZoomPreset, .two)
        XCTAssertEqual(viewModel.defaultLightingPreset.id, LightingPreset.releaseOneCatalog[2].id)
        XCTAssertEqual(viewModel.workspaceState.zoomPreset, .one)
        XCTAssertEqual(viewModel.workspaceState.zoomValue, 1, accuracy: 0.001)
        XCTAssertEqual(viewModel.workspaceState.activeLightingPreset.id, LightingPreset.releaseOneCatalog[1].id)
    }

    func test_remembering_last_workspace_state_restores_last_used_zoom_and_lighting_on_next_launch() {
        let suiteName = #function
        let settingsDefaults = UserDefaults(suiteName: suiteName)!
        settingsDefaults.removePersistentDomain(forName: suiteName)
        let initialSettings = SettingsStore(defaults: settingsDefaults)
        let initialViewModel = MirrorWorkspaceViewModel(
            camera: SpyCameraSessionController(),
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: initialSettings
        )

        initialViewModel.setRemembersLastWorkspaceState(true)
        initialViewModel.updateZoomSlider(1.4)
        initialViewModel.selectLightingPreset(LightingPreset.releaseOneCatalog[3])
        initialViewModel.updateLightingIntensity(0.72)

        let restoredViewModel = MirrorWorkspaceViewModel(
            camera: SpyCameraSessionController(),
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: SettingsStore(defaults: settingsDefaults)
        )

        XCTAssertEqual(restoredViewModel.workspaceState.zoomPreset, .one)
        XCTAssertEqual(restoredViewModel.workspaceState.zoomValue, 1.4, accuracy: 0.001)
        XCTAssertEqual(restoredViewModel.workspaceState.activeLightingPreset.id, LightingPreset.releaseOneCatalog[3].id)
        XCTAssertEqual(restoredViewModel.workspaceState.lightingIntensity, 0.72, accuracy: 0.001)
    }

    func test_disabling_remember_last_workspace_state_keeps_next_launch_on_defaults() {
        let suiteName = #function
        let settingsDefaults = UserDefaults(suiteName: suiteName)!
        settingsDefaults.removePersistentDomain(forName: suiteName)
        let initialSettings = SettingsStore(defaults: settingsDefaults)
        initialSettings.defaultZoomPreset = .zero
        initialSettings.defaultLightingPreset = LightingPreset.releaseOneCatalog[0]
        let initialViewModel = MirrorWorkspaceViewModel(
            camera: SpyCameraSessionController(),
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: initialSettings
        )

        initialViewModel.setRemembersLastWorkspaceState(true)
        initialViewModel.selectZoom(.two)
        initialViewModel.selectLightingPreset(LightingPreset.releaseOneCatalog[4])
        initialViewModel.updateLightingIntensity(0.84)
        initialViewModel.setRemembersLastWorkspaceState(false)

        let restoredViewModel = MirrorWorkspaceViewModel(
            camera: SpyCameraSessionController(),
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: SettingsStore(defaults: settingsDefaults)
        )

        XCTAssertEqual(restoredViewModel.workspaceState.zoomPreset, .zero)
        XCTAssertEqual(restoredViewModel.workspaceState.activeLightingPreset.id, LightingPreset.releaseOneCatalog[0].id)
        XCTAssertEqual(restoredViewModel.workspaceState.lightingIntensity, 0, accuracy: 0.001)
    }

    func test_toggle_freeze_captures_frame_and_enters_frozen_state() async throws {
        let camera = CameraSessionController.makePreviewlessStub()
        let lighting = LightingEngine()
        let brightness = BrightnessController(screen: TestBrightnessScreen(initial: 0.5))
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(camera: camera, lighting: lighting, brightness: brightness, settings: settings)

        await viewModel.toggleFreeze()

        XCTAssertTrue(viewModel.workspaceState.isFrozen)
    }

    func test_toggle_freeze_keeps_live_state_when_capture_fails() async {
        let camera = SpyCameraSessionController()
        let brightness = BrightnessController(screen: TestBrightnessScreen(initial: 0.5))
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: brightness,
            settings: settings
        )

        await viewModel.toggleFreeze()

        XCTAssertFalse(viewModel.workspaceState.isFrozen)
        XCTAssertFalse(viewModel.hasFrozenFrame)
        XCTAssertFalse(viewModel.isLightingPanelVisible)
    }

    func test_stale_frozen_capture_result_is_ignored_after_background_transition() async {
        let camera = SpyCameraSessionController()
        camera.captureResult = .pending
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        )

        let freezeTask = Task {
            await viewModel.toggleFreeze()
        }
        await Task.yield()

        viewModel.handleScenePhaseChange(.background)
        camera.resolvePendingCapture(with: makeTestImage())
        await freezeTask.value

        XCTAssertFalse(viewModel.workspaceState.isFrozen)
        XCTAssertFalse(viewModel.hasFrozenFrame)
        XCTAssertTrue(viewModel.workspaceState.markup.isEmpty)
    }

    func test_closing_lighting_panel_keeps_active_lighting_effect_applied() {
        let camera = SpyCameraSessionController()
        let screen = TestBrightnessScreen(initial: 0.25)
        let brightness = BrightnessController(screen: screen)
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: brightness,
            settings: settings
        )

        viewModel.updateLightingIntensity(0.7)
        viewModel.toggleLightingPanel()
        viewModel.toggleLightingPanel()

        XCTAssertFalse(viewModel.isLightingPanelVisible)
        XCTAssertEqual(viewModel.workspaceState.lightingIntensity, 0.7, accuracy: 0.001)
        XCTAssertTrue(viewModel.lightingAppearance.showsLighting)
        XCTAssertGreaterThan(screen.brightness, 0.25)
    }

    func test_updating_lighting_intensity_raises_screen_brightness_for_makeup_light() {
        let screen = TestBrightnessScreen(initial: 0.22)
        let viewModel = MirrorWorkspaceViewModel(
            camera: SpyCameraSessionController(),
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: screen),
            settings: SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        )

        viewModel.updateLightingIntensity(0.8)

        XCTAssertEqual(viewModel.workspaceState.lightingIntensity, 0.8, accuracy: 0.001)
        XCTAssertGreaterThan(screen.brightness, 0.22)
        XCTAssertGreaterThanOrEqual(screen.brightness, 0.9)
    }

    func test_opening_lighting_panel_from_frozen_state_returns_to_live_preview() async {
        let camera = CameraSessionController.makePreviewlessStub()
        let brightness = BrightnessController(screen: TestBrightnessScreen(initial: 0.25))
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: brightness,
            settings: settings
        )

        await viewModel.toggleFreeze()
        viewModel.addPointMarkup(x: 0.3, y: 0.4)

        viewModel.toggleLightingPanel()

        XCTAssertTrue(viewModel.isLightingPanelVisible)
        XCTAssertFalse(viewModel.workspaceState.isFrozen)
        XCTAssertFalse(viewModel.hasFrozenFrame)
        XCTAssertTrue(viewModel.workspaceState.markup.isEmpty)
    }

    func test_updating_lighting_intensity_while_frozen_keeps_markup_state_in_sync() async {
        let camera = CameraSessionController.makePreviewlessStub()
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.25)),
            settings: SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        )

        await viewModel.toggleFreeze()
        viewModel.addPointMarkup(x: 0.2, y: 0.3)
        viewModel.updateLightingIntensity(0.68)

        XCTAssertTrue(viewModel.workspaceState.isFrozen)
        XCTAssertEqual(viewModel.workspaceState.markup.count, 1)
        XCTAssertTrue(viewModel.hasFrozenFrame)
    }

    func test_changing_preferred_language_persists_without_affecting_workspace_state() {
        let settingsDefaults = UserDefaults(suiteName: #function)!
        let settings = SettingsStore(defaults: settingsDefaults)
        let viewModel = MirrorWorkspaceViewModel(
            camera: SpyCameraSessionController(),
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: settings
        )

        viewModel.selectZoom(.one)
        viewModel.setPreferredAppLanguage(.english)

        XCTAssertEqual(viewModel.preferredAppLanguage, .english)
        XCTAssertEqual(settings.preferredAppLanguage, .english)
        XCTAssertEqual(viewModel.workspaceState.zoomPreset, .one)
    }

    func test_adding_markup_uses_requested_frozen_viewport_coordinates() async {
        let camera = CameraSessionController.makePreviewlessStub()
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.25)),
            settings: SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        )

        await viewModel.toggleFreeze()
        viewModel.addPointMarkup(x: 0.18, y: 0.77)
        viewModel.addShortLabelMarkup(text: "标记", x: 0.61, y: 0.29)

        XCTAssertEqual(
            viewModel.workspaceState.markup,
            [
                FrozenMarkup(id: viewModel.workspaceState.markup[0].id, normalizedX: 0.18, normalizedY: 0.77, tool: .point),
                FrozenMarkup(id: viewModel.workspaceState.markup[1].id, normalizedX: 0.61, normalizedY: 0.29, tool: .shortLabel(text: "标记"))
            ]
        )
    }

    private func waitUntil(
        timeoutNanoseconds: UInt64 = 1_000_000_000,
        condition: @escaping @MainActor () -> Bool
    ) async {
        let deadline = DispatchTime.now().uptimeNanoseconds + timeoutNanoseconds
        while DispatchTime.now().uptimeNanoseconds < deadline {
            if condition() {
                return
            }
            await Task.yield()
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        XCTAssertTrue(condition(), "Timed out waiting for async state")
    }

    private func makeTestImage() -> CGImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2))
        return renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        }.cgImage!
    }
}
