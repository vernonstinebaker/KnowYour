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
        // Ensure there is at least one team (exactly like AddPersonFlowUITests)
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

        // Navigate to add person form - EXACTLY like AddPersonFlowUITests
        floatingAddButton.tap()
        
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()
        
        let addPersonNavigationBar = app.navigationBars["Add Team Member"]
        XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3), "Add Person sheet should appear")
        
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should exist")
        firstNameField.tap()
        firstNameField.typeText("RelTest")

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
        // Wait a moment for UI to update
        Thread.sleep(forTimeInterval: 2.0)
        
        // Look for person cards using the correct accessibility identifier pattern
        let personCards = app.buttons.matching(identifier: "person.card.")
        
        // Debug: Print person card info
        print("=== Person Cards Found: \(personCards.count) ===")
        for i in 0..<min(personCards.count, 5) {
            let card = personCards.element(boundBy: i)
            print("Person Card [\(i)]: label='\(card.label)' identifier='\(card.identifier)'")
        }
        
        if personCards.count > 0 {
            // Tap the first person card (should be our newly created person)
            let firstPersonCard = personCards.element(boundBy: 0)
            firstPersonCard.tap()
            return
        }
        
        // Fallback: Look for the person by first name in static texts
        if app.staticTexts["RelTest"].exists {
            app.staticTexts["RelTest"].firstMatch.tap()
            return
        }
        
        // Try full name
        if app.staticTexts["RelTest User"].exists {
            app.staticTexts["RelTest User"].firstMatch.tap()
            return
        }
        
        // Last resort - tap first cell we see
        if app.cells.count > 0 {
            app.cells.element(boundBy: 0).tap()
            return
        }
        
        XCTFail("Could not find any person to tap on")
    }
}