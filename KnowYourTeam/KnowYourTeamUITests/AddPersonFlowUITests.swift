import XCTest

final class AddPersonFlowUITests: KnowYourTeamUITestBase {

    func testAddPersonFlow() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Handle both possible app states: empty state or with existing data
        let emptyStateAddButton = app.buttons["empty.state.add.member.button"]
        if emptyStateAddButton.waitForExistence(timeout: 5) {
            // App is in empty state - use the splash screen button
            emptyStateAddButton.tap()
        } else {
            // App has data - use the floating add menu
            let floatingAddButton = app.buttons["add.person.button"]
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist when data is present")
            floatingAddButton.tap()
            
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
            addPersonMenuItem.tap()
        }
        
        // Verify the Add Person form appears by checking for the first form field
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "Add Person form should appear with First Name field")
        
        let firstName = "TestFirst\(Int(Date().timeIntervalSince1970))"
        let lastName = "TestLast"
        personsToDelete.append("\(firstName) \(lastName)")
        
        firstNameField.tap()
        firstNameField.typeText(firstName)
        
        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Last Name field should exist")
        lastNameField.tap()
        lastNameField.typeText(lastName)

        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3), "Job Title field should exist")
        titleField.tap()
        titleField.typeText("TestTitle")
        
        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled after valid input")
        saveButton.tap()
        
        XCTAssertFalse(firstNameField.exists, "Add Person form should dismiss")
    }
    
    func testAddPersonFormValidation() throws {
        let app = XCUIApplication()
        app.launch()

        // Handle both possible app states: empty state or with existing data
        let emptyStateAddButton = app.buttons["empty.state.add.member.button"]
        if emptyStateAddButton.waitForExistence(timeout: 5) {
            // App is in empty state - use the splash screen button
            emptyStateAddButton.tap()
        } else {
            // App has data - use the floating add menu
            let floatingAddButton = app.buttons["add.person.button"]
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist when data is present")
            floatingAddButton.tap()
            
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
            addPersonMenuItem.tap()
        }
        
        // Verify the Add Person form appears by checking for the first form field
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "Add Person form should appear with First Name field")
        
        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")
        
        // Initially save button should be disabled
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled when form is empty")
        
        // Fill only first name - save button should still be disabled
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
        XCTAssertFalse(firstNameField.exists, "Add Person sheet should dismiss after cancel")
    }
}