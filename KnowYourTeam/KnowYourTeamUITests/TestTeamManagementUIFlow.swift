import XCTest

class TeamManagementUIFlow: KnowYourTeamUITestBase {
    
    var testTeamName: String?
    
    func testArchiveTeam() throws {
        let teamName = "ArchiveTest\(Int(Date().timeIntervalSince1970))"
        testTeamName = teamName
        
        // Create team with description
        createTeam(name: teamName)
        
        // Verify team appears in main view - use label to find specific team
        let teamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(teamPill.waitForExistence(timeout: 5), "Team should appear in main view")
        
        // Archive the team
        archiveTeam(named: teamName)
        
        // Verify team is not visible in team management list
        let archivedTeamButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        let archivedTeamButtonDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: archivedTeamButton)
        self.wait(for: [archivedTeamButtonDisappeared], timeout: 5, enforceOrder: true)

        // We are now on the Team Management screen.
        // We can now tap the "View Archived Teams" button.
        let viewArchivedButton = app.buttons["team.management.view.archived"]
        XCTAssertTrue(viewArchivedButton.waitForExistence(timeout: 5), "View Archived Teams button should be available")
        viewArchivedButton.tap()
        
        // Verify we are on the Archived Teams screen
        let archivedTeamsNavigationBar = app.navigationBars["Archived Teams"]
        XCTAssertTrue(archivedTeamsNavigationBar.waitForExistence(timeout: 5), "Archived Teams sheet should open")
        
        // Verify team appears in archived view - look for static text containing the team name
        let archivedTeamText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(archivedTeamText.waitForExistence(timeout:5), "Archived team should appear in archived view")
        
        // Navigate back to the main screen to verify the team pill is gone
        archivedTeamsNavigationBar.buttons["Done"].tap()
        
        // Now we are back on the Team Management screen. Navigate back to the Team Grid.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        // Verify team disappears from main view
        let teamPillDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: teamPill)
        self.wait(for: [teamPillDisappeared], timeout: 5, enforceOrder: true)
    }
    
    func testRestoreTeamFromArchive() throws {
        let teamName = "RestoreTest\(Int(Date().timeIntervalSince1970))"
        testTeamName = teamName
        
        // Create a unique person for this test
        let personName = createUniqueUser(firstName: "Restore", lastName: "Member", jobTitle: "Team Restorer")
        
        // Create team and add person to it
        createTeam(name: teamName)
        selectPerson(named: personName)
        app.buttons["person.3"].tap()
        let assignButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(teamName)"))
        XCTAssertTrue(assignButton.waitForExistence(timeout: 5))
        assignButton.tap()
        
        // Archive the team
        let _ = archiveTeam(named: teamName)
        
        // Navigate to archived teams
        navigateToArchivedTeams()
        
        // Find archived team and tap Restore
        let archivedTeamText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(archivedTeamText.waitForExistence(timeout: 5))
        archivedTeamText.tap()
        
        // Look for restore action (could be Restore button or swipe action)
        let restoreButton = app.buttons["Restore"]
        XCTAssertTrue(restoreButton.waitForExistence(timeout: 3))
        restoreButton.tap()
        
        // Handle restore confirmation if present
        let restoreAlert = app.alerts["Restore Team"]
        if restoreAlert.waitForExistence(timeout: 3) {
            let confirmRestore = restoreAlert.buttons["Restore"]
            confirmRestore.tap()
        }
        
        // Navigate back to main view
        app.navigationBars.buttons["Done"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        // Verify team appears again in main view
        let restoredTeamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(restoredTeamPill.waitForExistence(timeout: 5), "Restored team should appear in main view")
        
        // Verify the person is still a member of the restored team
        navigateToTeamManagement()
        let _ = selectTeam(named: teamName)
        let memberButton = app.buttons[personName]
        XCTAssertTrue(memberButton.waitForExistence(timeout: 5), "Person should still be a member of the restored team")
        
        navigateBackToGrid()
        
        // Also verify the membership appears in the person's profile
        navigateToPersonProfile(personName)
        navigateToTeamsTab()
        
        let currentTeamRow = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'team.history.current.row.'")).firstMatch
        XCTAssertTrue(currentTeamRow.waitForExistence(timeout: 5), "Should have a current team row for the restored team.")
    }
    
    func testDeleteTeam() throws {
        let teamName = "PermanentDeleteTest\(Int(Date().timeIntervalSince1970))"
        testTeamName = teamName
        
        // Create team and verify it appears in the main view
        createTeam(name: teamName)
        let teamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(teamPill.waitForExistence(timeout: 5), "Team should appear in main view")
        
        // Archive the team
        _ = archiveTeam(named: teamName)
        
        // We are now on the Team Management screen. Tap "View Archived Teams".
        let viewArchivedButton = app.buttons["team.management.view.archived"]
        XCTAssertTrue(viewArchivedButton.waitForExistence(timeout: 5), "View Archived Teams button should be available")
        viewArchivedButton.tap()
        
        // Verify we are on the Archived Teams screen
        let archivedTeamsNavigationBar = app.navigationBars["Archived Teams"]
        XCTAssertTrue(archivedTeamsNavigationBar.waitForExistence(timeout: 5), "Archived Teams sheet should open")
        
        // Find archived team and trigger permanent delete
        let archivedTeamText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(archivedTeamText.waitForExistence(timeout: 5))
        archivedTeamText.tap()

        // On the detail screen, look for the delete button
        let deleteButton = app.buttons["Delete Forever"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 5), "Delete Forever button should be available on detail screen")
        deleteButton.tap()
        
        // Handle permanent delete confirmation
        let deleteAlert = app.alerts["Permanently Delete Team"]
        XCTAssertTrue(deleteAlert.waitForExistence(timeout: 5), "Permanent delete confirmation should appear")
        
        let confirmDelete = deleteAlert.buttons["Delete Forever"]
        XCTAssertTrue(confirmDelete.waitForExistence(timeout: 5))
        confirmDelete.tap()
        
        // After deletion, we should be back on the archived teams list.
        // Verify the team is gone from the archived list
        let archivedTeamDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: archivedTeamText, handler: nil)
        wait(for: [archivedTeamDisappeared], timeout: 5)
        
        // Navigate back to main view
        archivedTeamsNavigationBar.buttons["Done"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        // Verify team doesn't appear in main view
        let teamPillDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: teamPill, handler: nil)
        wait(for: [teamPillDisappeared], timeout: 5)
    }
    
    func testEmptyArchivedTeams() throws {
        navigateToTeamManagement()
        
        let viewArchivedButton = app.buttons["team.management.view.archived"]
        XCTAssertTrue(viewArchivedButton.waitForExistence(timeout: 5), "View Archived Teams button should be available")
        viewArchivedButton.tap()
        
        let archivedTeamsNavigationBar = app.navigationBars["Archived Teams"]
        XCTAssertTrue(archivedTeamsNavigationBar.waitForExistence(timeout: 5), "Archived Teams sheet should open")
        
        // Verify empty state is displayed
        let emptyStateMessage = app.staticTexts["No Archived Teams"]
        XCTAssertTrue(emptyStateMessage.waitForExistence(timeout: 5), "Empty state should be displayed when no teams are archived")
        
        // Verify Done button works
        let doneButton = app.navigationBars["Archived Teams"].buttons["Done"]
        XCTAssertTrue(doneButton.waitForExistence(timeout: 5))
        doneButton.tap()
        
        // Should return to team management
        XCTAssertTrue(viewArchivedButton.waitForExistence(timeout: 5), "Should return to team management view")
    }
    
    func testMultipleTeamsArchiveAndRestore() throws {
        let teamName1 = "ArchiveMultiple1\(Int(Date().timeIntervalSince1970))"
        let teamName2 = "ArchiveMultiple2\(Int(Date().timeIntervalSince1970))"
        testTeamName = teamName1 // Will clean up the first one
        
        // Create two teams
        createTeam(name: teamName1)
        createTeam(name: teamName2)
        
        // Archive both teams
        let teamId1 = archiveTeam(named: teamName1)
        _ = archiveTeam(named: teamName2)
        
        // Navigate to archived teams
        navigateToArchivedTeams()
        
        // Verify both teams appear in archived view
        let archivedTeam1 = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName1)).firstMatch
        let archivedTeam2 = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName2)).firstMatch
        XCTAssertTrue(archivedTeam1.waitForExistence(timeout: 5), "First archived team should be visible")
        XCTAssertTrue(archivedTeam2.waitForExistence(timeout: 5), "Second archived team should be visible")
        
        // Restore one team
        archivedTeam1.tap()
        let restoreButton = app.buttons["archived.team.restore.\(teamId1)"]
        XCTAssertTrue(restoreButton.waitForExistence(timeout: 3))
        restoreButton.tap()

        let restoreAlert = app.alerts["Restore Team"]
        if restoreAlert.waitForExistence(timeout: 3) {
            let confirmRestore = restoreAlert.buttons["Restore"]
            confirmRestore.tap()
        }
        
        // Navigate back to main view to verify restoration
        app.navigationBars.buttons["Done"].tap()
        Thread.sleep(forTimeInterval: 1.0)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        let restoredTeamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName1)).firstMatch
        XCTAssertTrue(restoredTeamPill.waitForExistence(timeout: 5), "Restored team should appear in main view")
        
        // Verify second team is still archived
        navigateToArchivedTeams()
        let stillArchivedTeam2 = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName2)).firstMatch
        XCTAssertTrue(stillArchivedTeam2.waitForExistence(timeout: 5), "Non-restored team should remain archived")
    }

    // MARK: - Helper Methods
    
    private func navigateToPersonProfile(_ personName: String) {
        // Use the same pattern as successful tests - look for person card with name containment
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 10), "Person card for '\(personName)' should exist.")
        personCard.tap()
        
        // Wait for profile view to load
        let profileTab = app.buttons["profile.tab.overview"]
        XCTAssertTrue(profileTab.waitForExistence(timeout: 5), "Profile view should have loaded with overview tab.")
    }
    
    private func navigateToTeamsTab() {
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5), "Teams tab should exist.")
        teamsTab.tap()
    }
}
