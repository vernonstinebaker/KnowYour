import XCTest

final class AddPersonFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAddPersonFlow() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Prefer explicit accessibility identifier for stability.
        let explicitAddButton = app.buttons["add.person.button"].firstMatch
        if explicitAddButton.waitForExistence(timeout: 5) {
            explicitAddButton.tap()
        } else {
            // Fallback selectors (legacy)
            let addButton = app.buttons["plus"].firstMatch
            if addButton.waitForExistence(timeout: 5) {
                addButton.tap()
            } else if app.buttons["Add"].firstMatch.exists {
                app.buttons["Add"].firstMatch.tap()
            } else if app.buttons.matching(identifier: "add_person").firstMatch.exists {
                app.buttons.matching(identifier: "add_person").firstMatch.tap()
            } else {
                XCTFail("Could not locate an Add Person trigger button")
            }
        }
        
        // Fill fields
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field missing")
        firstNameField.tap()
        firstNameField.typeText("TestFirst")
        
        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.exists, "Last Name field missing")
        lastNameField.tap()
        lastNameField.typeText("TestLast")
        
        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.exists, "Job Title field missing")
        titleField.tap()
        titleField.typeText("QA Engineer")
        
        // Save
        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled after valid input")
        saveButton.tap()
        
        // Verify new person appears in list / grid. Try by first name.
        // Use a generic staticText lookup.
        let newPersonLabel = app.staticTexts["TestFirst"]
        XCTAssertTrue(newPersonLabel.waitForExistence(timeout: 5), "Newly added person name not found in UI")
    }
}
