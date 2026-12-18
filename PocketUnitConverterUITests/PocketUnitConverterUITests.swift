import XCTest

final class PocketUnitConverterUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAppLaunchShowsMainConverter() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["FROM"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["TO"].exists)
    }

    @MainActor
    func testAboutSheetOpensAndCloses() throws {
        let app = XCUIApplication()
        app.launch()

        let aboutButton = app.buttons["About"]
        XCTAssertTrue(aboutButton.waitForExistence(timeout: 5))
        aboutButton.tap()

        let aboutTitle = app.staticTexts["Pocket Unit Converter"]
        XCTAssertTrue(aboutTitle.waitForExistence(timeout: 5))

        // Close via the sheet close button if present; otherwise swipe down.
        let closeButton = app.buttons["Close"]
        if closeButton.exists {
            closeButton.tap()
        } else {
            app.swipeDown()
        }

        XCTAssertTrue(aboutButton.waitForExistence(timeout: 5))
    }
}
