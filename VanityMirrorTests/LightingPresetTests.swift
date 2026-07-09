import AVFoundation
import XCTest
@testable import VanityMirror

final class LightingPresetTests: XCTestCase {
    func test_camera_quality_profile_prefers_highest_available_session_preset() {
        XCTAssertEqual(
            CameraSessionConfiguration.preferredSessionPresets,
            [.hd4K3840x2160, .photo, .high]
        )
    }

    func test_camera_quality_profile_prefers_true_depth_before_wide_angle() {
        XCTAssertEqual(
            CameraSessionConfiguration.preferredFrontDeviceTypes,
            [AVCaptureDevice.DeviceType.builtInTrueDepthCamera, AVCaptureDevice.DeviceType.builtInWideAngleCamera]
        )
    }

    func test_theme_exposes_workspace_surface_tokens() {
        XCTAssertEqual(Theme.workspaceCornerRadius, 28)
        XCTAssertEqual(Theme.primaryControlHeight, 52)
    }

    func test_lighting_presets_include_approved_catalog_in_order() {
        let ids = LightingPreset.releaseOneCatalog.map(\.id)
        XCTAssertEqual(
            ids,
            ["natural", "warm-apricot", "cool-porcelain", "pink-mist", "night-bright"]
        )
    }

    func test_default_settings_match_release_one_spec() {
        let store = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        XCTAssertEqual(store.defaultZoomPreset, .minusTwo)
        XCTAssertEqual(store.defaultLightingPreset.id, "pink-mist")
        XCTAssertEqual(store.defaultLightingPreset.tintHex, "#F7D2E0")
        XCTAssertEqual(store.preferredAppLanguage, .system)
        XCTAssertFalse(store.remembersLastWorkspaceState)
    }

    func test_zoom_curve_stays_more_precise_through_mid_range() {
        let zoomFactor = ZoomPreset.zoomFactor(forSliderValue: 0.5)

        XCTAssertGreaterThan(zoomFactor, 5)
        XCTAssertLessThan(zoomFactor, 6.5)
    }

    func test_camera_quality_profile_caps_clear_zoom_to_upscale_threshold_when_available() {
        let clearZoom = CameraSessionConfiguration.recommendedSharpZoomFactor(
            maxAvailableZoom: 10,
            upscaleThreshold: 4.8
        )

        XCTAssertEqual(clearZoom, 4.8, accuracy: 0.001)
    }

    func test_camera_quality_profile_caps_clear_zoom_to_product_limit_when_threshold_is_too_high() {
        let clearZoom = CameraSessionConfiguration.recommendedSharpZoomFactor(
            maxAvailableZoom: 10,
            upscaleThreshold: 8.5
        )

        XCTAssertEqual(clearZoom, 6, accuracy: 0.001)
    }

    func test_camera_quality_profile_uses_available_zoom_when_device_cannot_reach_product_limit() {
        let clearZoom = CameraSessionConfiguration.recommendedSharpZoomFactor(
            maxAvailableZoom: 3.4,
            upscaleThreshold: nil
        )

        XCTAssertEqual(clearZoom, 3.4, accuracy: 0.001)
    }

    func test_frozen_frame_alignment_rotates_camera_frame_to_portrait() {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 2)).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        }.cgImage!

        let aligned = CameraSessionController.previewAlignedFrozenFrame(from: image, mirrored: true)

        XCTAssertEqual(aligned.width, image.height)
        XCTAssertEqual(aligned.height, image.width)
    }

    func test_preferred_language_setting_persists_selected_option() {
        let store = SettingsStore(defaults: UserDefaults(suiteName: #function)!)

        store.preferredAppLanguage = .english

        XCTAssertEqual(store.preferredAppLanguage, .english)
    }
}
