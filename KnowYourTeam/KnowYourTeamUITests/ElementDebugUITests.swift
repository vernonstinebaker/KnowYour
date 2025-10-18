import XCTest

final class ElementDebugUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testDebugElementHierarchy() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 10))

        // Ensure there is at least one team
        let addButton = app.buttons["add.person.button"]
        if !addButton.waitForExistence(timeout: 10) {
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

            // Wait for the team to appear in the list to ensure view has updated
            XCTAssertTrue(app.staticTexts["Test Team"].waitForExistence(timeout: 5), "Test Team should appear in the list")

            // Now the floating add button should exist
            XCTAssertTrue(addButton.waitForExistence(timeout: 10), "Floating add button should exist after adding team")
        }

        // Prefer identifier-based lookup for stability
        let exists = addButton.waitForExistence(timeout: 10)
        print("add.person.button exists=\(exists)")
        XCTAssertTrue(exists, "Expected add.person.button to exist")

        // Tap the identified element (opens add menu/popover)
        addButton.tap()

        // Log any elements related to add/plus for debugging purposes
        let queries: [(String, XCUIElementQuery)] = [
            ("buttons", app.buttons),
            ("menuButtons", app.menuButtons),
            ("otherElements", app.otherElements),
            ("images", app.images)
        ]

        for (name, query) in queries {
            for el in query.allElementsBoundByIndex {
                let id = el.identifier
                let label = el.label
                if id.contains("add") || id.contains("plus") ||
                    label.localizedCaseInsensitiveContains("add") ||
                    label.localizedCaseInsensitiveContains("plus") {
                    print("\(name): id='\(id)', label='\(label)'")
                }
            }
        }
    }
}
