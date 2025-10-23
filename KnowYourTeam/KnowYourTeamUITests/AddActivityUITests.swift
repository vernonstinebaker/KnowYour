import XCTest

final class AddActivityUITests: XCTestCase {
    
    private var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITesting"] // Enables a clean state for each test run.
        app.launch()
    }
    
    func testAddActivityFlow() throws {
        // This is the restored original auto-generated test from Xcode UI recording
        // It manually performs the steps without using the createPerson helper
        
        // Tap the add person button
        let addPersonButton = app.buttons["add.person.button"]
        XCTAssertTrue(addPersonButton.waitForExistence(timeout: 5))
        addPersonButton.tap()
        
        // Tap Add Person
        app.buttons["Add Person"].tap()
        
        // Fill in first name
        let firstNameTextField = app.textFields["First Name"]
        XCTAssertTrue(firstNameTextField.waitForExistence(timeout: 3))
        firstNameTextField.tap()
        firstNameTextField.typeText("TestFirst")
        
        // Fill in last name
        let lastNameTextField = app.textFields["Last Name"]
        XCTAssertTrue(lastNameTextField.waitForExistence(timeout: 3))
        lastNameTextField.tap()
        lastNameTextField.typeText("TestLast")
        
        // Fill in job title
        let jobTitleTextField = app.textFields["Job Title"]
        XCTAssertTrue(jobTitleTextField.waitForExistence(timeout: 3))
        jobTitleTextField.tap()
        jobTitleTextField.typeText("TestTitle")
        
        // Tap Save
        app.buttons["Save"].tap()
        
        // Verify person appears on grid
        let personCard = app.buttons["person.TestFirst.TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for TestFirst TestLast should exist")
        
        // Tap the person to open profile
        XCTAssertTrue(personCard.isHittable, "Person card for TestFirst TestLast should be hittable")
        personCard.tap()
        
        // Enter edit mode
        app.buttons["profile.edit.button"].tap()
        
        // Switch to Activity tab
        app.buttons["profile.tab.activity"].tap()
        
        // Add new activity
        app.buttons["profile.activity.add"].tap()
        
        // Enter notes
        let notesField = app.textViews["profile.activity.notes.0"]
        XCTAssertTrue(notesField.waitForExistence(timeout: 3))
        notesField.tap()
        notesField.typeText("Team building kickoff")
        
        // Toggle time on
        let timeToggle = app.switches["profile.activity.time.toggle.0"]
        if timeToggle.waitForExistence(timeout: 2) {
            timeToggle.tap()
        }
        
        // Save the activity
        app.buttons["profile.edit.save"].tap()
        
        // Verify activity appears
        XCTAssertTrue(app.staticTexts["Team building kickoff"].waitForExistence(timeout: 5))
    }
    
    func testEditActivityToggleTimeAndSave() throws {
        let app = XCUIApplication()
        app.activate()
        
        let uniqueName = "EditTestUser\(Int(Date().timeIntervalSince1970))"
        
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
        
        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()
        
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
        let app = XCUIApplication()
        app.activate()
        
        let uniqueName = "DeleteTestUser\(Int(Date().timeIntervalSince1970))"
        let noteText = "To be deleted"
        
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
        
        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()
        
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
    
    private func createPerson(fullName: String, title: String) {
        let names = fullName.split(separator: " ").map(String.init)
        let firstName = names.first ?? ""
        let lastName = names.last ?? ""
        
        let floatingAddButton = app.buttons["add.person.button"]
        if floatingAddButton.waitForExistence(timeout: 5) {
            floatingAddButton.tap()
        } else {
            // Empty state: no teams/persons exist
            let addMemberButton = app.buttons["empty.state.add.member.button"]
            XCTAssertTrue(addMemberButton.waitForExistence(timeout: 5), "Add member button should exist in empty state")
            addMemberButton.tap()
        }
        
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
        
//        XCTAssertTrue(app.scrollViews.buttons[fullName].waitForExistence(timeout: 5), "Newly added person should appear on grid")
    }
    
    func testAddActivityWithoutTime() throws {
        let app = XCUIApplication()
        app.activate()
        
        let uniqueName = "NoTimeTestUser\(Int(Date().timeIntervalSince1970))"
        let activityNotes = "All-day conference"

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
        
        // Open the person's profile
        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()

        // Enter edit mode and switch to Activity tab
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()

        // Add new activity
        app.buttons["profile.activity.add"].tap()

        // Enter notes
        let notesField = app.textViews.matching(identifier: "profile.activity.notes.*").firstMatch
        XCTAssertTrue(notesField.waitForExistence(timeout: 3), "Activity notes field should exist")
        notesField.tap()
        notesField.typeText(activityNotes)

        // Leave time toggle off (default state)

        // Save the activity
        app.buttons["profile.edit.save"].tap()

        // Verify activity appears in read mode
        XCTAssertTrue(app.staticTexts[activityNotes].waitForExistence(timeout: 5), "Saved activity notes should be visible")
    }
    
    func testAddActivityWithEndDateOnly() throws {
        let app = XCUIApplication()
        app.activate()
        
        let uniqueName = "EndDateTestUser\(Int(Date().timeIntervalSince1970))"
        let activityNotes = "Project deadline"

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
        
        // Open the person's profile
        let personCard = app.buttons["person.\(uniqueName).TestLast"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(uniqueName) should exist")
        personCard.tap()

        // Enter edit mode and switch to Activity tab
        app.buttons["profile.edit.button"].tap()
        app.buttons["profile.tab.activity"].tap()

        // Add new activity
        app.buttons["profile.activity.add"].tap()

        // Enter notes
        let notesField = app.textViews.matching(identifier: "profile.activity.notes.*").firstMatch
        XCTAssertTrue(notesField.waitForExistence(timeout: 3), "Activity notes field should exist")
        notesField.tap()
        notesField.typeText(activityNotes)

        // Set end date only
        let setEndButton = app.buttons.matching(identifier: "profile.activity.end.set.*").firstMatch
        XCTAssertTrue(setEndButton.waitForExistence(timeout: 2), "Set end button should exist")
        setEndButton.tap()

        // Save the activity
        app.buttons["profile.edit.save"].tap()

        // Verify activity appears in read mode
        XCTAssertTrue(app.staticTexts[activityNotes].waitForExistence(timeout: 5), "Saved activity notes should be visible")
    }
    
    func testAddActivityValidation() throws {
        let app = XCUIApplication()
        app.activate()
        
        let uniqueName = "ValidationTestUser\(Int(Date().timeIntervalSince1970))"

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
        let anyDisplayRow = app.otherElements.matching(NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.display.")).firstMatch
        XCTAssertTrue(anyDisplayRow.waitForExistence(timeout: 5), "At least one activity display row should exist")
    }
    
    func testAddActivity() throws {
        let app = XCUIApplication()
        app.activate()
        
        let uniqueName = "TestUser\(Int(Date().timeIntervalSince1970))"
        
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
