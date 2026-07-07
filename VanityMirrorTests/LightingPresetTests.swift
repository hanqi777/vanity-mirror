import XCTest
@testable import VanityMirror

final class LightingPresetTests: XCTestCase {
    func test_theme_exposes_workspace_surface_tokens() {
        XCTAssertEqual(Theme.workspaceCornerRadius, 28)
        XCTAssertEqual(Theme.primaryControlHeight, 52)
    }

    func test_lighting_presets_include_approved_catalog_in_order() {
        let names = LightingPreset.releaseOneCatalog.map(\.name)
        XCTAssertEqual(names, ["原生自然", "柔肤暖杏", "冷瓷净白", "晨雾柔粉", "夜镜高亮"])
    }

    func test_default_settings_match_release_one_spec() {
        let store = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        XCTAssertEqual(store.defaultZoomPreset, .twoX)
        XCTAssertEqual(store.defaultLightingPreset.name, "原生自然")
        XCTAssertFalse(store.remembersLastWorkspaceState)
    }
}
