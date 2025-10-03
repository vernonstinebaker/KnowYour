import XCTest

final class RelationshipsInteractionUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAddRelationshipFlow() throws {
        let app = XCUIApplication()
        app.launch()

        // Attempt to open first person profile. Strategy: tap first cell or fallback to create a person.
        // Try locating an existing person name static text via a generic predicate (any staticText inside scroll views)
        if app.staticTexts.count == 0 || !openFirstPersonIfPossible(app: app) {
            createPerson(app: app, first: "RelTest", last: "User")
            XCTAssertTrue(app.staticTexts["RelTest"].waitForExistence(timeout: 5), "Newly created person not found")
            app.staticTexts["RelTest"].firstMatch.tap()
        }

        // Enter edit mode
        let editButton = app.buttons.matching(identifier: "profile.edit.button").firstMatch
        XCTAssertTrue(editButton.waitForExistence(timeout: 5), "Edit button not found")
        editButton.tap()

        // Navigate to Relationships tab
        let relationshipsTab = app.buttons.matching(identifier: "profile.tab.relationships").firstMatch
        XCTAssertTrue(relationshipsTab.waitForExistence(timeout: 3), "Relationships tab button missing")
        relationshipsTab.tap()

        // Add relationship
        let addRelationshipButton = app.buttons.matching(identifier: "profile.relationships.add").firstMatch
        XCTAssertTrue(addRelationshipButton.waitForExistence(timeout: 3), "Add Relationship button missing")
        addRelationshipButton.tap()

        // Locate the new relationship name text field by prefix (dynamic UUID). Use predicate.
        let nameFieldPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.relationship.name.'")
        let nameField = app.textFields.containing(nameFieldPredicate).firstMatch
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "Relationship name text field not found")

        // Save should be disabled while name empty
        let saveButton = app.buttons.matching(identifier: "profile.edit.save").firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2), "Save button missing")
        XCTAssertFalse(saveButton.isEnabled, "Save should be disabled with empty relationship name")

        // Type relationship name
        nameField.tap()
        nameField.typeText("SpouseName")

        // After entering text, save should become enabled (assuming last name is valid and other validation passes)
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2), "Save button disappeared")
        XCTAssertTrue(saveButton.isEnabled, "Save should be enabled after entering relationship name")

        saveButton.tap()

        // Verify read mode shows relationship pill/row
        // Wait for edit button to reappear (indicates exit edit mode)
        XCTAssertTrue(editButton.waitForExistence(timeout: 5), "Edit button did not reappear after save")

        // Check for relationship display row (dynamic id). Use prefix search.
        let displayPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.relationship.display.'")
        let displayElement = app.staticTexts.matching(displayPredicate).firstMatch
        XCTAssertTrue(displayElement.waitForExistence(timeout: 5), "Relationship display row not found after save")
    }

    // MARK: - Helpers
    private func openFirstPersonIfPossible(app: XCUIApplication) -> Bool {
        // Try tapping the first static text that is not a button label or generic header
        let allLabels = app.staticTexts
        for i in 0..<min(allLabels.count, 10) { // only inspect first 10 for speed
            let label = allLabels.element(boundBy: i)
            let text = label.label
            if text.count > 0, !text.contains("Add"), !text.contains("Team"), !text.contains("No ") {
                label.tap()
                return true
            }
        }
        return false
    }

    private func createPerson(app: XCUIApplication, first: String, last: String) {
        let addButton = app.buttons["plus"].firstMatch
        if addButton.waitForExistence(timeout: 3) {
            addButton.tap()
        } else if app.buttons["Add"].firstMatch.exists {
            app.buttons["Add"].firstMatch.tap()
        }
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field missing for creation")
        firstNameField.tap()
        firstNameField.typeText(first)

        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.exists, "Last Name field missing for creation")
        lastNameField.tap()
        lastNameField.typeText(last)

        let titleField = app.textFields["Job Title"]
        if titleField.exists { titleField.tap(); titleField.typeText("Temp Title") }

        let saveButton = app.buttons["Save"].firstMatch
        if saveButton.waitForExistence(timeout: 2) && saveButton.isEnabled { saveButton.tap() }
    }
}
