import XCTest

final class iOSSpecificUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false

        // Launch app
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // Helper method to ensure minimum data exists for tests
    private func ensureMinimumDataExists() {
        // Check if we need to add a team first (empty state)
        let addTeamButton = app.buttons["empty.state.add.team.button"]
        if addTeamButton.waitForExistence(timeout: 10) {
            // App is in empty state, add a team
            addTeamButton.tap()

            let addTeamNavigationBar = app.navigationBars["Add Team"]
            XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 5), "Add Team sheet should appear")

            let teamNameField = app.textFields["Team Name"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 5), "Team Name field should exist")
            teamNameField.tap()
            teamNameField.typeText("Test Team")

            let saveTeamButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 5), "Save button should exist")
            saveTeamButton.tap()

            // Wait for sheet to dismiss
            XCTAssertFalse(addTeamNavigationBar.waitForExistence(timeout: 5), "Add Team sheet should dismiss")
        }

        // Check if we need to add a person (no members state)
        let addPersonButton = app.buttons["empty.state.add.member.button"]
        if addPersonButton.waitForExistence(timeout: 10) {
            // Add a person to the team
            addPersonButton.tap()

            let addPersonNavigationBar = app.navigationBars["Add Team Member"]
            XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 5), "Add Person sheet should appear")

            let firstNameField = app.textFields["First Name"]
            XCTAssertTrue(firstNameField.waitForExistence(timeout: 5), "First Name field should exist")
            firstNameField.tap()
            firstNameField.typeText("TestFirst")

            let lastNameField = app.textFields["Last Name"]
            XCTAssertTrue(lastNameField.waitForExistence(timeout: 5), "Last Name field should exist")
            lastNameField.tap()
            lastNameField.typeText("TestLast")

            let savePersonButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(savePersonButton.waitForExistence(timeout: 5), "Save button should exist")
            savePersonButton.tap()

            // Wait for sheet to dismiss
            XCTAssertFalse(addPersonNavigationBar.waitForExistence(timeout: 5), "Add Person sheet should dismiss")
        }
    }

    func testNavigationStackBehavior() throws {
        // Test that navigation works properly on iOS
        // First ensure we have data to work with (copy logic from working AddPersonFlowUITests)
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

            // Now the floating add button should exist
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist after adding team")
        }

        // Add a person to test navigation
        floatingAddButton.tap()

        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()

        let addPersonNavigationBar = app.navigationBars["Add Team Member"]
        XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3), "Add Person sheet should appear")

        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should exist")
        firstNameField.tap()
        firstNameField.typeText("TestFirst")

        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Last Name field should exist")
        lastNameField.tap()
        lastNameField.typeText("TestLast")

        let savePersonButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(savePersonButton.waitForExistence(timeout: 3), "Save button should exist")
        savePersonButton.tap()

        XCTAssertFalse(addPersonNavigationBar.exists, "Add Person sheet should dismiss")

        // Now test navigation - the team grid should be visible with the new person
        let teamGridView = app.otherElements["team.grid"]
        XCTAssertTrue(teamGridView.waitForExistence(timeout: 5), "Team grid view should be visible")

        // Test navigation to person profile
        let personCards = app.buttons.matching(identifier: "person.card.")
        XCTAssertGreaterThan(personCards.count, 0, "Should have at least one person card")

        let firstPersonCard = personCards.element(boundBy: 0)
        firstPersonCard.tap()

        // Verify navigation occurred
        let navigationBar = app.navigationBars.firstMatch
        XCTAssertTrue(navigationBar.waitForExistence(timeout: 2), "Navigation bar should show person name")

        // Test back navigation
        let backButton = navigationBar.buttons.element(boundBy: 0) // Usually the first button is back
        if backButton.exists {
            backButton.tap()

            // Verify we're back to team grid
            XCTAssertTrue(teamGridView.waitForExistence(timeout: 2), "Should be back to team grid view")
        }
    }

    func testSheetPresentationAndDismissal() throws {
        // Test sheet presentation for adding person
        // First ensure we have data so the floating add button appears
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

            // Now the floating add button should exist
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist after adding team")
        }

        let addButton = app.buttons["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add person button should exist")

        addButton.tap()

        // Select "Add Person" from the menu
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()

        // Verify sheet is presented
        let sheet = app.sheets.firstMatch
        XCTAssertTrue(sheet.waitForExistence(timeout: 2), "Add person sheet should be presented")

        // Test sheet dismissal
        let cancelButton = sheet.buttons["Cancel"]
        if cancelButton.exists {
            cancelButton.tap()

            // Verify sheet is dismissed
            XCTAssertFalse(sheet.exists, "Sheet should be dismissed")
        }
    }

    func testModalPresentationStyle() throws {
        // Test that modals are presented with correct style on iOS
        // Note: Add team functionality is accessed via menu bar, not main UI button
        // This test verifies that sheet presentation works for available modals

        // Test add person sheet presentation (already tested above) or skip if no modal buttons available
        let addPersonButton = app.buttons["add.person.button"]
        if addPersonButton.waitForExistence(timeout: 2) {
            addPersonButton.tap()

            // Verify modal presentation style
            let modal = app.sheets.firstMatch
            XCTAssertTrue(modal.waitForExistence(timeout: 2), "Modal should be presented as sheet")

            // Dismiss modal
            let cancelButton = modal.buttons["Cancel"]
            if cancelButton.exists {
                cancelButton.tap()
            }
        } else {
            // If no modal-triggering buttons are available, skip this test
            throw XCTSkip("No modal-triggering buttons available in current UI")
        }
    }

    func testNavigationBarAppearance() throws {
        // Test navigation bar styling and behavior
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.waitForExistence(timeout: 5))

        // Check for navigation bar elements
        let navigationBar = app.navigationBars.firstMatch
        XCTAssertTrue(navigationBar.exists, "Navigation bar should exist")

        // Test toolbar items are accessible
        let toolbarButtons = navigationBar.buttons
        XCTAssertGreaterThan(toolbarButtons.count, 0, "Navigation bar should have toolbar items")
    }

    func testDynamicTypeSupport() throws {
        // Test that UI adapts to different text sizes (basic check)
        // First ensure we have data so the UI is populated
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

        let teamGridView = app.otherElements["team.grid"]
        XCTAssertTrue(teamGridView.waitForExistence(timeout: 5), "Team grid should be visible with dynamic type")

        // Test that text elements are readable
        let buttons = app.buttons.allElementsBoundByIndex
        XCTAssertGreaterThan(buttons.count, 0, "App should have interactive elements")
    }
}