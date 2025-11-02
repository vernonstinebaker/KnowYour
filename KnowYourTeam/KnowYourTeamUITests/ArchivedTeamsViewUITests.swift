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
        // Given: Start with a clean state on main grid
        ensureMainGridView()
        
        // Create a person first who can be added to a team
        let personName = createUniqueUser(firstName: "Archive", lastName: "Tester", jobTitle: "Test Engineer")
        
        // Navigate to team management
        navigateToTeamManagement()
        
        // Create a team through the team management interface
        let teamName = "Archive Consistency Test"
        
        // Tap "Add Team" button
        let addTeamButton = app.buttons["team.management.add.team"]
        XCTAssertTrue(addTeamButton.waitForExistence(timeout: 5), "Add Team button should be available in team management")
        addTeamButton.tap()
        
        // Fill in team name
        let teamNameField = app.textFields["add.team.name.field"]
        XCTAssertTrue(teamNameField.waitForExistence(timeout: 5), "Team name field should appear")
        teamNameField.tap()
        teamNameField.typeText(teamName)
        
        // Save the team
        let saveButton = app.buttons["Save"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Save button should appear")
        saveButton.tap()
        
        // Now add the existing person to this team
        // Select the team we just created
        let teamSelectButton = app.buttons.matching(NSPredicate(format: "identifier CONTAINS[c] 'team.management.team.select' AND label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(teamSelectButton.waitForExistence(timeout: 5), "Team should be selectable in team management")
        teamSelectButton.tap()
        
        // Add existing person to team
        let addExistingButton = app.buttons["team.management.add.member.existing"]
        XCTAssertTrue(addExistingButton.waitForExistence(timeout: 5), "Add existing person button should be available")
        addExistingButton.tap()
        
        // Select the person from the list
        let personCell = app.tables.cells.staticTexts[personName]
        XCTAssertTrue(personCell.waitForExistence(timeout: 5), "Person should be available to add to team")
        
        // First, tap on the person row to select them (this toggles the selection)
        personCell.tap()
        
        // After selecting the person, there should be an "Add (1)" button to confirm
        let addMembersButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Add (1)' OR label CONTAINS[c] 'Add' AND label CONTAINS[c] '1'")).firstMatch
        if addMembersButton.waitForExistence(timeout: 5) {
            addMembersButton.tap()
        } else {
            // Fallback: look for generic Add button
            let genericAddButton = app.buttons["Add"]
            XCTAssertTrue(genericAddButton.waitForExistence(timeout: 2), "Add button should appear after selecting a person")
            genericAddButton.tap()
        }
        
        // Wait for the sheet to dismiss and return to team management
        Thread.sleep(forTimeInterval: 1)
        
        // Navigate back to main grid to verify the setup
        navigateBackToGrid()
        
        // Verify person appears in main view
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person should be visible in main view after being added to team")
        
        // Now archive the team (which should include the person association)
        let teamId = archiveTeam(named: teamName)
        
        // Then: The archived team should no longer be visible on the main grid
        let archivedTeamPill = app.buttons["team.pill.\(teamId)"]
        XCTAssertFalse(archivedTeamPill.exists, "Archived team should not be visible on the main grid")

        // And: The person should still be visible and accessible
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card should remain after team is archived")

        // And: The person's profile should still be accessible
        personCard.tap()
        
        let profileView = app.buttons["profile.tab.overview"]
        XCTAssertTrue(profileView.waitForExistence(timeout: 5), "Profile should remain accessible after team is archived")
        
        // Navigate back to main grid to complete the test
        navigateBackToGrid()
        
        // Verify we're back at main grid
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Should return to main view")
    }
}
