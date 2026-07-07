import AVFoundation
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
    }

    var authorizationState: CameraAuthorizationState = .authorized
    var isMirroredPreviewEnabled = true
    var previewLayer: AVCaptureVideoPreviewLayer?
    var captureResult: CaptureResult = .failure(NSError(domain: "SpyCameraSessionController", code: 1))
    private(set) var startSessionCallCount = 0
    private(set) var stopSessionCallCount = 0

    func requestAccessIfNeeded() async {}

    func startSession() {
        startSessionCallCount += 1
    }

    func stopSession() {
        stopSessionCallCount += 1
    }

    func setZoomPreset(_ preset: ZoomPreset) async throws {}

    func captureFrozenFrame() async throws -> CGImage {
        switch captureResult {
        case let .success(image):
            return image
        case let .failure(error):
            throw error
        }
    }
}

@MainActor
final class MirrorWorkspaceViewModelTests: XCTestCase {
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

    func test_active_transition_restarts_camera_session_and_reapplies_brightness() {
        let camera = SpyCameraSessionController()
        let screen = TestBrightnessScreen(initial: 0.25)
        let brightness = BrightnessController(screen: screen)
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(camera: camera, lighting: LightingEngine(), brightness: brightness, settings: settings)

        viewModel.updateLightingIntensity(0.6)
        viewModel.handleScenePhaseChange(.background)
        viewModel.handleScenePhaseChange(.active)

        XCTAssertEqual(camera.startSessionCallCount, 1)
        XCTAssertEqual(screen.brightness, 0.6, accuracy: 0.001)
    }

    func test_selecting_workspace_zoom_does_not_change_default_zoom_setting() {
        let camera = SpyCameraSessionController()
        let settingsDefaults = UserDefaults(suiteName: #function)!
        let settings = SettingsStore(defaults: settingsDefaults)
        settings.defaultZoomPreset = .twoX
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: settings
        )

        viewModel.selectZoom(.fiveX)

        XCTAssertEqual(viewModel.workspaceState.zoomPreset, .fiveX)
        XCTAssertEqual(settings.defaultZoomPreset, .twoX)
        XCTAssertEqual(viewModel.defaultZoomPreset, .twoX)
    }

    func test_updating_default_settings_persists_without_overwriting_live_workspace() {
        let camera = SpyCameraSessionController()
        let settingsDefaults = UserDefaults(suiteName: #function)!
        let settings = SettingsStore(defaults: settingsDefaults)
        settings.defaultZoomPreset = .twoX
        settings.defaultLightingPreset = LightingPreset.releaseOneCatalog[0]
        let viewModel = MirrorWorkspaceViewModel(
            camera: camera,
            lighting: LightingEngine(),
            brightness: BrightnessController(screen: TestBrightnessScreen(initial: 0.5)),
            settings: settings
        )

        viewModel.selectZoom(.fiveX)
        viewModel.selectLightingPreset(LightingPreset.releaseOneCatalog[1])
        viewModel.setDefaultZoomPreset(.tenX)
        viewModel.setDefaultLightingPreset(LightingPreset.releaseOneCatalog[2])

        XCTAssertEqual(settings.defaultZoomPreset, .tenX)
        XCTAssertEqual(settings.defaultLightingPreset.id, LightingPreset.releaseOneCatalog[2].id)
        XCTAssertEqual(viewModel.defaultZoomPreset, .tenX)
        XCTAssertEqual(viewModel.defaultLightingPreset.id, LightingPreset.releaseOneCatalog[2].id)
        XCTAssertEqual(viewModel.workspaceState.zoomPreset, .fiveX)
        XCTAssertEqual(viewModel.workspaceState.activeLightingPreset.id, LightingPreset.releaseOneCatalog[1].id)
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
        XCTAssertEqual(screen.brightness, 0.7, accuracy: 0.001)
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
}
