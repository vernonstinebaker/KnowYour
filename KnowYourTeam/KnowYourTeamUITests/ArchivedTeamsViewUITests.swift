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
        // 1) Create unique test team and person
        let testTeamName = createUniqueTestTeam()
        let userName = createUniqueTestPerson(firstName: "John", jobTitle: "QA")
        
        // 2) Add person to the team
        addPersonToTeam(personName: userName, teamName: testTeamName)
                
        // 3) Verify the membership was created in Team Management (person appears in members list)
        //    We are currently on the Team Members detail view for `testTeamName`.
        let memberButton = app.buttons[userName]
        XCTAssertTrue(memberButton.waitForExistence(timeout: UITestTimeout.standard),
                      "Person \(userName) should appear in the team's members list before archiving")
        
        // 4) Archive the team via Team Management helpers
        _ = archiveTeam(named: testTeamName)
        
        // 5) Navigate back to the TeamGridView (All Teams)
        navigateBackToRoot(timeout: UITestTimeout.extended)
        let gridView = app.otherElements[AccessibilityIdentifiers.teamGrid]
        XCTAssertTrue(gridView.waitForExistence(timeout: UITestTimeout.standard),
                      "Should return to main view after archiving team")
        
        // 6) Assert the archived team's pill is no longer present in All Teams
        let archivedTeamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", testTeamName)).firstMatch
        XCTAssertFalse(archivedTeamPill.exists,
                       "Archived team pill should disappear from main grid after archiving")
        
        // 7) Verify the person still appears in All Teams (their card remains visible)
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", userName)).firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: UITestTimeout.standard),
                      "\(userName) should remain visible in All Teams after team is archived")
        
        // 8) Optional: Confirm profile remains accessible
        personCard.tap()
        let profileOverviewTab = app.buttons["profile.tab.overview"]
        XCTAssertTrue(profileOverviewTab.waitForExistence(timeout: UITestTimeout.standard),
                      "Profile should remain accessible after team is archived")
        
        // 9) Navigate back to grid to finish in a stable state
        navigateBackToRoot(timeout: UITestTimeout.extended)
    }
}
