import XCTest

final class AddTeamFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAddFirstTeamFlow() throws {
        let app = XCUIApplication()
        app.launch()

        // Use the floating add button to add a team (similar to adding a person)
        let floatingAddButton = app.buttons["add.person.button"]
        XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 10), "Floating add button should exist")
        floatingAddButton.tap()

        let addTeamMenuItem = app.buttons["Add Team"].firstMatch
        XCTAssertTrue(addTeamMenuItem.waitForExistence(timeout: 3), "Add Team menu item should appear")
        addTeamMenuItem.tap()

        let addTeamNavigationBar = app.navigationBars["Add Team"]
        XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 3), "Add Team sheet should appear")

        let teamNameField = app.textFields["Team Name"]
        XCTAssertTrue(teamNameField.waitForExistence(timeout: 3), "Team Name field should exist")
        teamNameField.tap()
        teamNameField.typeText("Test Team")

        let saveTeamButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 3), "Save button should exist")
        saveTeamButton.tap()

        XCTAssertFalse(addTeamNavigationBar.exists, "Add Team sheet should dismiss")
    }

    func testAddAdditionalTeamFlow() throws {
        // Test team management navigation in isolation (similar to TeamManagementNavigationTests)
        // This avoids UI state issues from prior interactions
        let app = XCUIApplication()
        app.launch()

        // Navigate to team management directly (don't modify app state first)
        let moreMenuButton = app.buttons["More actions menu"]
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 10), "Ellipsis more actions menu button not found")
        moreMenuButton.tap()

        let manageTeamsButton = app.buttons["Manage Teams"]
        XCTAssertTrue(manageTeamsButton.waitForExistence(timeout: 5), "Manage Teams menu item not found")
        manageTeamsButton.tap()

        // Verify we're in team management by checking for navigation title
        let manageTeamsTitle = app.navigationBars["Manage Teams"]
        XCTAssertTrue(manageTeamsTitle.waitForExistence(timeout: 10), "Manage Teams navigation title not found after navigation")

        // Also verify the root element exists
        let teamManagementRoot = app.otherElements["team.management.root"]
        XCTAssertTrue(teamManagementRoot.exists, "TeamManagementView root element should exist")

        // Find and tap add team button in team management
        let addTeamButton = app.buttons["team.management.add.team"]
        XCTAssertTrue(addTeamButton.waitForExistence(timeout: 3), "Add team button should exist in team management")
        addTeamButton.tap()

        let addTeamNavigationBar = app.navigationBars["Add Team"]
        XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 3), "Add Team sheet should appear")

        let teamNameField = app.textFields["Team Name"]
        XCTAssertTrue(teamNameField.waitForExistence(timeout: 3), "Team Name field should exist")
        teamNameField.tap()
        teamNameField.typeText("Additional Team")

        let saveTeamButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 3), "Save button should exist")
        saveTeamButton.tap()

        XCTAssertFalse(addTeamNavigationBar.exists, "Add Team sheet should dismiss")
    }

    func testAddTeamFormValidation() throws {
        let app = XCUIApplication()
        app.launch()

        // Navigate to add team form via floating add button
        let floatingAddButton = app.buttons["add.person.button"]
        XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 10), "Floating add button should exist")
        floatingAddButton.tap()

        let addTeamMenuItem = app.buttons["Add Team"].firstMatch
        XCTAssertTrue(addTeamMenuItem.waitForExistence(timeout: 3), "Add Team menu item should appear")
        addTeamMenuItem.tap()

        let addTeamNavigationBar = app.navigationBars["Add Team"]
        XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 3), "Add Team sheet should appear")

        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")

        // Initially save button should be disabled
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled when form is empty")

        // Fill team name - save button should now be enabled
        let teamNameField = app.textFields["Team Name"]
        XCTAssertTrue(teamNameField.waitForExistence(timeout: 3), "Team Name field should exist")
        teamNameField.tap()
        teamNameField.typeText("Valid Team Name")

        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled when team name is filled")

        // Test cancel button functionality
        let cancelButton = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 3), "Cancel button should exist")
        XCTAssertTrue(cancelButton.isEnabled, "Cancel button should always be enabled")
        cancelButton.tap()

        // Verify sheet dismissed
        XCTAssertFalse(addTeamNavigationBar.exists, "Add Team sheet should dismiss after cancel")
    }
}