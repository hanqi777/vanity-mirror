import XCTest

final class VanityMirrorUITests: XCTestCase {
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
