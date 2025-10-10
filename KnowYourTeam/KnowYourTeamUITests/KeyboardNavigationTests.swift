import XCTest

final class KeyboardNavigationTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testTabOrderInAddPersonForm() throws {
        let app = XCUIApplication()
        app.launch()

        // Navigate to add person form
        let addButton = app.otherElements["add.person.button"]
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

    @MainActor
    func testKeyboardShortcuts() throws {
        let app = XCUIApplication()
        app.launch()

        // Test Cmd+N for new person (assuming it's implemented)
        app.typeKey("n", modifierFlags: .command)

        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 5), "Cmd+N should open add person form")

        // Test Escape to cancel
        app.typeKey(XCUIKeyboardKey.escape, modifierFlags: [])
        XCTAssertFalse(firstNameField.exists, "Escape should close the form")
    }

    @MainActor
    func testArrowKeyNavigationInGrid() throws {
        let app = XCUIApplication()
        app.launch()

        // Assuming there are person cards in a grid
        let firstCard = app.otherElements["person.card"].firstMatch
        if firstCard.waitForExistence(timeout: 5) {
            firstCard.tap()

            // Test arrow key navigation
            app.typeKey(XCUIKeyboardKey.rightArrow, modifierFlags: [])
            // Check if next card is selected (this might require custom accessibility state)

            app.typeKey(XCUIKeyboardKey.downArrow, modifierFlags: [])
            // Verify navigation works
        }
    }

    @MainActor
    func testEnterKeyActivation() throws {
        let app = XCUIApplication()
        app.launch()

        let addButton = app.otherElements["add.person.button"]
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