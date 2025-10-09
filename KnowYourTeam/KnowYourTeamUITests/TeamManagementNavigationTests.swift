import XCTest

final class TeamManagementNavigationTests: XCTestCase {
    func testOpenManageTeamsNavigationDisplaysRootIdentifier() throws {
        let app = XCUIApplication()
        app.launch()
        // Open the more actions menu (ellipsis)
        let moreMenuButton = app.buttons["More actions menu"]
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 5), "Ellipsis more actions menu button not found")
        moreMenuButton.tap()
        // Tap Manage Teams
        let manageTeamsButton = app.buttons["Manage Teams"]
        XCTAssertTrue(manageTeamsButton.waitForExistence(timeout: 2), "Manage Teams menu item not found")
        manageTeamsButton.tap()
        // Verify TeamManagementView root accessibility identifier exists
        let root = app.otherElements["team.management.root"]
        XCTAssertTrue(root.waitForExistence(timeout: 5), "TeamManagementView root not found after navigation")
    }
}
