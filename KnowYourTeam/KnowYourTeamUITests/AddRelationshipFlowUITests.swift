import XCTest

final class AddRelationshipFlowUITests: XCTestCase {
    
    private var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITesting"]
        app.launch()
    }
    
    private func createUniqueUser() -> String {
        let floatingAddButton = app.buttons["add.person.button"]

        if floatingAddButton.waitForExistence(timeout: 5) {
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist when data is present")
            floatingAddButton.tap()
            
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
            addPersonMenuItem.tap()
        } else {
            let emptyStateAddButton = app.buttons["empty.state.add.member.button"]
            emptyStateAddButton.tap()
        }
        
        let uniqueName = "TestUser\(Int(Date().timeIntervalSince1970))"

        let firstNameField = app.textFields["First Name"]
        firstNameField.tap()
        firstNameField.typeText(uniqueName)
        
        let lastNameField = app.textFields["Last Name"]
        lastNameField.tap()
        lastNameField.typeText("TestLast")
        
        let jobTitleTextField = app.textFields["Job Title"]
        XCTAssertTrue(jobTitleTextField.waitForExistence(timeout: 3))
        jobTitleTextField.tap()
        jobTitleTextField.typeText("TestTitle")
        
        app.buttons["Save"].tap()
        
        return uniqueName
    }
    
    func testAddRelationshipFlow() throws {
        let uniqueName = createUniqueUser()

        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()

        // Enter edit mode
        app.buttons["profile.edit.button"].tap()
        
        // Switch to Relationships tab
        app.buttons["profile.tab.relationships"].tap()
        
        // Add new relationship
        app.buttons["profile.section.relationships"].tap()
        
        let relationshipNameField = app.textFields.matching(NSPredicate(format: "placeholderValue == 'Name'")).firstMatch
        guard relationshipNameField.waitForExistence(timeout: 5) else {
            XCTFail("The new relationship's name text field did not appear.")
            return
        }

        relationshipNameField.tap()
        relationshipNameField.clearAndEnterText(text: "Spouse")
        XCTAssertEqual(relationshipNameField.value as? String, "Spouse")
        
        // Save the relationship
        app.buttons["profile.edit.save"].tap()
        
        // Verify relationship appears
        XCTAssertTrue(app.staticTexts["Spouse"].waitForExistence(timeout: 5))
    }
    
    func testAddRelationshipValidation() throws {
        let uniqueName = createUniqueUser()

        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()

        // Enter edit mode
        app.buttons["profile.edit.button"].tap()
        
        // Switch to Relationships tab
        app.buttons["profile.tab.relationships"].tap()
        
        // Add new relationship
        app.buttons["profile.section.relationships"].tap()
        
        // Try to save without a name (should show validation error after save attempt)
        app.buttons["profile.edit.save"].tap()
        
        // Verify validation errors appear for empty name
        let validationBanner = app.otherElements["profile.validation.relationships"]
        XCTAssertTrue(validationBanner.waitForExistence(timeout: 5), "Relationship validation banner should be visible for empty name after save attempt")
        
        // Fill in the name
        let nameField = app.textFields.element(boundBy: 0) // First text field should be name
        XCTAssertTrue(nameField.waitForExistence(timeout: 5), "Name text field should exist")
        nameField.tap()
        nameField.typeText("Jane Doe")
        
        // Save again - should succeed now
        app.buttons["profile.edit.save"].tap()
        
        // Verify banner disappears and relationship appears in read mode
        XCTAssertFalse(validationBanner.exists, "Validation banner should disappear after successful save")
        let anyDisplayRow = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH %@", "profile.relationship.display.")).firstMatch
        XCTAssertTrue(anyDisplayRow.waitForExistence(timeout: 5), "At least one relationship display row should exist")
    }
    
    func testEditRelationshipAndSave() throws {
        let uniqueName = createUniqueUser()
        let initialRelationshipName = "Partner"
        let updatedRelationshipName = "Spouse"

        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()
        
        // Enter edit mode and go to relationships tab
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.relationships"].tap()
        
        // Add a relationship to edit
        app.buttons["profile.section.relationships"].tap()

        let nameField = app.textFields.matching(NSPredicate(format: "placeholderValue == 'Name'")).firstMatch
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "Name text field should exist.")
        nameField.tap()
        nameField.typeText(initialRelationshipName)
        
        // Save the new relationship
        app.buttons["profile.edit.save"].tap()
        
        // Verify that the saved relationship text exists
        let relationshipDisplay = app.staticTexts[initialRelationshipName]
        XCTAssertTrue(relationshipDisplay.waitForExistence(timeout: 5), "A relationship display with name '\(initialRelationshipName)' should exist.")

        // Re-enter edit mode to edit the relationship
        app.buttons["profile.edit.button"].tap()
        
        // Switch back to Relationships tab
        app.buttons["profile.tab.relationships"].tap()
        
        let nameFieldToEdit = app.textFields.matching(NSPredicate(format: "placeholderValue == 'Name'")).firstMatch
        XCTAssertTrue(nameFieldToEdit.waitForExistence(timeout: 3), "Name text field should exist.")
        nameFieldToEdit.tap()
        nameFieldToEdit.clearAndEnterText(text: updatedRelationshipName)
        
        // Save the changes
        app.buttons["profile.edit.save"].tap()
        
        // Verify the relationship name was updated
        XCTAssertTrue(app.staticTexts[updatedRelationshipName].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts[initialRelationshipName].exists)
    }
    
    func testDeleteRelationshipAndSave() throws {
        let relationshipName = "To be deleted"
        
        let uniqueName = createUniqueUser()

        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()
        
        // Enter edit mode, go to the relationships tab, and add a new relationship
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.relationships"].tap()
        app.buttons["profile.section.relationships"].tap()
        
        let nameField = app.textFields.matching(NSPredicate(format: "placeholderValue == 'Name'")).firstMatch
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "The name text field should exist.")
        nameField.tap()
        nameField.typeText(relationshipName)
        
        // Save the new relationship
        app.buttons["profile.edit.save"].tap()
        
        // Verify the relationship was saved
        let savedRelationshipText = app.staticTexts[relationshipName]
        XCTAssertTrue(savedRelationshipText.waitForExistence(timeout: 5), "Relationship with name '\(relationshipName)' should be visible after saving.")
        
        // Re-enter edit mode to delete the relationship
        app.buttons["profile.edit.button"].tap()
        
        // Switch back to Relationships tab
        app.buttons["profile.tab.relationships"].tap()
        
        let deleteButton = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'profile.relationship.delete.'")).firstMatch
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 3), "The delete button for the relationship should exist.")
        deleteButton.tap()
        
        // Save the changes (the deletion)
        app.buttons["profile.edit.save"].tap()
        
        // Verify deletion
        XCTAssertFalse(savedRelationshipText.exists, "Deleted relationship should not be visible after saving.")
    }
}

extension XCUIElement {
    func clearAndEnterText(text: String) {
        guard let stringValue = self.value as? String else {
            XCTFail("Tried to clear and enter text into a non-string value")
            return
        }

        self.tap()
        
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
        
        for char in text {
            self.typeText(String(char))
            Thread.sleep(forTimeInterval: 0.1) // Add a small delay
        }
    }
}
