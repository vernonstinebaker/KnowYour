import XCTest

final class ArchivedTeamsViewUITests: KnowYourTeamUITestBase {
    
    func testArchivedTeamsNavigationAccessibility() throws {
        let moreMenuButton = app.buttons["More actions menu"]
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: UITestTimeout.standard), "Menu button should be accessible")
        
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
        // Create unique test team and person for this test
        let testTeamName = createUniqueTestTeam()
        let userName = createUniqueTestPerson(firstName: "John", jobTitle: "QA")
        
        addPersonToTeam(personName: userName, teamName: testTeamName)
        
        // Verify "Test Team" exists before archiving by looking for team pills
        let teamPills = app.buttons.matching(identifier: "team.pill")
        let teamExists = teamPills.firstMatch.waitForExistence(timeout: 3)
        XCTAssertTrue(teamExists, "Test Team should exist before archiving")
        
        // Archive the team
        let _ = archiveTeam(named: testTeamName)
        
        // Navigate back to main grid
        navigateBackToRoot(timeout: UITestTimeout.extended)
                
        // Count team pills before archiving to establish baseline
        let teamPillCountBefore = teamPills.count
        XCTAssertGreaterThan(teamPillCountBefore, 0, "Should have at least one team pill before archiving")
        
        // After archiving, team pill count should be reduced
        let teamPillCountAfter = teamPills.count
        XCTAssertLessThan(teamPillCountAfter, teamPillCountBefore, "Team pill count should decrease after archiving")
        XCTAssertTrue(teamPillCountAfter < teamPillCountBefore, "Archived team pill should disappear from main grid")

        // Verify that people remain accessible after team archiving
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", userName)).firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "\(userName) should remain accessible after team is archived")

        // Verify that the person's profile is still accessible
        personCard.tap()
        let profileView = app.buttons["profile.tab.overview"]
        XCTAssertTrue(profileView.waitForExistence(timeout: 5), "Profile should remain accessible after team is archived")
        
        // Navigate back to main grid
        navigateBackToRoot(timeout: UITestTimeout.extended)
        
        // Verify we're back at main grid
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Should return to main view")
    }
}
