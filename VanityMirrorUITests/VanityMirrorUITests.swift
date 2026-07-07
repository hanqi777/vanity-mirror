import XCTest

final class VanityMirrorUITests: XCTestCase {
    func test_denied_permission_shows_recovery_message() {
        let app = XCUIApplication()
        app.launchArguments = ["-cameraPermissionDenied", "YES"]

        app.launch()

        XCTAssertTrue(app.staticTexts["cameraPermission.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["cameraPermission.message"].exists)
        XCTAssertTrue(app.buttons["cameraPermission.openSettings.button"].exists)
    }

    func test_workspace_exposes_zoom_freeze_and_lighting_controls() {
        let app = XCUIApplication()

        app.launch()

        XCTAssertTrue(app.buttons["workspace.zoom.2x"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["workspace.zoom.5x"].exists)
        XCTAssertTrue(app.buttons["workspace.zoom.10x"].exists)
        XCTAssertTrue(app.buttons["workspace.freeze.button"].exists)
        XCTAssertTrue(app.buttons["workspace.lighting.button"].exists)
    }

    func test_settingsSheetCanBeOpenedFromToolbar() {
        let app = XCUIApplication()

        app.launch()

        let settingsButton = app.buttons["workspace.settings.button"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5))

        settingsButton.tap()

        let settingsTitle = app.navigationBars["设置"]
        XCTAssertTrue(settingsTitle.waitForExistence(timeout: 5))
        XCTAssertTrue(app.segmentedControls["settings.defaultZoom.segmentedControl"].exists)
        XCTAssertTrue(app.switches["settings.rememberLastState.toggle"].exists)
        XCTAssertTrue(app.staticTexts["settings.privacy.note"].exists)
        XCTAssertTrue(app.buttons["settings.rating.button"].exists)

        app.buttons["settings.done.button"].tap()

        XCTAssertFalse(settingsTitle.exists)
    }
}
