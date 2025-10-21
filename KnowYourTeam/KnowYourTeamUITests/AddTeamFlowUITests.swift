import XCTest

final class AddTeamFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // Helper: open the Add Team sheet using any available entry point
    private func openAddTeamSheet(app: XCUIApplication, appearTimeout: TimeInterval = 10) {
        // 1) Prefer empty-state Add Team button when database is empty
        let emptyStateAddTeam = app.buttons["empty.state.add.team.button"]
        if emptyStateAddTeam.waitForExistence(timeout: 3) {
            emptyStateAddTeam.tap()
        } else {
            // 2) Try floating add button menu path
            let floatingAddButton = app.buttons["add.person.button"]
            if floatingAddButton.waitForExistence(timeout: 10) {
                floatingAddButton.tap()

                let addTeamMenuItem = app.buttons["Add Team"].firstMatch
                XCTAssertTrue(addTeamMenuItem.waitForExistence(timeout: 5), "Add Team menu item should appear from floating + menu")
                addTeamMenuItem.tap()
            } else {
                // 3) Fallback to Manage Teams toolbar menu path
                let moreMenuButton = app.buttons["More actions menu"]
                XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 10), "Ellipsis more actions menu button not found")
                moreMenuButton.tap()

                let manageTeamsButton = app.buttons["Manage Teams"]
                XCTAssertTrue(manageTeamsButton.waitForExistence(timeout: 5), "Manage Teams menu item not found")
                manageTeamsButton.tap()

                let addTeamButton = app.buttons["team.management.add.team"]
                XCTAssertTrue(addTeamButton.waitForExistence(timeout: 5), "Add team button should exist in team management")
                addTeamButton.tap()
            }
        }

        let addTeamNavigationBar = app.navigationBars["Add Team"]
        XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: appearTimeout), "Add Team sheet should appear")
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
XCTAssertTrue(teamNameField.waitForExistence(timeout: 5), "Team Name field should exist")
teamNameField.tap()
teamNameField.typeText("Test Team")

let saveTeamButton = app.buttons["add.team.save.button"]
XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 5), "Save button should exist")
saveTeamButton.tap()

        let addTeamNavigationBar = app.navigationBars["Add Team"]
        waitForDisappearance(addTeamNavigationBar, timeout: 10)
    }

func testAddAdditionalTeamFlow() throws {
    let app = XCUIApplication()
    app.launch()

    seedInitialTeamIfNeeded(app: app)

    // Navigate to team management directly
    let moreMenuButton = app.buttons["More actions menu"]
    XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 10), "Ellipsis more actions menu button not found")
    moreMenuButton.tap()

    let manageTeamsButton = app.buttons["Manage Teams"]
    XCTAssertTrue(manageTeamsButton.waitForExistence(timeout: 5), "Manage Teams menu item not found")
    manageTeamsButton.tap()

    let manageTeamsTitle = app.navigationBars["Manage Teams"]
    XCTAssertTrue(manageTeamsTitle.waitForExistence(timeout: 10), "Manage Teams navigation title not found after navigation")

    let addTeamButton = app.buttons["team.management.add.team"]
    XCTAssertTrue(addTeamButton.waitForExistence(timeout: 5), "Add team button should exist in team management")
    addTeamButton.tap()

    let addTeamNavigationBar = app.navigationBars["Add Team"]
    XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 10), "Add Team sheet should appear")

let teamNameField = app.textFields["add.team.name.field"]
XCTAssertTrue(teamNameField.waitForExistence(timeout: 5), "Team Name field should exist")
teamNameField.tap()
teamNameField.typeText("Additional Team")

let saveTeamButton = app.buttons["add.team.save.button"]
XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 5), "Save button should exist")
saveTeamButton.tap()

    waitForDisappearance(addTeamNavigationBar, timeout: 10)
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
XCTAssertTrue(teamNameField.waitForExistence(timeout: 5), "Team Name field should exist")
teamNameField.tap()
teamNameField.typeText("Valid Team Name")

XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled when team name is filled")

// Test cancel button functionality
let cancelButton = app.buttons["add.team.cancel.button"]
XCTAssertTrue(cancelButton.waitForExistence(timeout: 5), "Cancel button should exist")
XCTAssertTrue(cancelButton.isEnabled, "Cancel button should always be enabled")
cancelButton.tap()

        let addTeamNavigationBar = app.navigationBars["Add Team"]
        waitForDisappearance(addTeamNavigationBar, timeout: 10)
    }
    
    func testTeamCreationWithColor() throws {
        let app = XCUIApplication()
        app.launch()
        
        openAddTeamSheet(app: app)
        
        // Fill in team name
        let teamNameField = app.textFields["add.team.name.field"]
        XCTAssertTrue(teamNameField.waitForExistence(timeout: 5), "Team Name field should exist")
        teamNameField.tap()
        teamNameField.typeText("Green Team")
        
        // Select a color (look for color picker)
        let colorPicker = app.buttons.matching(identifier: "team.color.picker").firstMatch
        if colorPicker.waitForExistence(timeout: 3) {
            colorPicker.tap()
            
            // Select green color
            let greenColorButton = app.buttons["color.green"]
            if greenColorButton.waitForExistence(timeout: 3) {
                greenColorButton.tap()
            }
        }
        
        // Save the team
        let saveButton = app.buttons["add.team.save.button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Save button should exist")
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled")
        saveButton.tap()
        
        // Verify sheet dismisses
        let addTeamNavigationBar = app.navigationBars["Add Team"]
        waitForDisappearance(addTeamNavigationBar, timeout: 10)
        
        // Verify team was created (look for team pill)
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertTrue(teamPills.firstMatch.waitForExistence(timeout: 5), "Team should be created")
    }
    
    func testTeamColorEnum() throws {
        let app = XCUIApplication()
        app.launch()
        
        openAddTeamSheet(app: app)
        
        // Verify color picker exists and has multiple color options
        let colorPicker = app.buttons.matching(identifier: "team.color.picker").firstMatch
        if colorPicker.waitForExistence(timeout: 3) {
            colorPicker.tap()
            
            // Verify multiple color options are available
            let colorButtons = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'color.'"))
            XCTAssertGreaterThanOrEqual(colorButtons.count, 10, "Should have at least 10 color options")
            
            // Test a specific color
            let blueColorButton = app.buttons["color.blue"]
            XCTAssertTrue(blueColorButton.exists, "Blue color option should exist")
        }
        
        // Cancel the sheet
        let cancelButton = app.buttons["add.team.cancel.button"]
        if cancelButton.waitForExistence(timeout: 3) {
            cancelButton.tap()
        }
    }
}
