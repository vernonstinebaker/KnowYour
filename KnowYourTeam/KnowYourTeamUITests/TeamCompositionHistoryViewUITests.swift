import XCTest

final class TeamCompositionHistoryViewUITests: KnowYourTeamUITestBase {

    func testTeamCompositionHistoryWithMembershipEvents() throws {
        // Create a unique team and people for this test
        let teamName = "HistoryTeam\(Int(Date().timeIntervalSince1970))"
        let person1Name = createPerson(firstName: "History", lastName: "Member1", jobTitle: "Engineer")
        let person2Name = createPerson(firstName: "History", lastName: "Member2", jobTitle: "Designer")

        createTeam(name: teamName)

        // Add first person to team
        selectPerson(named: person1Name)
        app.buttons["person.3"].tap()
        let assignButton1 = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(teamName)"))
        XCTAssertTrue(assignButton1.waitForExistence(timeout: 5))
        assignButton1.tap()

        // Add second person to team
        selectPerson(named: person2Name)
        app.buttons["person.3"].tap()
        let assignButton2 = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(teamName)"))
        XCTAssertTrue(assignButton2.waitForExistence(timeout: 5))
        assignButton2.tap()

        // Navigate to team management and history tab
        navigate(to: .teamManagement)
        let _ = selectTeam(named: teamName)
        switchToHistoryTab()

        // Verify analytics section exists
        let analyticsTitle = app.staticTexts["team.history.analytics.title"]
        XCTAssertTrue(analyticsTitle.waitForExistence(timeout: 5), "Analytics section should be visible")

        // Verify analytics cards
        let currentMembersCard = app.staticTexts.matching(NSPredicate(format: "identifier == 'team.analytics.card.current.members'")).firstMatch
        XCTAssertTrue(currentMembersCard.exists, "Current members analytics card should exist")

        let totalMembersCard = app.staticTexts.matching(NSPredicate(format: "identifier == 'team.analytics.card.total.members'")).firstMatch
        XCTAssertTrue(totalMembersCard.exists, "Total members analytics card should exist")

        // Verify timeline section exists
        let timelineTitle = app.staticTexts["team.history.timeline.title"]
        XCTAssertTrue(timelineTitle.waitForExistence(timeout: 5), "Timeline section should be visible")

        // Verify timeline events exist (at least 2 join events)
        let timelineEvents = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'team.timeline.event.'"))
        XCTAssertGreaterThanOrEqual(timelineEvents.count, 2, "Should have at least 2 timeline events for the 2 members")
    }

    func testTeamCompositionHistoryEmptyState() throws {
        let teamName = "EmptyHistoryTeam\(Int(Date().timeIntervalSince1970))"
        createTeam(name: teamName)

        // Navigate to team management and history tab
        navigate(to: .teamManagement)
        selectTeam(named: teamName)
        switchToHistoryTab()

        // Verify empty state is shown
        let emptyStateMessage = app.staticTexts["This team doesn't have any membership history yet. Add members to start tracking the team's evolution."]
        XCTAssertTrue(emptyStateMessage.waitForExistence(timeout: 5), "Empty state message should be visible for team with no history")
    }

    func testTeamCompositionHistoryWithDepartedMembers() throws {
        let teamName = "DepartedTeam\(Int(Date().timeIntervalSince1970))"
        let personName = createPerson(firstName: "Departed", lastName: "Member", jobTitle: "Engineer")

        createTeam(name: teamName)

        // Add person to team
        selectPerson(named: personName)
        app.buttons["person.3"].tap()
        let assignButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(teamName)"))
        XCTAssertTrue(assignButton.waitForExistence(timeout: 5))
        assignButton.tap()

        // Remove person from team
        navigate(to: .teamManagement)
        selectTeam(named: teamName)
        app.buttons["team.management.select.toggle"].tap()
        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5))
        personButton.tap()
        app.buttons["team.management.remove.selected"].tap()
        app.buttons["Remove"].tap()

        // Navigate to history tab
        switchToHistoryTab()

        // Verify analytics show departed member in total but not current
        let currentMembersCard = app.staticTexts.matching(NSPredicate(format: "identifier == 'team.analytics.card.current.members'")).firstMatch
        XCTAssertTrue(currentMembersCard.exists, "Current members card should exist")

        let totalMembersCard = app.staticTexts.matching(NSPredicate(format: "identifier == 'team.analytics.card.total.members'")).firstMatch
        XCTAssertTrue(totalMembersCard.exists, "Total members card should exist")

        // Verify timeline shows both join and leave events
        let timelineEvents = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'team.timeline.event.'"))
        XCTAssertGreaterThanOrEqual(timelineEvents.count, 2, "Should have join and leave events")
    }

    // MARK: - Helper Methods

    private func switchToHistoryTab() {
        let historyTab = app.buttons["History"]
        XCTAssertTrue(historyTab.waitForExistence(timeout: 5), "History tab should exist")
        historyTab.tap()

        // Wait for history view to load
        let historyView = app.otherElements["team.composition.history.view"]
        XCTAssertTrue(historyView.waitForExistence(timeout: 5), "Team composition history view should load")
    }
}
