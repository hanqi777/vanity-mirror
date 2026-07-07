import XCTest
@testable import VanityMirror

private final class TestBrightnessScreen: BrightnessScreenType {
    var brightness: CGFloat

    init(initial: CGFloat) {
        brightness = initial
    }
}

final class BrightnessControllerTests: XCTestCase {
    func test_restore_returns_brightness_to_original_value() {
        let screen = TestBrightnessScreen(initial: 0.35)
        let controller = BrightnessController(screen: screen)

        controller.applyTemporaryBrightness(0.9)
        controller.restoreIfNeeded()

        XCTAssertEqual(screen.brightness, 0.35, accuracy: 0.001)
    }

    func test_controller_retains_screen_for_later_apply_and_restore() {
        let controller: BrightnessController
        weak var retainedScreen: TestBrightnessScreen?

        do {
            let screen = TestBrightnessScreen(initial: 0.35)
            retainedScreen = screen
            controller = BrightnessController(screen: screen)
        }

        XCTAssertNotNil(retainedScreen)

        controller.applyTemporaryBrightness(0.9)
        controller.restoreIfNeeded()

        guard let retainedScreen else {
            return XCTFail("Expected controller to retain its screen dependency")
        }

        XCTAssertEqual(retainedScreen.brightness, 0.35, accuracy: 0.001)
    }

    func test_restore_clears_previous_override_before_next_apply_cycle() {
        let screen = TestBrightnessScreen(initial: 0.35)
        let controller = BrightnessController(screen: screen)

        controller.applyTemporaryBrightness(0.9)
        controller.restoreIfNeeded()
        screen.brightness = 0.55

        controller.applyTemporaryBrightness(0.8)
        controller.restoreIfNeeded()

        XCTAssertEqual(screen.brightness, 0.55, accuracy: 0.001)
    }

    func test_applyTemporaryBrightness_does_not_dim_screen_below_current_value() {
        let screen = TestBrightnessScreen(initial: 0.8)
        let controller = BrightnessController(screen: screen)

        controller.applyTemporaryBrightness(0.35)

        XCTAssertEqual(screen.brightness, 0.8, accuracy: 0.001)
        XCTAssertTrue(controller.hasTemporaryOverride)
    }

    func test_applyTemporaryBrightness_can_raise_brightness_when_target_is_higher() {
        let screen = TestBrightnessScreen(initial: 0.35)
        let controller = BrightnessController(screen: screen)

        controller.applyTemporaryBrightness(0.8)

        XCTAssertEqual(screen.brightness, 0.8, accuracy: 0.001)
    }

    func test_lighting_engine_returns_preset_tint_and_intensity_as_appearance() {
        let preset = LightingPreset(id: "soft", name: "Soft", tintHex: "#ABCDEF")
        let engine = LightingEngine()

        let appearance = engine.activate(preset: preset, intensity: 0.6)

        XCTAssertEqual(engine.activePreset, preset)
        XCTAssertEqual(engine.intensity, 0.6, accuracy: 0.001)
        XCTAssertEqual(
            appearance,
            LightingAppearance(
                edgeTintHex: "#ABCDEF",
                edgeOpacity: 0.432,
                centerGlowOpacity: 0.156,
                showsLighting: true
            )
        )
    }
}
