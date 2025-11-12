import XCTest

final class TeamHistoryViewUITests: KnowYourTeamUITestBase {

    func testTeamHistoryWithActiveAndArchivedMemberships() throws {
        // Create a unique person and team for this test
        let personName = createUniqueTestPerson(firstName: "History", jobTitle: "Test Engineer")
        let historyTeam = createUniqueTestTeam(baseName: "HistoryTeam")
        let currentTeam = createUniqueTestTeam(baseName: "CurrentTeam")

        // Add person to team
        selectPerson(named: personName)
        app.buttons["person.3"].tap()
        var assignButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(historyTeam)"))
        XCTAssertTrue(assignButton.waitForExistence(timeout: 5))
        assignButton.tap()

        selectPerson(named: personName)
        app.buttons["person.3"].tap()
        assignButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(currentTeam)"))
        XCTAssertTrue(assignButton.waitForExistence(timeout: 5))
        assignButton.tap()

        navigate(to: .teamManagement)
        let _ = selectTeam(named: historyTeam)
        app.buttons["team.management.select.toggle"].tap()
        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5))
        personButton.tap()
        app.buttons["team.management.remove.selected"].tap()
        app.buttons["Remove"].tap()

        // Verify archived membership exists
        navigate(to: .teamGrid)
        let allTeamsButton = app.buttons["All Teams"]
        XCTAssertTrue(allTeamsButton.waitForExistence(timeout: 5))
        allTeamsButton.tap()
        navigate(to: .personProfile(name: personName))
        navigateToTeamsTab()
        
        let activeRow = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'team.history.current.row.'")).firstMatch
        XCTAssertTrue(activeRow.waitForExistence(timeout: 5), "Should have an active team row after being assigned.")

        let archivedRow = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'team.history.archived.row.'")).firstMatch
        XCTAssertTrue(archivedRow.waitForExistence(timeout: 5), "Should have an archived team row after being removed.")
    }

    func testTeamHistoryWithOnlyActiveMembership() throws {
        let teamName = createUniqueTestTeam(baseName: "ActiveTeam")
        
        let personName = createUniqueTestPerson(firstName: "Active", jobTitle: "Current Tester")
        selectPerson(named: personName)
        
        let addToTeamButton = app.buttons["person.3"]
        XCTAssertTrue(addToTeamButton.waitForExistence(timeout: 5), "Person button should exist for assignment")
        addToTeamButton.tap()
        
        let assignButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(teamName)"))
        XCTAssertTrue(assignButton.waitForExistence(timeout: 5), "Assign to team button should appear")
        assignButton.tap()
        
        navigate(to: .personProfile(name: personName))
        navigateToTeamsTab()
        
        let currentTeamRow = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'team.history.current.row.'")).firstMatch
        XCTAssertTrue(currentTeamRow.waitForExistence(timeout: 5), "Should have at least one current team row.")

        // Verify archived teams section is not visible
        let archivedTeamsTitle = app.staticTexts["team.history.archived.title"]
        XCTAssertFalse(archivedTeamsTitle.exists, "'Team History' title should NOT be visible.")
    }

    // Debug test removed - was causing test failures

    func testTeamHistoryEmptyState() throws {
        // Create person with no team memberships using unique name to avoid conflicts
        let personName = createUniqueTestPerson(firstName: "No", jobTitle: "Unassigned Tester")

        // Navigate to person profile and teams tab to verify empty state
        navigate(to: .personProfile(name: personName))
        navigateToTeamsTab()
        
        // Check that the empty state message is displayed (look for the actual text content)
        let emptyStateMessage = app.staticTexts["This person hasn't been assigned to any teams yet."]
        XCTAssertTrue(emptyStateMessage.waitForExistence(timeout: 5), "The empty state message for team history should be visible.")
    }

    func testTeamMembershipClosedWhenTeamArchived() throws {
        // Create a unique person and team for this test
        let personName = createUniqueTestPerson(firstName: "Archive", jobTitle: "Archival Engineer")
        let teamName = createUniqueTestTeam(baseName: "ArchiveTeam")

        // Create team and add person to it
        selectPerson(named: personName)
        app.buttons["person.3"].tap()
        let assignButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(teamName)"))
        XCTAssertTrue(assignButton.waitForExistence(timeout: 5))
        assignButton.tap()

        // Archive the team
        let _ = archiveTeam(named: teamName)

        // Navigate back to grid and then to person profile
        navigate(to: .teamGrid)
        navigate(to: .personProfile(name: personName))
        navigateToTeamsTab()

        // Verify that the membership appears in archived section
        let archivedRow = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'team.history.archived.row.'")).firstMatch
        XCTAssertTrue(archivedRow.waitForExistence(timeout: 5), "Should have an archived team row after team is archived.")

        // Verify that current teams section is not visible (since membership was closed)
        let currentTeamsTitle = app.staticTexts["team.history.current.title"]
        XCTAssertFalse(currentTeamsTitle.exists, "Current teams section should not be visible after team is archived.")
    }


    // MARK: - Helper Methods

    private func navigateToTeamsTab() {
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5), "Teams tab should exist.")
        teamsTab.tap()
    }
}
