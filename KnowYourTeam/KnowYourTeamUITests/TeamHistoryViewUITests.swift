import XCTest

final class TeamHistoryViewUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITesting"]
        app.launch()
    }
    
    /// Verifies that when a person has both active and archived memberships,
    /// the view correctly displays both a "Current Teams" and a "Team History" section.
    func testTeamHistoryView_withActiveAndArchivedHistory_displaysBothSections() throws {
        let personName = "History"
        ensurePersonWithTeamHistory(personFirstName: personName)
        
        // Navigate to the person's profile
        let personCard = app.buttons["person.\(personName).Doe"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for '\(personName)' should exist.")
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
    
    /// Verifies that for a person with only a current team membership and no archived history,
    /// the view displays *only* the "Current Teams" section.
    func testTeamHistoryView_withOnlyActiveMembership_displaysOnlyCurrentSection() throws {
        let personName = createTestPerson(firstName: "ActiveOnly", lastName: "User")
        
        // Navigate to person's profile
        let personCard = app.buttons["person.\(personName)"]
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
    
    
    /// Verifies that for a person with no team memberships, the view shows the correct empty state UI.
    func testTeamHistoryView_forNewPerson_displaysEmptyState() throws {
        let personName = createTestPerson(firstName: "New", lastName: "Person")
        
        // Navigate to the new person's profile
        let personCard = app.buttons["person.\(personName)"]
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
    
    /// A helper function to create a uniquely named person for isolated tests.
    @discardableResult
    private func createTestPerson(firstName: String, lastName: String) -> String {
        let fullName = "\(firstName).\(lastName)"
        
        app.buttons["add.person.button"].tap()
        app.buttons["Add Person"].tap()
        
        let firstNameField = app.textFields["First Name"]
        firstNameField.tap()
        firstNameField.typeText(firstName)
        
        let lastNameField = app.textFields["Last Name"]
        lastNameField.tap()
        lastNameField.typeText(lastName)
        
        app.textFields["Job Title"].tap()
        app.textFields["Job Title"].typeText("QA Tester")
        
        app.buttons["Save"].tap()
        
        return fullName
    }
    
    /// Creates two teams, "Alpha" and "Omega".
    /// Creates a person with a specified first name.
    /// Adds the person to "Alpha", archives "Alpha", and then adds them to "Omega".
    /// This sets up a test case with both current and archived team history.
    private func ensurePersonWithTeamHistory(personFirstName: String) {
        // 1. Create Team Alpha if it doesn't exist
        if !app.staticTexts["Alpha"].exists {
            app.buttons["add.person.button"].tap()
            app.buttons["Add Team"].tap()
            let teamNameField = app.textFields["Team Name"]
            teamNameField.tap()
            teamNameField.typeText("Alpha")
            app.buttons["Save"].tap()
        }
        
        // 2. Create Team Omega if it doesn't exist
        if !app.staticTexts["Omega"].exists {
            app.buttons["add.person.button"].tap()
            app.buttons["Add Team"].tap()
            let teamNameField = app.textFields["Team Name"]
            teamNameField.tap()
            teamNameField.typeText("Omega")
            app.buttons["Save"].tap()
        }
        
        // 3. Create the person
        createTestPerson(firstName: personFirstName, lastName: "Doe")
        
        // 4. Add the person to Team Alpha
        let personCard = app.buttons["person.\(personFirstName).Doe"]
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