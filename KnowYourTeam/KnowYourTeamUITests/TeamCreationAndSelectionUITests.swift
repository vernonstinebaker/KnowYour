import XCTest

class TeamCreationAndSelectionUITests: KnowYourTeamUITestBase {
    
    func testCreateAndSelectTeam() throws {
        let teamName = createUniqueTestTeam(baseName: "SimpleTest")
        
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
