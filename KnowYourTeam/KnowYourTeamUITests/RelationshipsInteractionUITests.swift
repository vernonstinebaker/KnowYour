import XCTest

final class RelationshipsInteractionUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAddRelationshipFlow() throws {
        let app = XCUIApplication()
        app.launch()

        // Step 1: Create a person using the EXACT same pattern as AddPersonFlowUITests
        createTestPerson(app: app)

        // Step 2: Find the person we just created and open their profile
        findAndTapCreatedPerson(app: app)

        // Step 3: Enter edit mode
        let editButton = app.buttons.containing(NSPredicate(format: "label == 'Edit' OR accessibilityLabel == 'Edit'")).firstMatch
        XCTAssertTrue(editButton.waitForExistence(timeout: 3), "Edit button not found")
        editButton.tap()

        // Step 4: Navigate to Relationships tab
        let relationshipsLabel = app.staticTexts["Relationships"]
        XCTAssertTrue(relationshipsLabel.waitForExistence(timeout: 3), "Relationships label not found")
        relationshipsLabel.tap()

        // Step 5: Add relationship using button label
        let addRelationshipButton = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Add Relationship'")).firstMatch
        XCTAssertTrue(addRelationshipButton.waitForExistence(timeout: 3), "Add Relationship button not found")
        addRelationshipButton.tap()

        // Step 6: Find the name text field that appears
        let nameField = app.textFields.firstMatch
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "No text field found after adding relationship")

        // Step 7: Test save button states
        let saveRelationshipButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveRelationshipButton.waitForExistence(timeout: 2), "Save button missing")
        XCTAssertFalse(saveRelationshipButton.isEnabled, "Save should be disabled with empty relationship name")

        // Step 8: Type relationship name and save
        nameField.tap()
        nameField.typeText("SpouseName")
        XCTAssertTrue(saveRelationshipButton.isEnabled, "Save should be enabled after entering relationship name")
        saveRelationshipButton.tap()

        // Step 9: Verify we're back in read mode
        XCTAssertTrue(editButton.waitForExistence(timeout: 3), "Edit button did not reappear after save")
    }
    
    // EXACT copy of person creation from AddPersonFlowUITests - line by line
    private func createTestPerson(app: XCUIApplication) {
        // Check for empty state "Add Team Member" button first
        if app.buttons["Add Team Member"].waitForExistence(timeout: 5) {
            app.buttons["Add Team Member"].tap()
        } else {
            // Use floating add button
            let floatingAddButton = app.buttons["add.person.button"]
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button must exist")
            floatingAddButton.tap()
            
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
            addPersonMenuItem.tap()
        }
        
        let addPersonNavigationBar = app.navigationBars["Add Team Member"]
        XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3), "Add Person sheet should appear")
        
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should exist")
        firstNameField.tap()
        let uniqueId = Int(Date().timeIntervalSince1970 * 1000) % 100000
        firstNameField.typeText("RelTest\(uniqueId)")

        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Last Name field should exist")
        lastNameField.tap()
        lastNameField.typeText("User")

        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3), "Job Title field should exist")
        titleField.tap()
        titleField.typeText("TestTitle")
        
        
        let savePersonButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(savePersonButton.waitForExistence(timeout: 3), "Save button should exist")
        XCTAssertTrue(savePersonButton.isEnabled, "Save button should be enabled after valid input")
        savePersonButton.tap()
        
        XCTAssertFalse(addPersonNavigationBar.exists, "Add Person sheet should dismiss")
    }
    
    // Helper to find and tap on the person we created
    private func findAndTapCreatedPerson(app: XCUIApplication) {
        // Find person card using card identifier on descendants
        let personCard = app.descendants(matching: .any).matching(identifier: "person.card").firstMatch
        
        // Wait for the person card to appear (up to 10 seconds for UI update)
        XCTAssertTrue(personCard.waitForExistence(timeout: 10), "Person card should exist after creating person")
        
        // Ensure it's hittable
        XCTAssertTrue(personCard.isHittable, "Person card should be hittable")
        
        personCard.tap()
    }
}
