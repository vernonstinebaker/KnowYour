import XCTest

final class ElementDebugUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAppLaunches() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 10), "App window should appear")
    }

    func testDebugElementHierarchy() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 10))

        // Wait for the main view to load by checking for navigation elements
        let navigationBar = app.navigationBars.firstMatch
        XCTAssertTrue(navigationBar.waitForExistence(timeout: 10), "Navigation bar should exist")

        // Check that we have some basic UI elements
        XCTAssertGreaterThan(app.buttons.count, 0, "Should have at least some buttons")
        XCTAssertGreaterThan(app.otherElements.count, 0, "Should have at least some UI elements")

        print("Main view loaded successfully with navigation bar and \(app.buttons.count) buttons")
    }
}
