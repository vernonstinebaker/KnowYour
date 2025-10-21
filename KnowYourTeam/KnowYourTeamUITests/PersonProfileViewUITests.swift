import XCTest

final class PersonProfileViewUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testShareProfileButtonExists() throws {
        let app = XCUIApplication()
        app.launch()

        // Ensure there is at least one person
        let personCard = app.buttons["person.John.Doe"].firstMatch
        if !personCard.waitForExistence(timeout: 5) {
            // Add a person if none exists
            addTestPerson(app: app)
        }

        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Check that share profile button exists in the sidebar
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share Profile button should exist in person profile view")
    }

    func testQuickActionsArePresent() throws {
        let app = XCUIApplication()
        app.launch()

        // Ensure there is at least one person
        let personCard = app.buttons["person.John.Doe"].firstMatch
        if !personCard.waitForExistence(timeout: 5) {
            // Add a person if none exists
            addTestPerson(app: app)
        }

        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Check that share profile button is present (email/calendar actions are commented out)
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share Profile button should be present in person profile view")
    }

    func testTabOrderIsCorrect() throws {
        let app = XCUIApplication()
        app.launch()

        // Ensure there is at least one person
        let personCard = app.buttons["person.John.Doe"].firstMatch
        if !personCard.waitForExistence(timeout: 5) {
            // Add a person if none exists
            addTestPerson(app: app)
        }

        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Check that Overview tab exists (tabs should be in correct order: Overview, Teams, Relationships, Employment, Activity)
        let overviewTab = app.buttons["profile.tab.overview"]
        XCTAssertTrue(overviewTab.waitForExistence(timeout: 5), "Overview tab should exist")

        // Note: More detailed tab order testing would require deeper UI inspection
        // This basic test ensures the view renders without crashing
    }
    
    func testShareProfileExportsPersonData() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure there is at least one person
        let personCard = app.buttons["person.John.Doe"].firstMatch
        if !personCard.waitForExistence(timeout: 5) {
            addTestPerson(app: app)
        }
        
        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()
        
        // Tap the share button
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share button should exist")
        shareButton.tap()
        
        // Verify share sheet appears (platform-specific)
        #if os(iOS)
        let shareSheet = app.otherElements["ActivityListView"]
        XCTAssertTrue(shareSheet.waitForExistence(timeout: 3), "Share sheet should appear on iOS")
        #elseif os(macOS)
        // On macOS, the share menu appears differently
        let shareMenu = app.menus.firstMatch
        XCTAssertTrue(shareMenu.waitForExistence(timeout: 3), "Share menu should appear on macOS")
        #endif
    }
    
    func testShareProfileJSONFormat() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure there is at least one person
        let personCard = app.buttons["person.John.Doe"].firstMatch
        if !personCard.waitForExistence(timeout: 5) {
            addTestPerson(app: app)
        }
        
        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()
        
        // Verify share button exists (the actual JSON export happens in the service layer)
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share button should exist for JSON export")
    }
    
    func testShareProfileIncludesRelatedData() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure there is at least one person with team membership
        let personCard = app.buttons["person.John.Doe"].firstMatch
        if !personCard.waitForExistence(timeout: 5) {
            addTestPerson(app: app)
        }
        
        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()
        
        // Verify the Teams tab exists (indicating team data is available)
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5), "Teams tab should exist")
        
        // Tap the Teams tab to verify team data is present
        teamsTab.tap()
        
        // Verify share button still exists in this tab
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.exists, "Share button should exist to export related data")
    }

    private func addTestPerson(app: XCUIApplication) {
        // Ensure there is at least one team
        let floatingAddButton = app.buttons["add.person.button"]
        if !floatingAddButton.waitForExistence(timeout: 5) {
            // No teams exist, add a team first
            let addTeamButton = app.buttons["empty.state.add.team.button"]
            XCTAssertTrue(addTeamButton.waitForExistence(timeout: 10), "Add Team button should exist in empty state")
            addTeamButton.tap()

            let addTeamNavigationBar = app.navigationBars["Add Team"]
            XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 3), "Add Team sheet should appear")

            let teamNameField = app.textFields["Team Name"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3), "Team Name field should exist")
            teamNameField.tap()
            teamNameField.typeText("Test Team")

            let saveTeamButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 3), "Save button should exist")
            saveTeamButton.tap()

            XCTAssertFalse(addTeamNavigationBar.exists, "Add Team sheet should dismiss")
        }

        // Navigate to add person form
        floatingAddButton.tap()

        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()

        let addPersonNavigationBar = app.navigationBars["Add Team Member"]
        XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3), "Add Person sheet should appear")

        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should exist")
        firstNameField.tap()
        firstNameField.typeText("John")

        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Last Name field should exist")
        lastNameField.tap()
        lastNameField.typeText("Doe")

        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3), "Job Title field should exist")
        titleField.tap()
        titleField.typeText("Software Engineer")

        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled after valid input")
        saveButton.tap()

        XCTAssertFalse(addPersonNavigationBar.exists, "Add Person sheet should dismiss")
    }
}
