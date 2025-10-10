import XCTest

final class AddPersonFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAddPersonFlow() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Find and tap the add button using the pattern from KeyboardNavigationTests
        let addButton = app.otherElements["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should exist")
        addButton.tap()
        
        // After tapping the menu, tap the "Add Person" menu item
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()
        
        // Wait for the Add Person sheet to appear
        let addPersonNavigationBar = app.navigationBars["Add Team Member"]
        XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3), "Add Person sheet should appear")
        
        // Fill form fields using the same pattern as RelationshipsInteractionUITests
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
        titleField.typeText("QA Engineer")
        
        // Save the person
        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled after valid input")
        saveButton.tap()
        
        // Wait for the sheet to dismiss
        XCTAssertFalse(addPersonNavigationBar.exists, "Add Person sheet should dismiss")
        
        // Verify the person was added - try to find their name
        let newPersonLabel = app.staticTexts["TestFirst"]
        XCTAssertTrue(newPersonLabel.waitForExistence(timeout: 10), "Newly added person name should appear in UI")
    }
    
    // MARK: - Helper Methods
    
    @MainActor 
    private func createPersonAndVerify(app: XCUIApplication, firstName: String, lastName: String, title: String) throws {
        // Follow the same pattern as the main test but accept parameters
        let addButton = app.otherElements["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should exist")
        addButton.tap()
        
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()
        
        let addPersonNavigationBar = app.navigationBars["Add Team Member"]
        XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3), "Add Person sheet should appear")
        
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should exist")
        firstNameField.tap()
        firstNameField.typeText(firstName)
        
        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Last Name field should exist")
        lastNameField.tap()
        lastNameField.typeText(lastName)
        
        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3), "Job Title field should exist")
        titleField.tap()
        titleField.typeText(title)
        
        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled after valid input")
        saveButton.tap()
        
        XCTAssertFalse(addPersonNavigationBar.exists, "Add Person sheet should dismiss")
    }
    
    @MainActor
    func testAddPersonFormValidation() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Navigate to add person form
        let addButton = app.otherElements["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should exist")
        addButton.tap()
        
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()
        
        let addPersonNavigationBar = app.navigationBars["Add Team Member"]
        XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3), "Add Person sheet should appear")
        
        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")
        
        // Initially save button should be disabled
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled when form is empty")
        
        // Fill only first name - save button should still be disabled
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should exist")
        firstNameField.tap()
        firstNameField.typeText("TestFirst")
        
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled when only first name is filled")
        
        // Fill last name - save button should still be disabled
        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Last Name field should exist")
        lastNameField.tap()
        lastNameField.typeText("TestLast")
        
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled when job title is empty")
        
        // Fill job title - save button should now be enabled
        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3), "Job Title field should exist")
        titleField.tap()
        titleField.typeText("QA Engineer")
        
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled when all required fields are filled")
        
        // Test cancel button functionality
        let cancelButton = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 3), "Cancel button should exist")
        XCTAssertTrue(cancelButton.isEnabled, "Cancel button should always be enabled")
        cancelButton.tap()
        
        // Verify sheet dismissed
        XCTAssertFalse(addPersonNavigationBar.exists, "Add Person sheet should dismiss after cancel")
    }
}
