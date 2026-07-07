import XCTest

final class VanityMirrorUITests: XCTestCase {
    func test_denied_permission_shows_recovery_message() {
        let app = XCUIApplication()
        app.launchArguments = ["-cameraPermissionDenied", "YES"]

        app.launch()

        XCTAssertTrue(app.staticTexts["需要相机权限"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["去设置开启"].exists)
    }

    func test_workspace_exposes_zoom_freeze_and_lighting_controls() {
        let app = XCUIApplication()

        app.launch()

        XCTAssertTrue(app.buttons["2x"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["5x"].exists)
        XCTAssertTrue(app.buttons["10x"].exists)
        XCTAssertTrue(app.buttons["冻结"].exists)
        XCTAssertTrue(app.buttons["补光"].exists)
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

        app.buttons["settings.done.button"].tap()

        XCTAssertFalse(settingsTitle.exists)
    }
}
