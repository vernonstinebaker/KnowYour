import XCTest

final class AddTeamFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // Helper: open the Add Team sheet using team-related entry points only
    private func openAddTeamSheet(app: XCUIApplication, appearTimeout: TimeInterval = 10) {
        // 1) Use empty-state Add Team button when no teams exist
        let emptyStateAddTeam = app.buttons["empty.state.add.team.button"]
        if emptyStateAddTeam.waitForExistence(timeout: 3) {
            emptyStateAddTeam.tap()
        } else {
            // 2) Use floating add button menu when teams already exist
            let floatingAddButton = app.buttons["add.person.button"]
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 10), "Floating add button should exist when teams are present")
            floatingAddButton.tap()

            let addTeamMenuItem = app.buttons["Add Team"].firstMatch
            XCTAssertTrue(addTeamMenuItem.waitForExistence(timeout: 5), "Add Team menu item should appear from floating + menu")
            addTeamMenuItem.tap()
        }

        // Verify the Add Team form appears
        let teamNameField = app.textFields["add.team.name.field"]
        XCTAssertTrue(teamNameField.waitForExistence(timeout: appearTimeout), "Add Team form should appear with team name field")
    }

// Helper: Ensure at least one team exists
private func seedInitialTeamIfNeeded(app: XCUIApplication) {
    let emptyStateNoTeams = app.otherElements["empty.state.no.teams"]
    if emptyStateNoTeams.waitForExistence(timeout: 5) {
        let addTeamButton = app.buttons["empty.state.add.team.button"]
        XCTAssertTrue(addTeamButton.waitForExistence(timeout: 5), "Add Team button should exist in empty state")
        addTeamButton.tap()
        
        let teamNameField = app.textFields["add.team.name.field"]
        XCTAssertTrue(teamNameField.waitForExistence(timeout: 5), "Team Name field should appear")
        teamNameField.tap()
        teamNameField.typeText("Initial Team")

        let saveButton = app.buttons["add.team.save.button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Save button should appear")
        saveButton.tap()
        
        // Wait for grid to appear
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Grid should appear after adding team")
    }
}

// Helper: wait for element to disappear to avoid race conditions with dismiss animations
private func waitForDisappearance(_ element: XCUIElement, timeout: TimeInterval = 5, file: StaticString = #file, line: UInt = #line) {
    let predicate = NSPredicate(format: "exists == false")
    let exp = expectation(for: predicate, evaluatedWith: element)
    let result = XCTWaiter.wait(for: [exp], timeout: timeout)
    XCTAssertEqual(result, .completed, "Element did not disappear in time", file: file, line: line)
}

    func testAddFirstTeamFlow() throws {
        let app = XCUIApplication()
        app.launch()

        openAddTeamSheet(app: app)

        let teamNameField = app.textFields["add.team.name.field"]
        teamNameField.tap()
        teamNameField.typeText("Test Team")

        let saveTeamButton = app.buttons["add.team.save.button"]
        XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 5), "Save button should exist")
        saveTeamButton.tap()

        // Verify form dismisses
        waitForDisappearance(teamNameField, timeout: 10)
    }

    func testAddAdditionalTeamFlow() throws {
        let app = XCUIApplication()
        app.launch()

        seedInitialTeamIfNeeded(app: app)

        // Now use the floating add button to add another team
        openAddTeamSheet(app: app)

        let teamNameField = app.textFields["add.team.name.field"]
        teamNameField.tap()
        teamNameField.typeText("Additional Team")

        let saveTeamButton = app.buttons["add.team.save.button"]
        XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 5), "Save button should exist")
        saveTeamButton.tap()

        // Verify form dismisses
        waitForDisappearance(teamNameField, timeout: 10)
    }

    func testAddTeamFormValidation() throws {
        let app = XCUIApplication()
        app.launch()

        openAddTeamSheet(app: app)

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
        let app = XCUIApplication()
        app.launch()
        
        openAddTeamSheet(app: app)
        
        // Fill in team name
        let teamNameField = app.textFields["add.team.name.field"]
        teamNameField.tap()
        teamNameField.typeText("Green Team")
        
        // Select green color by tapping the Green button directly
        let greenColorButton = app.buttons["Green"]
        XCTAssertTrue(greenColorButton.waitForExistence(timeout: 3), "Green color button should exist")
        greenColorButton.tap()
        
        // Save the team
        let saveButton = app.buttons["add.team.save.button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Save button should exist")
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled")
        saveButton.tap()
        
        // Verify form dismisses
        waitForDisappearance(teamNameField, timeout: 10)
        
        // Verify team was created (look for team pill)
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertTrue(teamPills.firstMatch.waitForExistence(timeout: 5), "Team should be created")
    }
    
    func testTeamColorEnum() throws {
        let app = XCUIApplication()
        app.launch()
        
        openAddTeamSheet(app: app)
        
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
