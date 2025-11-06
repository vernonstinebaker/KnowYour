import XCTest

final class AddPersonFlowUITests: KnowYourTeamUITestBase {

    func testAddPersonFlow() throws {
                
        // Handle navigation to Add Person form
        let floatingAddButton = app.buttons["plus.menu.button"]

        if floatingAddButton.waitForExistence(timeout: 5) {
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist when data is present")
            floatingAddButton.tap()
            
            Thread.sleep(forTimeInterval: 1) // Allow time for menu to appear
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
            addPersonMenuItem.tap()
        } else {
            let emptyStateAddButton = app.buttons["empty.state.add.member.button"]
            emptyStateAddButton.tap()
        }
                
        // Verify the Add Person form appears by checking for the first form field
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should appear when Add Person form opens")
        
        let firstName = "TestFirst\(Int(Date().timeIntervalSince1970))"
        let lastName = "TestLast"
        personNameToDelete = "\(firstName) \(lastName)"
        
        firstNameField.tap()
        firstNameField.typeText(firstName)
        
        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Last Name field should be available in the form")
        lastNameField.tap()
        lastNameField.typeText(lastName)

        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3), "Job Title field should be available in the form")
        titleField.tap()
        titleField.typeText("TestTitle")
        
        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should be present in the form")
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled when all required fields are filled")
        saveButton.tap()
        
        let firstNameFieldDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: firstNameField)
        self.wait(for: [firstNameFieldDisappeared], timeout: 5, enforceOrder: true)
    }
    
    func testAddPersonFormValidation() throws {
        // Handle navigation to Add Person form
        let floatingAddButton = app.buttons["plus.menu.button"]

        if floatingAddButton.waitForExistence(timeout: 5) {
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist when data is present")
            floatingAddButton.tap()
            
            Thread.sleep(forTimeInterval: 1) // Allow time for menu to appear
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
            addPersonMenuItem.tap()
        } else {
            let emptyStateAddButton = app.buttons["empty.state.add.member.button"]
            emptyStateAddButton.tap()
        }

        // Verify the Add Person form appears by checking for the first form field
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should appear when Add Person form opens")
        
        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should be present in the form")
        
        // Initially save button should be disabled
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled when no fields are filled")
        
        // Fill only first name - save button should still be disabled
        firstNameField.tap()
        firstNameField.typeText("TestFirst")
        
        XCTAssertFalse(saveButton.isEnabled, "Save button should remain disabled when only first name is filled")
        
        // Fill last name - save button should still be disabled
        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Last Name field should be available in the form")
        lastNameField.tap()
        lastNameField.typeText("TestLast")
        
        XCTAssertFalse(saveButton.isEnabled, "Save button should remain disabled when job title is empty")
        
        // Fill job title - save button should now be enabled
        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3), "Job Title field should be available in the form")
        titleField.tap()
        titleField.typeText("QA Engineer")
        
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled when all required fields are filled")
        
        // Test cancel button functionality
        let cancelButton = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 3), "Cancel button should be present in the form")
        XCTAssertTrue(cancelButton.isEnabled, "Cancel button should always be enabled")
        cancelButton.tap()
        
        // Verify sheet dismissed
        let firstNameFieldDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: firstNameField)
        self.wait(for: [firstNameFieldDisappeared], timeout: 5, enforceOrder: true)
    }
}
