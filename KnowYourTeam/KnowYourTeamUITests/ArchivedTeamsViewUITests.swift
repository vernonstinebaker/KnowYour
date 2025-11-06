import XCTest

final class ArchivedTeamsViewUITests: KnowYourTeamUITestBase {
    
    func testArchivedTeamsNavigationAccessibility() throws {
        let moreMenuButton = app.buttons["More actions menu"]
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 5), "Menu button should be accessible")
        
        moreMenuButton.tap()
        
        // Test that archived teams option is accessible (if implemented)
        let archivedTeamsButton = app.buttons["Archived Teams"].firstMatch
        if archivedTeamsButton.waitForExistence(timeout: 3) {
            XCTAssertFalse(archivedTeamsButton.label.isEmpty, "Archived teams button should have accessible label")
            
            archivedTeamsButton.tap()
            
            // Test archived teams view accessibility
            let archivedTeamsView = app.otherElements["archived.teams.view"]
            XCTAssertTrue(archivedTeamsView.waitForExistence(timeout: 5), "Archived teams view should be accessible")
            
            // Test navigation back from archived teams
            let backButton = app.navigationBars.buttons.firstMatch
            if backButton.exists {
                XCTAssertFalse(backButton.label.isEmpty, "Back button should have accessible label")
                backButton.tap()
                
                let gridView = app.otherElements["team.grid"]
                XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Should return to main view from archived teams")
            }
        }
    }
    
    func testArchivedTeamsViewContentAccessibility() throws {
        let moreMenuButton = app.buttons["More actions menu"]
        moreMenuButton.tap()
        
        let manageTeamsButton = app.buttons["Manage Teams"].firstMatch
        XCTAssertTrue(manageTeamsButton.waitForExistence(timeout: 3), "Manage teams should be accessible")
        
        manageTeamsButton.tap()
        
        // Test team management interface accessibility
        let teamManagementView = app.collectionViews["team.management.root"]
        XCTAssertTrue(teamManagementView.waitForExistence(timeout: 5), "Team management should be accessible")
        
        // Test that team actions are accessible
        let teamRow = app.otherElements.matching(identifier: "team.row").firstMatch
        if teamRow.waitForExistence(timeout: 3) {
            XCTAssertFalse(teamRow.label.isEmpty, "Team rows should have accessible labels")
            
            // Look for team action buttons (edit/delete/archive)
            let editButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'edit'")).firstMatch
            let deleteButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'delete' OR label CONTAINS[c] 'remove'")).firstMatch
            
            // At least one action should be accessible
            XCTAssertTrue(editButton.exists || deleteButton.exists, "Team actions should be accessible")
        }
        
        // Navigate back
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
        }
    }
    
    func testDataConsistencyForArchivedTeams() throws {
        // Ensure we're on the main grid and have required test data
        ensureMainGridView()
        seedInitialTeamIfNeeded() // Creates "Initial Team" if needed
        ensureMinimumDataExists() // Ensures John Doe exists
        
        // Create "Test Team" specifically for this test
        let testTeamName = "Test Team"
        createTeam(name: testTeamName)
        
        // Add John Doe to Test Team before archiving
        addPersonToTeam(personName: "John Doe", teamName: testTeamName)
        
        // Verify "Test Team" exists before archiving
        let teamExists = app.buttons[testTeamName].waitForExistence(timeout: 3)
        XCTAssertTrue(teamExists, "Test Team should exist before archiving")
        
        // Archive the team
        let teamId = archiveTeam(named: testTeamName)
        
        // Navigate back to main grid
        navigateBackToGrid()
        
        // Verify that the archived team is no longer visible on the main grid
        // Check for team pill removal with multiple patterns
        let teamPillPatterns = [
            "team.pill.\(teamId)",
            "team.pill.Test Team",
            testTeamName
        ]
        
        var teamPillDisappeared = false
        for pattern in teamPillPatterns {
            let teamPill = app.buttons[pattern]
            if teamPill.exists {
                let disappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: teamPill)
                wait(for: [disappeared], timeout: 5)
                teamPillDisappeared = true
                break
            }
        }
        
        XCTAssertTrue(teamPillDisappeared, "Archived team pill should disappear from main grid")

        // Verify that people remain accessible after team archiving
        let personCard = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "John Doe should remain accessible after team is archived")

        // Verify that the person's profile is still accessible
        personCard.tap()
        let profileView = app.buttons["profile.tab.overview"]
        XCTAssertTrue(profileView.waitForExistence(timeout: 5), "Profile should remain accessible after team is archived")
        
        // Navigate back to main grid
        navigateBackToGrid()
        
        // Verify we're back at main grid
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Should return to main view")
    }
}
