import XCTest
@testable import VanityMirror

final class BrightnessControllerTests: XCTestCase {
    func test_restore_returns_brightness_to_original_value() {
        let screen = TestBrightnessScreen(initial: 0.35)
        let controller = BrightnessController(screen: screen)

        controller.applyTemporaryBrightness(0.9)
        controller.restoreIfNeeded()

        XCTAssertEqual(screen.brightness, 0.35, accuracy: 0.001)
    }

    func test_lighting_engine_returns_preset_tint_and_intensity_as_appearance() {
        let preset = LightingPreset(id: "soft", name: "Soft", tintHex: "#ABCDEF")
        let engine = LightingEngine()

        let appearance = engine.activate(preset: preset, intensity: 0.6)

        XCTAssertEqual(engine.activePreset, preset)
        XCTAssertEqual(engine.intensity, 0.6, accuracy: 0.001)
        XCTAssertEqual(appearance, LightingAppearance(edgeTintHex: "#ABCDEF", edgeOpacity: 0.6))
    }
}
