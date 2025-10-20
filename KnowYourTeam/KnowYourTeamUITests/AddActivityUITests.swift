import XCTest

final class AddActivityUITests: XCTestCase {
    
    override func setUpWithError() throws {
        continueAfterFailure = false
    }
    
    func testAddActivityToPerson() throws {
        let app = XCUIApplication()
        app.launch()

        // Ensure there is at least one team so the add person menu is available
        let floatingAddButton = app.buttons["add.person.button"]
        if !floatingAddButton.waitForExistence(timeout: 5) {
            let addTeamButton = app.buttons["empty.state.add.team.button"]
            if addTeamButton.waitForExistence(timeout: 5) {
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
                XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist after adding team")
            }
        }

        // Ensure there is a test person; if not, add one via the Add Person flow
        let fullName = "TestFirst TestLast"
        var personNameLabel = app.staticTexts[fullName]
        if !personNameLabel.waitForExistence(timeout: 2) {
            floatingAddButton.tap()

            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
            addPersonMenuItem.tap()

            let addPersonNavigationBar = app.navigationBars["Add Team Member"]
            XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3), "Add Person sheet should appear")

            let firstNameField = app.textFields["First Name"]
            XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should exist")
            firstNameField.tap()
            firstNameField.typeText("TestFirst")

            let lastNameField = app.textFields["Last Name"]
            XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Last Name field should exist")
            lastNameField.tap()
            lastNameField.typeText("TestLast")

            let titleField = app.textFields["Job Title"]
            XCTAssertTrue(titleField.waitForExistence(timeout: 3), "Job Title field should exist")
            titleField.tap()
            titleField.typeText("TestTitle")

            let saveButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")
            XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled after valid input")
            saveButton.tap()

            XCTAssertFalse(addPersonNavigationBar.exists, "Add Person sheet should dismiss")

            personNameLabel = app.staticTexts[fullName]
            XCTAssertTrue(personNameLabel.waitForExistence(timeout: 5), "Newly added person should appear on grid")
        }

        // Open the person's profile
        personNameLabel.tap()

        // Enter edit mode then switch to Activity tab
        let editButton = app.buttons["profile.edit.button"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 3), "Edit button should exist on profile")
        editButton.tap()

        let activityTab = app.buttons["profile.tab.activity"]
        XCTAssertTrue(activityTab.waitForExistence(timeout: 3), "Activity tab should exist")
        activityTab.tap()

        // Add new activity (edit mode only)
        let addActivityButton = app.buttons["profile.activity.add"]
        XCTAssertTrue(addActivityButton.waitForExistence(timeout: 3), "Add Activity button should exist in edit mode")
        addActivityButton.tap()

        // Enter notes for the newly created activity draft (match by identifier prefix)
        let notesPredicate = NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.notes.")
        let notesField = app.descendants(matching: .any).matching(notesPredicate).firstMatch
        XCTAssertTrue(notesField.waitForExistence(timeout: 3), "Activity notes field should exist")
        notesField.tap()
        let noteText = "Team building kickoff"
        notesField.typeText(noteText)

        // Optionally toggle time on the draft
        let timeTogglePredicate = NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.time.toggle.")
        let timeToggle = app.switches.matching(timeTogglePredicate).firstMatch
        if timeToggle.waitForExistence(timeout: 2) {
            timeToggle.tap()
        }

        // Save edits
        let profileSaveButton = app.buttons["profile.edit.save"]
        XCTAssertTrue(profileSaveButton.waitForExistence(timeout: 3), "Profile save button should exist")
        profileSaveButton.tap()

        // Verify the activity appears in read mode with the notes text
        let displayedNote = app.staticTexts[noteText]
        XCTAssertTrue(displayedNote.waitForExistence(timeout: 5), "Saved activity notes should be visible in read mode")
    }

    func testEditActivityToggleTimeAndSave() throws {
        let app = XCUIApplication()
        app.launch()

        // Precondition: Have at least one person; reuse setup from add test if needed
        let fullName = "TestFirst TestLast"
        var personNameLabel = app.staticTexts[fullName]
        if !personNameLabel.waitForExistence(timeout: 3) {
            // Reuse add flow quickly
            let floatingAddButton = app.buttons["add.person.button"]
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5))
            floatingAddButton.tap()
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3))
            addPersonMenuItem.tap()
            let addPersonNavigationBar = app.navigationBars["Add Team Member"]
            XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3))
            let firstNameField = app.textFields["First Name"]; firstNameField.tap(); firstNameField.typeText("TestFirst")
            let lastNameField = app.textFields["Last Name"]; lastNameField.tap(); lastNameField.typeText("TestLast")
            let titleField = app.textFields["Job Title"]; titleField.tap(); titleField.typeText("TestTitle")
            app.buttons["Save"].firstMatch.tap()
            XCTAssertFalse(addPersonNavigationBar.exists)
            personNameLabel = app.staticTexts[fullName]
            XCTAssertTrue(personNameLabel.waitForExistence(timeout: 5))
        }
        personNameLabel.tap()

        // Enter edit, activity tab
        let editButton = app.buttons["profile.edit.button"]; XCTAssertTrue(editButton.waitForExistence(timeout: 3)); editButton.tap()
        let activityTab = app.buttons["profile.tab.activity"]; XCTAssertTrue(activityTab.waitForExistence(timeout: 3)); activityTab.tap()

        // Ensure at least one activity draft exists; if none, add one
        let notesPredicate = NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.notes.")
        var notesField = app.descendants(matching: .any).matching(notesPredicate).firstMatch
        if !notesField.waitForExistence(timeout: 2) {
            let addActivityButton = app.buttons["profile.activity.add"]; XCTAssertTrue(addActivityButton.waitForExistence(timeout: 3)); addActivityButton.tap()
            notesField = app.descendants(matching: .any).matching(notesPredicate).firstMatch
            XCTAssertTrue(notesField.waitForExistence(timeout: 3))
        }
        notesField.tap(); notesField.typeText("Toggle time test")

        // Toggle time on
        let timeToggle = app.switches.matching(NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.time.toggle.")).firstMatch
        if timeToggle.waitForExistence(timeout: 2) { timeToggle.tap() }

        // Try setting end date if "Set End" button exists
        let setEndButton = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.end.set.")).firstMatch
        if setEndButton.waitForExistence(timeout: 2) { setEndButton.tap() }

        // Save and verify no validation banner
        let profileSaveButton = app.buttons["profile.edit.save"]; XCTAssertTrue(profileSaveButton.waitForExistence(timeout: 3)); profileSaveButton.tap()
        let validationBanner = app.otherElements["profile.validation.activity"]
        XCTAssertFalse(validationBanner.waitForExistence(timeout: 2), "No activity validation banner should be visible after save")

        // Verify a display row exists
        let anyDisplayRow = app.otherElements.matching(NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.display.")).firstMatch
        XCTAssertTrue(anyDisplayRow.waitForExistence(timeout: 5), "At least one activity display row should exist")
    }

    func testDeleteActivityAndSave() throws {
        let app = XCUIApplication()
        app.launch()

        let fullName = "TestFirst TestLast"
        var personNameLabel = app.staticTexts[fullName]
        if !personNameLabel.waitForExistence(timeout: 3) {
            // Quick add flow if needed
            let floatingAddButton = app.buttons["add.person.button"]; XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5)); floatingAddButton.tap()
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch; XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3)); addPersonMenuItem.tap()
            let addPersonNavigationBar = app.navigationBars["Add Team Member"]; XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3))
            let firstNameField = app.textFields["First Name"]; firstNameField.tap(); firstNameField.typeText("TestFirst")
            let lastNameField = app.textFields["Last Name"]; lastNameField.tap(); lastNameField.typeText("TestLast")
            let titleField = app.textFields["Job Title"]; titleField.tap(); titleField.typeText("TestTitle")
            app.buttons["Save"].firstMatch.tap()
            XCTAssertFalse(addPersonNavigationBar.exists)
            personNameLabel = app.staticTexts[fullName]; XCTAssertTrue(personNameLabel.waitForExistence(timeout: 5))
        }
        personNameLabel.tap()

        // Add an activity then delete it
        let editButton = app.buttons["profile.edit.button"]; XCTAssertTrue(editButton.waitForExistence(timeout: 3)); editButton.tap()
        let activityTab = app.buttons["profile.tab.activity"]; XCTAssertTrue(activityTab.waitForExistence(timeout: 3)); activityTab.tap()

        // Ensure a draft exists with distinct note text
        let noteText = "To be deleted"
        var notesField = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.notes.")).firstMatch
        if !notesField.waitForExistence(timeout: 2) {
            let addActivityButton = app.buttons["profile.activity.add"]; XCTAssertTrue(addActivityButton.waitForExistence(timeout: 3)); addActivityButton.tap()
            notesField = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.notes.")).firstMatch
            XCTAssertTrue(notesField.waitForExistence(timeout: 3))
        }
        notesField.tap(); notesField.typeText(noteText)

        // Save to create activity
        var profileSaveButton = app.buttons["profile.edit.save"]; XCTAssertTrue(profileSaveButton.waitForExistence(timeout: 3)); profileSaveButton.tap()
        XCTAssertTrue(app.staticTexts[noteText].waitForExistence(timeout: 5), "Activity should appear in read mode")

        // Re-enter edit to delete
        let editButton2 = app.buttons["profile.edit.button"]; XCTAssertTrue(editButton2.waitForExistence(timeout: 3)); editButton2.tap()
        let activityTab2 = app.buttons["profile.tab.activity"]; XCTAssertTrue(activityTab2.waitForExistence(timeout: 3)); activityTab2.tap()

        // Tap delete on first draft
        let deleteButton = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "profile.activity.delete.")).firstMatch
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 3), "Delete button should exist for activity draft")
        deleteButton.tap()

        // Save and verify note no longer visible
        profileSaveButton = app.buttons["profile.edit.save"]; XCTAssertTrue(profileSaveButton.waitForExistence(timeout: 3)); profileSaveButton.tap()
        XCTAssertFalse(app.staticTexts[noteText].waitForExistence(timeout: 3), "Deleted activity note should not be visible")
    }
}
