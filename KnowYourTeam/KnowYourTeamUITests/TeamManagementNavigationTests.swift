import XCTest

final class TeamManagementNavigationTests: KnowYourTeamUITestBase {
    func testOpenManageTeamsNavigationDisplaysRootIdentifier() throws {
        let app = XCUIApplication()
        app.launch()

        // Wait for app to be ready
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.waitForExistence(timeout: 10), "Main window should be visible")

        // Open the more actions menu (ellipsis)
        let moreMenuButton = app.buttons["More actions menu"]
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 10), "Ellipsis more actions menu button not found")
        moreMenuButton.tap()

        // Wait a moment for menu to appear
        Thread.sleep(forTimeInterval: 0.5)

        // Tap Manage Teams
        let manageTeamsButton = app.buttons["Manage Teams"]
        XCTAssertTrue(manageTeamsButton.waitForExistence(timeout: 5), "Manage Teams menu item not found")
        manageTeamsButton.tap()

        // Wait for navigation to complete
        Thread.sleep(forTimeInterval: 1.0)

        // Verify navigation to TeamManagementView by checking navigation title
        let navigationBar = app.navigationBars["Manage Teams"]
        XCTAssertTrue(navigationBar.waitForExistence(timeout: 10), "Manage Teams navigation bar not found after navigation")

        // Navigation successful - view is displayed (confirmed by navigation bar presence)
    }
}
