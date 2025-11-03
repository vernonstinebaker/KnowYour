import XCTest

final class TeamHistoryViewUITests: KnowYourTeamUITestBase {

    func testTeamHistoryWithActiveAndArchivedMemberships() throws {
        // Use the existing John Doe person
        let personName = "John Doe"
        
        // Ensure we have a team available
        seedInitialTeamIfNeeded()

        // Add John Doe to the team using team management
        navigateToTeamManagement()
        let teamId = selectTeam(named: "Initial Team")
        XCTAssertNotNil(teamId, "Should be able to select the Initial Team")
        
        // Add existing member
        let addMemberButton = app.buttons["management.add.member.button"]
        XCTAssertTrue(addMemberButton.waitForExistence(timeout: 5), "Add member button should exist")
        addMemberButton.tap()
        
        let addExistingButton = app.buttons["team.management.add.member.existing"]
        XCTAssertTrue(addExistingButton.waitForExistence(timeout: 5), "Add existing member button should appear")
        addExistingButton.tap()
        
        // Select John Doe from the list
        let personCell = app.tables.cells.staticTexts[personName]
        XCTAssertTrue(personCell.waitForExistence(timeout: 5), "John Doe should appear in the member selection list")
        personCell.tap()
        
        let doneButton = app.buttons["Done"]
        XCTAssertTrue(doneButton.waitForExistence(timeout: 5), "Done button should appear")
        doneButton.tap()
        
        // Now archive the team to create archived membership
        let editButton = app.buttons["team.management.edit.button"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 5), "Edit button should exist")
        editButton.tap()
        
        let archiveButton = app.buttons["team.management.archive.button"]
        XCTAssertTrue(archiveButton.waitForExistence(timeout: 5), "Archive button should exist")
        archiveButton.tap()
        
        let archiveAlert = app.alerts["Archive Team?"]
        XCTAssertTrue(archiveAlert.waitForExistence(timeout: 5), "Archive confirmation should appear")
        let confirmArchive = archiveAlert.buttons["Archive"]
        confirmArchive.tap()
        
        // Navigate to person profile and teams tab to verify
        navigateToPersonProfile(personName)
        navigateToTeamsTab()

        // Verify that both current and archived sections appear
        XCTAssertTrue(app.staticTexts["team.history.current.title"].waitForExistence(timeout: 3), "'Current Teams' title should be visible.")
        XCTAssertTrue(app.staticTexts["team.history.archived.title"].waitForExistence(timeout: 3), "'Team History' title should be visible.")

        // Verify team rows exist using proper identifiers
        let currentTeamRows = app.otherElements.matching(identifier: "team.history.current.row.*")
        let archivedTeamRows = app.otherElements.matching(identifier: "team.history.archived.row.*")
        
        XCTAssertGreaterThan(currentTeamRows.count, 0, "Should have at least one current team row.")
        XCTAssertGreaterThan(archivedTeamRows.count, 0, "Should have at least one archived team row.")
    }

    func testTeamHistoryWithOnlyActiveMembership() throws {
        // Ensure we have a team available
        seedInitialTeamIfNeeded()

        // Ensure we have a person available
        ensureMinimumDataExists()

        // Add the person to the team using grid view selection mechanism
        let selectButton = app.buttons.matching(identifier: "checkmark.circle").firstMatch
        XCTAssertTrue(selectButton.waitForExistence(timeout: 10), "Selection mode button should exist")
        selectButton.tap()

        // Select the person
        let personCard = app.buttons["person.John.Doe"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card should exist in selection mode")
        personCard.tap()

        // Click the "Add to Team" button (three people icon)
        let addToTeamButton = app.buttons["Add selected to team"]
        XCTAssertTrue(addToTeamButton.waitForExistence(timeout: 5), "Add to Team button should appear in selection mode")
        addToTeamButton.tap()

        // Select the team from the sheet
        let teamButton = app.buttons["Assign to team: Initial Team. 0 members."]
        XCTAssertTrue(teamButton.waitForExistence(timeout: 5), "Team selection should appear")
        teamButton.tap()

        // Navigate to person profile and teams tab to verify
        navigateToPersonProfile("John Doe")
        navigateToTeamsTab()

        XCTAssertTrue(app.staticTexts["team.history.current.title"].waitForExistence(timeout: 3), "'Current Teams' title should be visible.")

        let currentTeamRows = app.otherElements.matching(identifier: "team.history.current.row.*")
        XCTAssertGreaterThan(currentTeamRows.count, 0, "Should have at least one current team row.")

        let archivedTeamsTitle = app.staticTexts["team.history.archived.title"]
        XCTAssertFalse(archivedTeamsTitle.exists, "'Team History' title should NOT be visible.")
    }

    func testDebugAppState() throws {
        print("=== DEBUG: Initial app state ===")
        print(app.debugDescription)
        XCTFail("Debug output captured")
    }

    func testTeamHistoryEmptyState() throws {
        // Create person with no team memberships
        let personName = createUniqueUser(firstName: "No", lastName: "Teams", jobTitle: "Tester")
        personNameToDelete = personName

        // Navigate and verify empty state
        navigateToPersonProfile(personName)
        navigateToTeamsTab()

        // Check that the empty state message is displayed
        let emptyState = app.otherElements["team.history.empty.state"]
        XCTAssertTrue(emptyState.waitForExistence(timeout: 5), "The empty state message for team history should be visible.")

        // Verify that neither the "Current Teams" nor the "Team History" titles are present
        let currentTeamsTitle = app.staticTexts["team.history.current.title"]
        XCTAssertFalse(currentTeamsTitle.exists, "'Current Teams' title should not exist for an empty state.")

        let archivedTeamsTitle = app.staticTexts["team.history.archived.title"]
        XCTAssertFalse(archivedTeamsTitle.exists, "'Team History' title should not exist for an empty state.")
    }


    // MARK: - Helper Methods

    private func navigateToPersonProfile(_ personName: String) {
        let personIdentifier = personName.replacingOccurrences(of: " ", with: ".")
        let personCard = app.buttons["person.\(personIdentifier)"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for '\(personIdentifier)' should exist.")
        personCard.tap()
    }

    private func navigateToTeamsTab() {
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5), "Teams tab should exist.")
        teamsTab.tap()
    }
}
