import XCTest

class TeamDeletionUITests: KnowYourTeamUITestBase {
    
    var deletionTestTeamName: String?
    
    func testArchiveTeamWorkflow() throws {
        let teamName = "ArchiveTest\(Int(Date().timeIntervalSince1970))"
        deletionTestTeamName = teamName
        
        // Create team with description
        createTeam(name: teamName)
        
        // Verify team appears in main view - use label to find specific team
        let teamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(teamPill.waitForExistence(timeout: 5), "Team should appear in main view")
        
        // Archive the team
        archiveTeam(named: teamName)
        
        // Verify team disappears from main view
        XCTAssertFalse(teamPill.exists, "Archived team should not appear in main view")
        
        // Navigate to archived teams to verify it appears there
        navigateToArchivedTeams()
        
        // Verify team appears in archived view
        let archivedTeamRow = app.otherElements.containing(.staticText, identifier: teamName).firstMatch
        XCTAssertTrue(archivedTeamRow.waitForExistence(timeout: 5), "Archived team should appear in archived view")
    }
    
    func testRestoreArchivedTeam() throws {
        let teamName = "RestoreTest\(Int(Date().timeIntervalSince1970))"
        deletionTestTeamName = teamName
        
        // Create and archive team
        createTeam(name: teamName)
        archiveTeam(named: teamName)
        
        // Navigate to archived teams
        navigateToArchivedTeams()
        
        // Find archived team and tap Restore
        let archivedTeamRow = app.otherElements.containing(.staticText, identifier: teamName).firstMatch
        XCTAssertTrue(archivedTeamRow.waitForExistence(timeout: 5))
        archivedTeamRow.tap()
        
        // Look for restore action (could be Restore button or swipe action)
        let restoreButton = app.buttons["Restore Team"]
        if restoreButton.waitForExistence(timeout: 3) {
            restoreButton.tap()
        } else {
            // Try swipe to reveal restore action
            archivedTeamRow.swipeLeft()
            let restoreAction = app.buttons["Restore"]
            XCTAssertTrue(restoreAction.waitForExistence(timeout: 3))
            restoreAction.tap()
        }
        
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
    }
    
    func testPermanentDeleteFromArchived() throws {
        let teamName = "PermanentDeleteTest\(Int(Date().timeIntervalSince1970))"
        deletionTestTeamName = teamName
        
        // Create and archive team
        createTeam(name: teamName)
        archiveTeam(named: teamName)
        
        // Navigate to archived teams
        navigateToArchivedTeams()
        
        // Find archived team and trigger permanent delete
        let archivedTeamRow = app.otherElements.containing(.staticText, identifier: teamName).firstMatch
        XCTAssertTrue(archivedTeamRow.waitForExistence(timeout: 5))
        archivedTeamRow.tap()
        
        // Look for delete action
        let deleteButton = app.buttons["Delete Forever"]
        if deleteButton.waitForExistence(timeout: 3) {
            deleteButton.tap()
        } else {
            // Try swipe to reveal delete action
            archivedTeamRow.swipeLeft()
            let deleteAction = app.buttons["Delete"]
            XCTAssertTrue(deleteAction.waitForExistence(timeout: 3))
            deleteAction.tap()
        }
        
        // Handle permanent delete confirmation
        let deleteAlert = app.alerts["Permanently Delete Team"]
        XCTAssertTrue(deleteAlert.waitForExistence(timeout: 5), "Permanent delete confirmation should appear")
        
        let confirmDelete = deleteAlert.buttons["Delete Forever"]
        XCTAssertTrue(confirmDelete.waitForExistence(timeout: 5))
        confirmDelete.tap()
        
        // Verify team is completely removed
        let deletedTeamRow = app.otherElements.containing(.staticText, identifier: teamName).firstMatch
        XCTAssertFalse(deletedTeamRow.exists, "Permanently deleted team should disappear immediately")
        
        // Navigate back to main view
        app.navigationBars.buttons["Done"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        // Verify team doesn't appear in main view
        let deletedTeamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertFalse(deletedTeamPill.exists, "Permanently deleted team should not appear in main view")
    }
    
    func testDataPreservationInArchive() throws {
        let teamName = "DataPreservation\(Int(Date().timeIntervalSince1970))"
        deletionTestTeamName = teamName
        
        // Create team
        createTeam(name: teamName)
        
        // Add a person to the team
        let personName = createUniqueUser(firstName: "Archive", lastName: "Member", jobTitle: "Tester")
        
        // Navigate to team management and add person to team
        navigateToTeamManagement()
        selectTeam(named: teamName)
        
        // Add person to team
        let addMemberButton = app.buttons["team.management.add.member.existing"]
        XCTAssertTrue(addMemberButton.waitForExistence(timeout: 5))
        addMemberButton.tap()
        
        let personRow = app.tables.cells.staticTexts[personName]
        XCTAssertTrue(personRow.waitForExistence(timeout: 5))
        personRow.tap()
        
        let doneButton = app.buttons["Done"]
        XCTAssertTrue(doneButton.waitForExistence(timeout: 5))
        doneButton.tap()
        
        // Verify person was added to team (appears in members list)
        let memberRow = app.otherElements.containing(.staticText, identifier: personName).firstMatch
        XCTAssertTrue(memberRow.waitForExistence(timeout: 5), "Person should be visible as team member")
        
        // Archive the team
        archiveTeam(named: teamName)
        
        // Navigate back to main view and then to person's profile
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        let personIdentifier = personName.replacingOccurrences(of: " ", with: ".")
        let personCard = app.buttons["person.\(personIdentifier)"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5))
        personCard.tap()
        
        // Check Teams tab to verify team appears in history
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5))
        teamsTab.tap()
        
        // Verify team appears in archived section
        let archivedTeamsTitle = app.staticTexts["team.history.archived.title"]
        XCTAssertTrue(archivedTeamsTitle.waitForExistence(timeout: 3), "Archived team should appear in person's team history")
        
        let archivedTeamRow = app.otherElements.containing(.staticText, identifier: teamName).firstMatch
        XCTAssertTrue(archivedTeamRow.exists, "Archived team should be visible in person's team history")
    }
    
    func testDeleteFromTeamManagementView() throws {
        let teamName = "DeleteFromManagement\(Int(Date().timeIntervalSince1970))"
        deletionTestTeamName = teamName
        
        // Create team
        createTeam(name: teamName)
        
        // Navigate to team management and select team
        navigateToTeamManagement()
        selectTeam(named: teamName)
        
        // Enter edit mode and look for Delete Team option
        let editButton = app.buttons["team.management.edit.button"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 5))
        editButton.tap()
        
        // Look for Archive Team button (which leads to soft delete)
        let archiveButton = app.buttons["team.management.archive.button"]
        XCTAssertTrue(archiveButton.waitForExistence(timeout: 5), "Archive Team button should be available in edit mode")
        
        // Tap Archive Team
        archiveButton.tap()
        
        // Confirm archive
        let archiveAlert = app.alerts["Archive Team?"]
        XCTAssertTrue(archiveAlert.waitForExistence(timeout: 5))
        let confirmArchive = archiveAlert.buttons["Archive"]
        confirmArchive.tap()
        
        // Verify team is archived
        let teamButton = app.buttons[teamName]
        XCTAssertFalse(teamButton.exists, "Archived team should not be visible in team management")
    }
    
    func testEmptyArchivedTeamsState() throws {
        // Navigate to archived teams without any archived teams
        navigateToArchivedTeams()
        
        // Verify empty state is displayed
        let emptyStateMessage = app.staticTexts["There are no archived teams."]
        XCTAssertTrue(emptyStateMessage.waitForExistence(timeout: 5), "Empty state should be displayed when no teams are archived")
        
        // Verify Done button works
        let doneButton = app.buttons["Done"]
        XCTAssertTrue(doneButton.waitForExistence(timeout: 5))
        doneButton.tap()
        
        // Should return to team management
        let teamManagementView = app.otherElements["team.management.root"]
        XCTAssertTrue(teamManagementView.waitForExistence(timeout: 5), "Should return to team management view")
    }
    
    func testMultipleTeamsArchiveAndRestore() throws {
        let teamName1 = "ArchiveMultiple1\(Int(Date().timeIntervalSince1970))"
        let teamName2 = "ArchiveMultiple2\(Int(Date().timeIntervalSince1970))"
        deletionTestTeamName = teamName1 // Will clean up the first one
        
        // Create two teams
        createTeam(name: teamName1)
        createTeam(name: teamName2)
        
        // Archive both teams
        archiveTeam(named: teamName1)
        archiveTeam(named: teamName2)
        
        // Navigate to archived teams
        navigateToArchivedTeams()
        
        // Verify both teams appear in archived view
        let archivedTeam1 = app.otherElements.containing(.staticText, identifier: teamName1).firstMatch
        let archivedTeam2 = app.otherElements.containing(.staticText, identifier: teamName2).firstMatch
        XCTAssertTrue(archivedTeam1.waitForExistence(timeout: 5), "First archived team should be visible")
        XCTAssertTrue(archivedTeam2.waitForExistence(timeout: 5), "Second archived team should be visible")
        
        // Restore one team
        archivedTeam1.tap()
        let restoreButton = app.buttons["Restore Team"]
        if restoreButton.waitForExistence(timeout: 3) {
            restoreButton.tap()
        } else {
            archivedTeam1.swipeLeft()
            let restoreAction = app.buttons["Restore"]
            restoreAction.tap()
        }
        
        // Navigate back to main view to verify restoration
        app.navigationBars.buttons["Done"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        let restoredTeamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName1)).firstMatch
        XCTAssertTrue(restoredTeamPill.waitForExistence(timeout: 5), "Restored team should appear in main view")
        
        // Verify second team is still archived
        navigateToArchivedTeams()
        let stillArchivedTeam2 = app.otherElements.containing(.staticText, identifier: teamName2).firstMatch
        XCTAssertTrue(stillArchivedTeam2.waitForExistence(timeout: 5), "Non-restored team should remain archived")
    }
    
    // MARK: - Helper Methods
    
    private func navigateToTeamManagement() {
        app.navigationBars.buttons["More actions menu"].tap()
        app.buttons["Manage Teams"].tap()
        
        // Wait for team management elements to be available
        let manageTeamsButton = app.buttons["Manage Teams"]
        XCTAssertFalse(manageTeamsButton.exists, "Should be in team management view")
        
        // Look for team management interface elements
        let addTeamButton = app.buttons["team.management.add.team"]
        if !addTeamButton.waitForExistence(timeout: 5) {
            // Fallback: just wait for navigation to complete
            Thread.sleep(forTimeInterval: 1)
        }
    }
    
    private func navigateToArchivedTeams() {
        navigateToTeamManagement()
        
        let viewArchivedButton = app.buttons["team.management.view.archived"]
        XCTAssertTrue(viewArchivedButton.waitForExistence(timeout: 5), "View Archived Teams button should be available")
        viewArchivedButton.tap()
        
        let archivedTeamsView = app.otherElements["archived.teams.root"]
        XCTAssertTrue(archivedTeamsView.waitForExistence(timeout: 5), "Archived Teams view should load")
    }
    
    private func selectTeam(named teamName: String) {
        // Look for team by label containing the team name and tap the "Open" button
        let teamButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@ AND label CONTAINS[c] 'Open'", teamName)).firstMatch
        XCTAssertTrue(teamButton.waitForExistence(timeout: 10), "Team '\(teamName)' should be visible in team management")
        teamButton.tap()
    }
    
    private func archiveTeam(named teamName: String) {
        navigateToTeamManagement()
        selectTeam(named: teamName)
        
        let editButton = app.buttons["team.management.edit.button"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 5))
        editButton.tap()
        
        let archiveButton = app.buttons["team.management.archive.button"]
        XCTAssertTrue(archiveButton.waitForExistence(timeout: 5))
        archiveButton.tap()
        
        let archiveAlert = app.alerts["Archive Team?"]
        XCTAssertTrue(archiveAlert.waitForExistence(timeout: 5))
        let confirmArchive = archiveAlert.buttons["Archive"]
        confirmArchive.tap()
        
        // Navigate back to main view
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }
}