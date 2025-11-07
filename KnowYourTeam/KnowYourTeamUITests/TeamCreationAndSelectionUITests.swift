import XCTest

class TeamCreationAndSelectionUITests: KnowYourTeamUITestBase {
    
    func testCreateAndSelectTeam() throws {
        let teamName = "SimpleTest\(Int(Date().timeIntervalSince1970))"
        
        // Open add team sheet (handles both empty state and existing data cases)
        navigate(to: .addTeam)
        
        let teamNameField = app.textFields["add.team.name.field"]
        XCTAssertTrue(teamNameField.waitForExistence(timeout: 5), "Team name field should be visible")
        teamNameField.tap()
        teamNameField.typeText(teamName)
        
        let saveButton = app.buttons["add.team.save.button"]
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
