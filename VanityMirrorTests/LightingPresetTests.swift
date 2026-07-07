import XCTest
@testable import VanityMirror

final class LightingPresetTests: XCTestCase {
    func test_theme_exposes_workspace_surface_tokens() {
        XCTAssertEqual(Theme.workspaceCornerRadius, 28)
        XCTAssertEqual(Theme.primaryControlHeight, 52)
    }
}

