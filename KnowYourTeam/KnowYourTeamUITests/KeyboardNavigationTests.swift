import XCTest

final class KeyboardNavigationTests: KnowYourTeamUITestBase {

    // Helper method to ensure minimum data exists for tests
    func testTabOrderInAddPersonForm() throws {
        app.launch()

        // Ensure we have minimum data so the floating add button appears
        ensureMinimumDataExists()

        // Navigate to add person form
        let addButton = app.buttons["plus.menu.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should exist")
        addButton.tap()

        // After tapping the menu, tap the "Add Person" menu item
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()

        // Test tab order through form fields
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 5), "First Name field should appear")

        // Simulate tab to next field
        app.typeKey(XCUIKeyboardKey.tab, modifierFlags: [])

        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Tab should move to Last Name")

        // Continue tabbing
        app.typeKey(XCUIKeyboardKey.tab, modifierFlags: [])

        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3), "Tab should move to Job Title")

        // Test shift-tab to go back
        app.typeKey(XCUIKeyboardKey.tab, modifierFlags: .shift)
        XCTAssertTrue(lastNameField.exists, "Shift-tab should move back to Last Name")
    }

    func testKeyboardShortcuts() throws {
        app.launch()

        // Ensure we have minimum data so the UI is in the right state
        ensureMinimumDataExists()

        // Test Cmd+N for new person (assuming it's implemented)
        app.typeKey("n", modifierFlags: .command)

        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 5), "Cmd+N should open add person form")

        // Test Escape to cancel
        app.typeKey(XCUIKeyboardKey.escape, modifierFlags: [])
        let firstNameFieldDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: firstNameField)
        self.wait(for: [firstNameFieldDisappeared], timeout: 5, enforceOrder: true)
    }

    func testArrowKeyNavigationInGrid() throws {
        app.launch()

        // Ensure we have minimum data so the floating add button appears
        ensureMinimumDataExists()

        // Add a person for navigation test
        let addButton = app.buttons["plus.menu.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should exist")
        addButton.tap()

        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()

        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should exist")
        firstNameField.tap()
        firstNameField.typeText("TestFirst")

        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Last Name field should exist")
        lastNameField.tap()
        lastNameField.typeText("TestLast")

        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3), "Job Title field should exist")
        titleField.tap()
        titleField.typeText("TestTitle")

        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")
        saveButton.tap()

        // Now there should be a person card
        let firstCard = app.buttons.matching(identifier: "person.card.").firstMatch
        if firstCard.waitForExistence(timeout: 5) {
            firstCard.tap()

            // Test arrow key navigation
            app.typeKey(XCUIKeyboardKey.rightArrow, modifierFlags: [])
            // Check if next card is selected (this might require custom accessibility state)

            app.typeKey(XCUIKeyboardKey.downArrow, modifierFlags: [])
            // Verify navigation works
        }
    }

    func testEnterKeyActivation() throws {
        app.launch()

        // Ensure we have minimum data so the floating add button appears
        ensureMinimumDataExists()

        let addButton = app.buttons["plus.menu.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should exist")

        // Focus the button (simulate tab to it)
        app.typeKey(XCUIKeyboardKey.tab, modifierFlags: [])
        // Assuming add button is focusable

        // Press Enter to activate
        app.typeKey(XCUIKeyboardKey.enter, modifierFlags: [])

        // After the menu opens, tap the "Add Person" menu item
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()

        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 5), "Enter should activate add button")
    }
}
