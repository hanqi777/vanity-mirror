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
