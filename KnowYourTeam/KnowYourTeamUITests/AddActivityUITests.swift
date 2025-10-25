import XCTest

final class AddActivityUITests: XCTestCase {
    
    private var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITesting"] // Enables a clean state for each test run.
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
    
    func testAddActivityFlow() throws {
        let uniqueName = createUniqueUser()

        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()

        // Enter edit mode
        app.buttons["profile.edit.button"].tap()
        
        // Switch to Activity tab
        app.buttons["profile.tab.activity"].tap()
        
        // Add new activity
        app.buttons["profile.activity.add"].tap()
        
        let notesTextField = app.textFields.matching(NSPredicate(format: "identifier BEGINSWITH 'profile.activity.notes.'")).firstMatch

        guard notesTextField.waitForExistence(timeout: 5) else {
            XCTFail("The new activity's notes text field did not appear.")
            return
        }

        notesTextField.tap()
        notesTextField.typeText("Team building kickoff.")
        XCTAssertEqual(notesTextField.value as? String, "Team building kickoff.")

        
        // Toggle time on
        let timeToggle = app.switches.matching(identifier: "profile.activity.time.toggle.").firstMatch
        if timeToggle.waitForExistence(timeout: 2) {
            timeToggle.tap()
        }
        
        // Save the activity
        app.buttons["profile.edit.save"].tap()
        
        print(app.debugDescription)
        // Verify activity appears
//        XCTAssertTrue(app.staticTexts["Team building kickoff"].waitForExistence(timeout: 5))
    }
    
    func testEditActivityToggleTimeAndSave() throws {

        let uniqueName = createUniqueUser()
        let activityNotes = "Toggle time test"

        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()
        
        // Enter edit mode and go to activity tab
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()
        
        // Add an activity to edit
        app.buttons["profile.activity.add"].tap()

        // --- MODIFICATION START ---

        // Find the notes field using a partial match and type text into it.
        let notesPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.notes.'")
        let notesField = app.textFields.matching(notesPredicate).firstMatch
        XCTAssertTrue(notesField.waitForExistence(timeout: 3), "Notes text field should exist.")
        notesField.tap()
        notesField.typeText(activityNotes)
        
        // Find the time toggle using a partial match. The default state is ON.
        let timeTogglePredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.time.toggle.'")
        let timeToggle = app.switches.matching(timeTogglePredicate).firstMatch
        XCTAssertTrue(timeToggle.waitForExistence(timeout: 2), "Time toggle switch should exist.")
        
        // Tap the toggle to turn it OFF.
        timeToggle.tap()
        
        // Save the new activity
        app.buttons["profile.edit.save"].tap()
        
        // Verify that no validation error appeared
        let validationBanner = app.otherElements["profile.validation.activity"]
        XCTAssertFalse(validationBanner.waitForExistence(timeout: 2), "No activity validation banner should be visible")
        
        // Verify that the saved activity text exists AND does not contain a time.
        // The presence of " at " in the label indicates a time is displayed.
        let displayPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.display.' AND label CONTAINS %@ AND NOT (label CONTAINS ' at ')", activityNotes)
        let activityDisplayRow = app.staticTexts.matching(displayPredicate).firstMatch
        
        XCTAssertTrue(activityDisplayRow.waitForExistence(timeout: 5), "An activity display row with notes '\(activityNotes)' and no time should exist.")

        // --- MODIFICATION END ---
    }
    
    func testDeleteActivityAndSave() throws {
        let noteText = "To be deleted"
        
        let uniqueName = createUniqueUser()

        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()
        
        // Enter edit mode, go to the activity tab, and add a new activity
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()
        app.buttons["profile.activity.add"].tap()
        
        // --- MODIFICATION START ---

        // Find the notes field using a partial match and enter the note text.
        let notesPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.notes.'")
        let notesField = app.textFields.matching(notesPredicate).firstMatch
        XCTAssertTrue(notesField.waitForExistence(timeout: 3), "The notes text field should exist.")
        notesField.tap()
        notesField.typeText(noteText)
        
        // Save the new activity
        app.buttons["profile.edit.save"].tap()
        
        // Verify the activity was saved by finding the display text that contains our note.
        let displayPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.display.' AND label CONTAINS %@", noteText)
        let savedActivityText = app.staticTexts.matching(displayPredicate).firstMatch
        XCTAssertTrue(savedActivityText.waitForExistence(timeout: 5), "Activity with note '\(noteText)' should be visible after saving.")
        
        // Re-enter edit mode to delete the activity
        app.buttons["profile.edit.button"].tap()
        
        // Find the delete button associated with the activity.
        // Since there's only one, a partial match is sufficient and reliable.
        let deleteButtonPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.delete.'")
        let deleteButton = app.buttons.matching(deleteButtonPredicate).firstMatch
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 3), "The delete button for the activity should exist.")
        deleteButton.tap()
        
        // Save the changes (the deletion)
        app.buttons["profile.edit.save"].tap()
        
        // Verify deletion by confirming the specific element we found earlier no longer exists.
        XCTAssertFalse(savedActivityText.exists, "Deleted activity note should not be visible after saving.")
        
        // --- MODIFICATION END ---
    }

    
    func testAddActivityWithoutTime() throws {
        let activityNotes = "All-day conference"

        let uniqueName = createUniqueUser()

        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()

        // Enter edit mode and switch to Activity tab
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()

        // Add new activity
        app.buttons["profile.activity.add"].tap()

        // --- MODIFICATION START ---

        // 1. Find the new activity's time toggle using a partial identifier match and turn it off.
        // The default state for the time toggle is ON.
        let timeTogglePredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.time.toggle.'")
        let timeToggle = app.switches.matching(timeTogglePredicate).firstMatch
        XCTAssertTrue(timeToggle.waitForExistence(timeout: 5), "The new activity's time toggle should exist.")
        timeToggle.tap() // Tap to turn it OFF.

        // 2. Find the notes text field and enter the notes.
        let notesTextFieldPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.notes.'")
        let notesTextField = app.textFields.matching(notesTextFieldPredicate).firstMatch
        XCTAssertTrue(notesTextField.exists, "The new activity's notes text field should exist.")
        notesTextField.tap()
        notesTextField.typeText(activityNotes)

        // Save the activity
        app.buttons["profile.edit.save"].tap()

        // 3. Verify the saved activity appears correctly in read mode.
        // We will look for a static text that contains our notes but does NOT contain a time.
        let verificationPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.display.' AND label CONTAINS %@ AND NOT (label CONTAINS 'at')", activityNotes)
        let savedActivityText = app.staticTexts.matching(verificationPredicate).firstMatch

        XCTAssertTrue(savedActivityText.waitForExistence(timeout: 5), "Saved activity with notes '\(activityNotes)' and no time should be visible.")
        
        // --- MODIFICATION END ---
    }

    
    func testAddActivityWithEndDateOnly() throws {
        let uniqueName = createUniqueUser()

        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()

        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()
        app.buttons["profile.activity.add"].tap()

        // --- In Edit Mode ---

        // Find and tap the "Set End" button using a partial identifier match
        let setEndButtonPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.end.set.'")
        let setEndButton = app.buttons.matching(setEndButtonPredicate).firstMatch
        XCTAssertTrue(setEndButton.waitForExistence(timeout: 5), "Set end button should exist")
        setEndButton.tap()

        // Verify a button with a date label appears (this confirms the UI updated in edit mode)
        let dateRegex = "^[a-zA-Z]{3} \\d{1,2}, \\d{4}$" // Matches "MMM D, YYYY"
        let datePredicate = NSPredicate(format: "label MATCHES %@", dateRegex)
        let endDateButton = app.buttons.matching(datePredicate).firstMatch
        XCTAssertTrue(endDateButton.waitForExistence(timeout: 5), "An end date button should be visible in edit mode.")

        // Save the activity
        app.buttons["profile.edit.save"].tap()

        // --- MODIFICATION START: In Read-Only Mode ---

        // After saving, the activity is displayed as StaticText, not a Button.
        // We verify its existence by looking for a StaticText element whose identifier
        // starts with 'profile.activity.display.'.
        let savedActivityPredicate = NSPredicate(format: "identifier BEGINSWITH 'profile.activity.display.'")
        let savedActivityText = app.staticTexts.matching(savedActivityPredicate).firstMatch
        
        XCTAssertTrue(savedActivityText.waitForExistence(timeout: 5), "Saved activity should be displayed as static text.")
    }
    
    func testAddActivityValidation() throws {
        let uniqueName = createUniqueUser()
        // Open the person's profile
        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()

        // Enter edit mode and switch to Activity tab
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()

        // Add new activity
        app.buttons["profile.activity.add"].tap()

        // Try to save without notes (should be allowed as notes are optional)
        app.buttons["profile.edit.save"].tap()

        // Verify no validation errors for empty notes
        let validationBanner = app.otherElements["profile.validation.activity"]
        XCTAssertFalse(validationBanner.waitForExistence(timeout: 2), "No activity validation banner should be visible for empty notes")

        // Verify activity appears in read mode (even with empty notes)
        let anyDisplayRow = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.display.")).firstMatch
        XCTAssertTrue(anyDisplayRow.waitForExistence(timeout: 5), "At least one activity display row should exist")
    }
    
    func testAddActivity() throws {
        
        let uniqueName = createUniqueUser()
        
        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()
        
        let element = app/*@START_MENU_TOKEN@*/.buttons["profile.tab.activity"]/*[[".segmentedControls",".buttons[\"Activity\"]",".buttons[\"profile.tab.activity\"]"],[[[-1,2],[-1,1],[-1,0,1]],[[-1,2],[-1,1]]],[0]]@END_MENU_TOKEN@*/.firstMatch
        element.tap()
    
        let element1 = app.buttons["profile.edit.button"]
        element1.tap()
        
        app/*@START_MENU_TOKEN@*/.staticTexts["Add Activity"]/*[[".buttons",".staticTexts",".staticTexts[\"Add Activity\"]"],[[[-1,2],[-1,0,1]],[[-1,2],[-1,1]]],[0]]@END_MENU_TOKEN@*/.firstMatch.tap()
        
        // Query for a TextField with the correct prefix
        let notesTextField = app.textFields.matching(
            NSPredicate(format: "identifier BEGINSWITH 'profile.activity.notes.'")
        ).firstMatch

        // Wait for it to exist
        guard notesTextField.waitForExistence(timeout: 5) else {
            print(app.debugDescription)
            XCTFail("The new activity's notes text field did not appear.")
            return
        }

        notesTextField.tap()
        notesTextField.typeText("This will now succeed.")
        
        XCTAssertEqual(notesTextField.value as? String, "This will now succeed.")
    }
}
