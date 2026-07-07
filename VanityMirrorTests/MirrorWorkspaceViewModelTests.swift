import XCTest
@testable import VanityMirror

private final class TestBrightnessScreen: BrightnessScreenType {
    init(initial: CGFloat) {
        brightness = initial
    }

    var brightness: CGFloat
}

@MainActor
final class MirrorWorkspaceViewModelTests: XCTestCase {
    func test_background_transition_restores_brightness_and_clears_frozen_state() async {
        let camera = CameraSessionController.makePreviewlessStub()
        let screen = TestBrightnessScreen(initial: 0.25)
        let brightness = BrightnessController(screen: screen)
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(camera: camera, lighting: LightingEngine(), brightness: brightness, settings: settings)

        viewModel.updateLightingIntensity(0.8)
        await viewModel.toggleFreeze()
        viewModel.handleScenePhaseChange(.background)

        XCTAssertFalse(viewModel.workspaceState.isFrozen)
        XCTAssertEqual(screen.brightness, 0.25, accuracy: 0.001)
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
}
