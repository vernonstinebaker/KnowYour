import XCTest

final class ElementDebugUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testDebugElementHierarchy() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 10))

        // Prefer identifier-based lookup for stability
        let addButton = app.otherElements["add.person.button"]
        let exists = addButton.waitForExistence(timeout: 5)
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
