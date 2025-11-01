import XCTest

final class TeamHistoryViewUITests: KnowYourTeamUITestBase {

    func testTeamHistoryWithActiveAndArchivedMemberships() throws {
        let personName = "History"
        personNameToDelete = "\(personName) Doe"
        ensurePersonWithTeamHistory(personFirstName: personName)

        // Navigate to the person's profile
        let personIdentifier = personName.replacingOccurrences(of: " ", with: ".") + ".Doe"
        let personCard = app.buttons["person.\(personIdentifier)"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for '\(personIdentifier)' should exist.")
        personCard.tap()

        // Navigate to the Teams tab
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5), "Teams tab should exist.")
        teamsTab.tap()

        // --- Verification ---

        // 1. Check for the "Current Teams" section and its content
        let currentTeamsTitle = app.staticTexts["team.history.current.title"]
        XCTAssertTrue(currentTeamsTitle.waitForExistence(timeout: 3), "'Current Teams' title should be visible.")

        let omegaTeamRow = app.otherElements.containing(.staticText, identifier: "Omega").firstMatch
        XCTAssertTrue(omegaTeamRow.waitForExistence(timeout: 3), "Current team 'Omega' should be listed.")

        // 2. Check for the "Team History" section (archived teams) and its content
        let archivedTeamsTitle = app.staticTexts["team.history.archived.title"]
        XCTAssertTrue(archivedTeamsTitle.waitForExistence(timeout: 3), "'Team History' title should be visible.")

        let alphaTeamRow = app.otherElements.containing(.staticText, identifier: "Alpha").firstMatch
        XCTAssertTrue(alphaTeamRow.waitForExistence(timeout: 3), "Archived team 'Alpha' should be listed.")
    }

    func testTeamHistoryWithOnlyActiveMembership() throws {
        let personName = createUniqueUser(firstName: "ActiveOnly", lastName: "User", jobTitle: "QA Tester")
        personNameToDelete = personName

        // Navigate to person's profile
        let personIdentifier = personName.replacingOccurrences(of: " ", with: ".")
        let personCard = app.buttons["person.\(personIdentifier)"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card should exist.")
        personCard.tap()

        // Navigate to Teams tab
        app.buttons["profile.tab.teams"].tap()

        // Add to "Omega" team
        app.buttons["profile.edit.button"].tap()
        app.buttons["Add To Team"].tap()
        app.buttons["Omega"].tap()
        app.buttons["profile.edit.save"].tap()

        // --- Verification ---

        let currentTeamsTitle = app.staticTexts["team.history.current.title"]
        XCTAssertTrue(currentTeamsTitle.waitForExistence(timeout: 3), "'Current Teams' title should be visible.")

        let omegaTeamRow = app.otherElements.containing(.staticText, identifier: "Omega").firstMatch
        XCTAssertTrue(omegaTeamRow.exists, "Current team 'Omega' should be listed.")

        let archivedTeamsTitle = app.staticTexts["team.history.archived.title"]
        XCTAssertFalse(archivedTeamsTitle.exists, "'Team History' title should NOT be visible.")
    }

    func testTeamHistoryEmptyState() throws {
        let personName = createUniqueUser(firstName: "New", lastName: "Person", jobTitle: "QA Tester")
        personNameToDelete = personName

        // Navigate to the new person's profile
        let personIdentifier = personName.replacingOccurrences(of: " ", with: ".")
        let personCard = app.buttons["person.\(personIdentifier)"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for the new person should exist.")
        personCard.tap()

        // Navigate to the Teams tab
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5), "Teams tab should exist.")
        teamsTab.tap()

        // --- Verification ---

        // Check that the empty state message is displayed
        let emptyState = app.staticTexts["This person has not been a member of any teams yet."]
        XCTAssertTrue(emptyState.waitForExistence(timeout: 5), "The empty state message for team history should be visible.")

        // Verify that neither the "Current Teams" nor the "Team History" titles are present
        let currentTeamsTitle = app.staticTexts["team.history.current.title"]
        XCTAssertFalse(currentTeamsTitle.exists, "'Current Teams' title should not exist for an empty state.")

        let archivedTeamsTitle = app.staticTexts["team.history.archived.title"]
        XCTAssertFalse(archivedTeamsTitle.exists, "'Team History' title should not exist for an empty state.")
    }


    // MARK: - Helper Methods

    private func ensurePersonWithTeamHistory(personFirstName: String) {
        // 1. Create Team Alpha if it doesn't exist
        if !app.staticTexts["Alpha"].exists {
            app.buttons["plus.menu.button"].tap()
            app.buttons["Add Team"].tap()
            let teamNameField = app.textFields["add.team.name.field"]
            teamNameField.tap()
            teamNameField.typeText("Alpha")
            app.buttons["add.team.save.button"].tap()
        }

        // 2. Create Team Omega if it doesn't exist
        if !app.staticTexts["Omega"].exists {
            app.buttons["plus.menu.button"].tap()
            app.buttons["Add Team"].tap()
            let teamNameField = app.textFields["add.team.name.field"]
            teamNameField.tap()
            teamNameField.typeText("Omega")
            app.buttons["add.team.save.button"].tap()
        }

        // 3. Create the person
        let _ = createUniqueUser(firstName: personFirstName, lastName: "Doe", jobTitle: "QA Tester")

        let personIdentifier = "\(personFirstName).Doe"
        // 4. Add the person to Team Alpha
        let personCard = app.buttons["person.\(personIdentifier)"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5))
        personCard.tap()

        app.buttons["profile.edit.button"].tap()
        // Ensure on teams tab
        app.buttons["profile.tab.teams"].tap()

        app.buttons["Add To Team"].tap()
        app.buttons["Alpha"].tap() // Add to Alpha
        app.buttons["profile.edit.save"].tap()

        // 5. Archive Team Alpha
        // Navigate back to the main screen to manage teams
        app.navigationBars.buttons.element(boundBy: 0).tap()

        let alphaTeamPill = app.buttons["team.pill.Alpha"]
        XCTAssertTrue(alphaTeamPill.waitForExistence(timeout: 5))
        alphaTeamPill.tap()

        let manageButton = app.buttons["Manage..."].firstMatch
        if manageButton.exists {
            manageButton.tap()
        } else {
            // On macOS the button might be labeled differently or require different interaction
            let macManageButton = app.menuItems["Manage..."]
            if macManageButton.exists {
                macManageButton.tap()
            }
        }

        app.buttons["Archive Team"].tap()

        // 6. Add the person to Team Omega
        // Go back to the person's profile
        XCTAssertTrue(personCard.waitForExistence(timeout: 5))
        personCard.tap()

        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.teams"].tap()

        app.buttons["Add To Team"].tap()
        app.buttons["Omega"].tap() // Add to Omega
        app.buttons["profile.edit.save"].tap()

        // Return to the main content view to leave a clean state for the test
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }
}
