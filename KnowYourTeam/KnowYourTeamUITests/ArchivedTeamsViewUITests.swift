import XCTest

final class ArchivedTeamsViewUITests: KnowYourTeamUITestBase {
    
    func testArchivedTeamsNavigationAccessibility() throws {
        app.launch()
        
        // Ensure we have test data
        if !app.buttons["person.Archived"].firstMatch.exists {
            ensureMinimumDataExists()
        }
        
        // Test navigation to archived teams through menu system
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
        app.launch()
        
        // Ensure we have test data
        ensureMinimumDataExists()
        
        // Test team management accessibility that leads to archiving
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
        app.launch()
        
        // Create test data that could be archived
        if !app.buttons["person.Archive"].firstMatch.exists {
            ensureMinimumDataExists()
        }
        
        // Test that main view data remains consistent
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Main view should remain accessible")
        
        // Test person data accessibility for archived team functionality
        let personCard = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person cards should remain accessible for team management")
        
        // Test profile navigation still works
        personCard.tap()
        
        let profileView = app.otherElements["person.profile.root"]
        XCTAssertTrue(profileView.waitForExistence(timeout: 5), "Profile should remain accessible for team association")
        
        // Test Teams tab accessibility (relevant for archived team management)
        let teamsTab = app.buttons["profile.tab.teams"]
        if teamsTab.exists {
            XCTAssertFalse(teamsTab.label.isEmpty, "Teams tab should have accessible label")
            
            teamsTab.tap()
            
            // Test teams content accessibility
            let teamsContent = app.otherElements["profile.teams.content"]
            XCTAssertTrue(teamsContent.waitForExistence(timeout: 3), "Teams content should be accessible")
        }
        
        // Navigate back to main view
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
            
            XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Should return to consistent main view")
        }
    }
}
