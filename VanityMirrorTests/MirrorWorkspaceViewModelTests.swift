import XCTest
@testable import VanityMirror

final class MirrorWorkspaceViewModelTests: XCTestCase {
    func test_workspace_uses_mirrored_preview_defaults() async throws {
        let camera = CameraSessionController.makePreviewlessStub()
        XCTAssertEqual(camera.authorizationState, .notDetermined)
        XCTAssertTrue(camera.isMirroredPreviewEnabled)
    }
}
