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
        let app = XCUIApplication()
        app.launch()

        // Ensure there is at least one team
        let floatingAddButton = app.buttons["add.person.button"]
        if !floatingAddButton.waitForExistence(timeout: 5) {
            // No teams exist, add a team first
            let addTeamButton = app.buttons["empty.state.add.team.button"]
            XCTAssertTrue(addTeamButton.waitForExistence(timeout: 10), "Add Team button should exist in empty state")
            addTeamButton.tap()

            let addTeamNavigationBar = app.navigationBars["Add Team"]
            XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 3), "Add Team sheet should appear")

            let teamNameField = app.textFields["Team Name"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3), "Team Name field should exist")
            teamNameField.tap()
            teamNameField.typeText("Initial Team")

            let saveTeamButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 3), "Save button should exist")
            saveTeamButton.tap()

            XCTAssertFalse(addTeamNavigationBar.exists, "Add Team sheet should dismiss")

            // Now the floating add button should exist
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist after adding initial team")
        }

        // Navigate to team management
        let moreMenuButton = app.buttons["More actions menu"]
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 10), "Ellipsis more actions menu button not found")
        moreMenuButton.tap()

        let manageTeamsButton = app.buttons["Manage Teams"]
        XCTAssertTrue(manageTeamsButton.waitForExistence(timeout: 5), "Manage Teams menu item not found")
        manageTeamsButton.tap()

        // Verify we're in team management
        let teamManagementRoot = app.otherElements["team.management.root"]
        XCTAssertTrue(teamManagementRoot.waitForExistence(timeout: 10), "TeamManagementView root not found after navigation")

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