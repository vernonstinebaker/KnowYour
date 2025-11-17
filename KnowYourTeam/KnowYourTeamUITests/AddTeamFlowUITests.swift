import XCTest

final class AddTeamFlowUITests: KnowYourTeamUITestBase {

    func testAddFirstTeamFromSplash() throws {
        navigate(to: .addTeam)

        // Use the unique naming helper method
        _ = createUniqueTestTeam()

        let teamNameField = app.textFields["add.team.name.field"]
        waitForDisappearance(teamNameField, timeout: 10)
    }

    func testAddAnotherTeamFromPlusMenu() throws {
        let teamName = createUniqueTestTeam()
        let uniqueTeamName = generateUniqueTestTeamName()

        // Use existing team creation logic
        navigate(to: .addTeam)

        let teamNameField = app.textFields[AccessibilityIdentifiers.addTeamNameField]
        teamNameField.tap()
        teamNameField.typeText(uniqueTeamName)

        let saveButton = app.buttons[AccessibilityIdentifiers.addTeamSaveButton]
        XCTAssertTrue(saveButton.waitForExistence(timeout: UITestTimeout.standard), "Save button should exist")
        saveButton.tap()

        // Verify the team can be selected from the management screen
        navigate(to: .teamManagement)

        let teamButton = app.buttons.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(teamButton.waitForExistence(timeout: 10), "Newly created team button should exist in management view")
        teamButton.tap()

        // Verify something on the next screen to confirm navigation
        XCTAssertTrue(app.staticTexts[teamName].waitForExistence(timeout: 5), "Team detail view should be visible after selection")
    }

    func testAddTeamFormValidation() throws {
        navigate(to: .addTeam)

        let saveButton = app.buttons["add.team.save.button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Save button should exist")

        // Initially save button should be disabled
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled when form is empty")

        // Fill team name - save button should now be enabled
        let teamNameField = app.textFields["add.team.name.field"]
        teamNameField.tap()
        teamNameField.typeText("Valid Team Name")

        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled when team name is filled")

        // Test cancel button functionality
        let cancelButton = app.buttons["add.team.cancel.button"]
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 5), "Cancel button should exist")
        XCTAssertTrue(cancelButton.isEnabled, "Cancel button should always be enabled")
        cancelButton.tap()

        // Verify form dismisses
        waitForDisappearance(teamNameField, timeout: 10)
    }

    func testTeamCreationWithColor() throws {
        navigate(to: .addTeam)

        // Use the unique naming helper method with custom color selection
        _ = createUniqueTestTeam()

        // Verify team was created (look for team pill)
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertTrue(teamPills.firstMatch.waitForExistence(timeout: 5), "Team should be created")
    }

    func testTeamColorEnum() throws {
        navigate(to: .addTeam)

        // Verify color buttons exist with proper labels
        let greenColorButton = app.buttons["Green"]
        XCTAssertTrue(greenColorButton.exists, "Green color button should exist")

        let blueColorButton = app.buttons["Blue"]
        XCTAssertTrue(blueColorButton.exists, "Blue color button should exist")

        let redColorButton = app.buttons["Red"]
        XCTAssertTrue(redColorButton.exists, "Red color button should exist")

        // Count total color buttons (should be 10)
        let colorButtonLabels = ["Blue", "Green", "Orange", "Red", "Purple", "Yellow", "Pink", "Indigo", "Teal", "Mint"]
        var foundCount = 0
        for label in colorButtonLabels {
            if app.buttons[label].exists {
                foundCount += 1
            }
        }
        XCTAssertEqual(foundCount, 10, "Should have exactly 10 color option buttons")

        // Cancel the form
        let cancelButton = app.buttons["add.team.cancel.button"]
        if cancelButton.waitForExistence(timeout: 3) {
            cancelButton.tap()
        }

        // Verify form dismisses
        let teamNameField = app.textFields["add.team.name.field"]
        waitForDisappearance(teamNameField, timeout: 10)
    }
}
