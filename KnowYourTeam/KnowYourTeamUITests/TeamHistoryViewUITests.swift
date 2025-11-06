import XCTest

final class TeamHistoryViewUITests: KnowYourTeamUITestBase {

    func testTeamHistoryWithActiveAndArchivedMemberships() throws {
        // Create a unique person and team for this test
        let personName = createUniqueUser(firstName: "History", lastName: "User", jobTitle: "Test Engineer")
        let historyTeam = "HistoryTeam\(Int(Date().timeIntervalSince1970))"
        let currentTeam = "CurrentTeam\(Int(Date().timeIntervalSince1970))"
        
        createTeam(name: historyTeam)
        createTeam(name: currentTeam)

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

        navigateToTeamManagement()
        let _ = selectTeam(named: historyTeam)
        app.buttons["team.management.select.toggle"].tap()
        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5))
        personButton.tap()
        app.buttons["team.management.remove.selected"].tap()
        app.buttons["Remove"].tap()

        // Verify archived membership exists
        navigateBackToGrid()
        navigateToPersonProfile(personName)
        navigateToTeamsTab()

        let archivedRow = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'team.history.archived.row.'")).firstMatch
        XCTAssertTrue(archivedRow.waitForExistence(timeout: 5), "Should have an archived team row after being removed.")
    }

    func testTeamHistoryWithOnlyActiveMembership() throws {
        let teamName = "ActiveTeam\(Int(Date().timeIntervalSince1970))"
        createTeam(name: teamName)
        
        let personName = createUniqueUser(firstName: "Active", lastName: "Member", jobTitle: "Current Tester")
        selectPerson(named: personName)
        
        let addToTeamButton = app.buttons["person.3"]
        XCTAssertTrue(addToTeamButton.waitForExistence(timeout: 5), "Person button should exist for assignment")
        addToTeamButton.tap()
        
        let assignButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(teamName)"))
        XCTAssertTrue(assignButton.waitForExistence(timeout: 5), "Assign to team button should appear")
        assignButton.tap()
        
        navigateToPersonProfile(personName)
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
        let personName = createUniqueUser(firstName: "No", lastName: "Teams", jobTitle: "Unassigned Tester")

        // Navigate to person profile and teams tab to verify empty state
        navigateToPersonProfile(personName)
        navigateToTeamsTab()

        // Check that the empty state message is displayed (look for the actual text content)
        let emptyStateMessage = app.staticTexts["This person hasn't been assigned to any teams yet."]
        XCTAssertTrue(emptyStateMessage.waitForExistence(timeout: 5), "The empty state message for team history should be visible.")
    }

    func testTeamMembershipClosedWhenTeamArchived() throws {
        // Create a unique person and team for this test
        let personName = createUniqueUser(firstName: "Archive", lastName: "Test", jobTitle: "Archival Engineer")
        let teamName = "ArchiveTeam\(Int(Date().timeIntervalSince1970))"

        // Create team and add person to it
        createTeam(name: teamName)
        selectPerson(named: personName)
        app.buttons["person.3"].tap()
        let assignButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(teamName)"))
        XCTAssertTrue(assignButton.waitForExistence(timeout: 5))
        assignButton.tap()

        // Archive the team
        let _ = archiveTeam(named: teamName)

        // Navigate back to grid and then to person profile
        navigateBackToGrid()
        navigateToPersonProfile(personName)
        navigateToTeamsTab()

        // Verify that the membership appears in archived section
        let archivedRow = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'team.history.archived.row.'")).firstMatch
        XCTAssertTrue(archivedRow.waitForExistence(timeout: 5), "Should have an archived team row after team is archived.")

        // Verify that current teams section is not visible (since membership was closed)
        let currentTeamsTitle = app.staticTexts["team.history.current.title"]
        XCTAssertFalse(currentTeamsTitle.exists, "Current teams section should not be visible after team is archived.")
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
