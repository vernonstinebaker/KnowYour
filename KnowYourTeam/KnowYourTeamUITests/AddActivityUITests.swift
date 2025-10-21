import XCTest

final class AddActivityUITests: XCTestCase {
    
    private var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITesting"] // Enables a clean state for each test run.
        app.launch()
    }
    
    func testAddActivityToPerson() throws {
        let fullName = "TestFirst TestLast"
        
        ensureTeamExists()
        createPerson(fullName: fullName, title: "TestTitle")
        
        // Open the person's profile
        app.staticTexts[fullName].tap()
        
        // Enter edit mode then switch to Activity tab
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()
        
        // Add new activity
        app.buttons["profile.activity.add"].tap()
        
        // Enter notes for the new activity
        let noteText = "Team building kickoff"
        let notesField = app.textViews.matching(identifier: "profile.activity.notes.0").firstMatch
        XCTAssertTrue(notesField.waitForExistence(timeout: 3), "Activity notes field should exist")
        notesField.tap()
        notesField.typeText(noteText)
        
        // Toggle time on the activity
        let timeToggle = app.switches.matching(identifier: "profile.activity.time.toggle.0").firstMatch
        if timeToggle.waitForExistence(timeout: 2) {
            timeToggle.tap()
        }
        
        // Save edits
        app.buttons["profile.edit.save"].tap()
        
        // Verify the activity appears in read mode
        XCTAssertTrue(app.staticTexts[noteText].waitForExistence(timeout: 5), "Saved activity notes should be visible")
    }
    
    func testEditActivityToggleTimeAndSave() throws {
        let fullName = "Edit TestPerson"
        
        ensureTeamExists()
        createPerson(fullName: fullName, title: "TestTitle")
        
        app.staticTexts[fullName].tap()
        
        // Enter edit mode and go to activity tab
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()
        
        // Add an activity to edit
        app.buttons["profile.activity.add"].tap()
        let notesField = app.textViews.matching(identifier: "profile.activity.notes.0").firstMatch
        XCTAssertTrue(notesField.waitForExistence(timeout: 3))
        notesField.tap()
        notesField.typeText("Toggle time test")
        
        // Toggle time on
        let timeToggle = app.switches.matching(identifier: "profile.activity.time.toggle.0").firstMatch
        XCTAssertTrue(timeToggle.waitForExistence(timeout: 2))
        timeToggle.tap()
        
        // Save and verify
        app.buttons["profile.edit.save"].tap()
        let validationBanner = app.otherElements["profile.validation.activity"]
        XCTAssertFalse(validationBanner.waitForExistence(timeout: 2), "No activity validation banner should be visible")
        
        let anyDisplayRow = app.otherElements.matching(NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.display.")).firstMatch
        XCTAssertTrue(anyDisplayRow.waitForExistence(timeout: 5), "At least one activity display row should exist")
    }
    
    func testDeleteActivityAndSave() throws {
        let fullName = "Delete TestPerson"
        let noteText = "To be deleted"
        
        ensureTeamExists()
        createPerson(fullName: fullName, title: "TestTitle")
        
        app.staticTexts[fullName].tap()
        
        // Add an activity
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()
        app.buttons["profile.activity.add"].tap()
        
        let notesField = app.textViews.matching(identifier: "profile.activity.notes.0").firstMatch
        XCTAssertTrue(notesField.waitForExistence(timeout: 3))
        notesField.tap()
        notesField.typeText(noteText)
        
        // Save the activity
        app.buttons["profile.edit.save"].tap()
        XCTAssertTrue(app.staticTexts[noteText].waitForExistence(timeout: 5), "Activity should be visible after saving")
        
        // Re-enter edit mode to delete
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()
        
        // Delete the activity
        let deleteButton = app.buttons.matching(identifier: "profile.activity.delete.0").firstMatch
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 3))
        deleteButton.tap()
        
        // Save and verify deletion
        app.buttons["profile.edit.save"].tap()
        XCTAssertFalse(app.staticTexts[noteText].waitForExistence(timeout: 3), "Deleted activity note should not be visible")
    }
    
    // MARK: - Helpers
    
    private func ensureTeamExists() {
        let floatingAddButton = app.buttons["add.person.button"]
        if floatingAddButton.waitForExistence(timeout: 5) {
            return // Team exists
        }
        
        let addTeamButton = app.buttons["empty.state.add.team.button"]
        if addTeamButton.waitForExistence(timeout: 5) {
            addTeamButton.tap()
            
            let teamNameField = app.textFields["Team Name"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3))
            teamNameField.tap()
            teamNameField.typeText("Test Team")
            
            app.buttons["Save"].firstMatch.tap()
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5))
        }
    }
    
    private func createPerson(fullName: String, title: String) {
        let names = fullName.split(separator: " ").map(String.init)
        let firstName = names.first ?? ""
        let lastName = names.last ?? ""
        
        app.buttons["add.person.button"].tap()
        app.buttons["Add Person"].firstMatch.tap()
        
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3))
        firstNameField.tap()
        firstNameField.typeText(firstName)
        
        let lastNameField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameField.waitForExistence(timeout: 3))
        lastNameField.tap()
        lastNameField.typeText(lastName)
        
        let titleField = app.textFields["Job Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 3))
        titleField.tap()
        titleField.typeText(title)
        
        let saveButton = app.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3))
        XCTAssertTrue(saveButton.isEnabled)
        saveButton.tap()
        
        XCTAssertTrue(app.staticTexts[fullName].waitForExistence(timeout: 5), "Newly added person should appear on grid")
    }
}