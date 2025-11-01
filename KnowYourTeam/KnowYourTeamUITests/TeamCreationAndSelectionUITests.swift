import XCTest

class TeamCreationAndSelectionUITests: KnowYourTeamUITestBase {
    
    func testCreateAndSelectTeam() throws {
        let teamName = "SimpleTest\(Int(Date().timeIntervalSince1970))"
        
        // Handle both possible app states: empty state or with existing data
        let emptyStateAddTeamButton = app.buttons["empty.state.add.team.button"]
        if emptyStateAddTeamButton.waitForExistence(timeout: 5) {
            // App is in empty state - use the splash screen button
            emptyStateAddTeamButton.tap()
        } else {
            // App has data - use the floating add menu
            let floatingAddButton = app.buttons["add.person.button"]
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist when data is present")
            floatingAddButton.tap()
            
            let addTeamMenuItem = app.buttons["Add Team"].firstMatch
            XCTAssertTrue(addTeamMenuItem.waitForExistence(timeout: 5), "Add Team menu should appear")
            addTeamMenuItem.tap()
        }
        
        let teamNameField = app.textFields["Team Name"]
        let altTeamNameField = app.textFields["add.team.name.field"]
        
        let targetField = teamNameField.exists ? teamNameField : altTeamNameField
        XCTAssertTrue(targetField.waitForExistence(timeout: 5), "Team name field should be visible")
        targetField.tap()
        targetField.typeText(teamName)
        
        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Save button should appear")
        saveButton.tap()
        
        // Navigate to team management
        let moreActionsMenu = app.navigationBars.buttons["More actions menu"]
        XCTAssertTrue(moreActionsMenu.waitForExistence(timeout: 5), "More actions menu should be visible")
        moreActionsMenu.tap()
        
        let manageTeamsButton = app.buttons["Manage Teams"]
        XCTAssertTrue(manageTeamsButton.waitForExistence(timeout: 5), "Manage teams button should be visible")
        manageTeamsButton.tap()
        
        // Check if team was created by looking for it in team management
        let teamButton = app.buttons.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(teamButton.waitForExistence(timeout: 10), "Team button should exist in management view")
        teamButton.tap()
        
        // Verify something on the next screen to confirm navigation
        XCTAssertTrue(app.staticTexts[teamName].waitForExistence(timeout: 5), "Team detail view should be visible")
    }
}
