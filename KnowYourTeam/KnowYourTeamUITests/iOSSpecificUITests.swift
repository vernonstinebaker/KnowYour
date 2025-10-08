import XCTest

final class iOSSpecificUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false

        // Launch app
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    func testNavigationStackBehavior() throws {
        // Test that navigation works properly on iOS
        let teamGridView = app.otherElements["teamGridView"]
        XCTAssertTrue(teamGridView.waitForExistence(timeout: 5), "Team grid view should be visible")

        // Test navigation to person profile (assuming test data exists)
        let personCards = app.buttons.matching(identifier: "personCard_")
        if personCards.count > 0 {
            let firstPersonCard = personCards.element(boundBy: 0)
            firstPersonCard.tap()

            // Verify navigation occurred
            let navigationBar = app.navigationBars.firstMatch
            XCTAssertTrue(navigationBar.waitForExistence(timeout: 2), "Navigation bar should show person name")

            // Test back navigation
            let backButton = navigationBar.buttons.element(boundBy: 0) // Usually the first button is back
            if backButton.exists {
                backButton.tap()

                // Verify we're back to team grid
                XCTAssertTrue(teamGridView.waitForExistence(timeout: 2), "Should be back to team grid view")
            }
        }
    }

    func testSheetPresentationAndDismissal() throws {
        // Test sheet presentation for adding person
        let addButton = app.buttons["addPersonButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add person button should exist")

        addButton.tap()

        // Verify sheet is presented
        let sheet = app.sheets.firstMatch
        XCTAssertTrue(sheet.waitForExistence(timeout: 2), "Add person sheet should be presented")

        // Test sheet dismissal
        let cancelButton = sheet.buttons["Cancel"]
        if cancelButton.exists {
            cancelButton.tap()

            // Verify sheet is dismissed
            XCTAssertFalse(sheet.exists, "Sheet should be dismissed")
        }
    }

    func testModalPresentationStyle() throws {
        // Test that modals are presented with correct style on iOS
        let addTeamButton = app.buttons["addTeamButton"]
        if addTeamButton.waitForExistence(timeout: 2) {
            addTeamButton.tap()

            // Verify modal presentation
            let modal = app.sheets.firstMatch
            XCTAssertTrue(modal.waitForExistence(timeout: 2), "Add team modal should be presented as sheet")

            // Dismiss modal
            let cancelButton = modal.buttons["Cancel"]
            if cancelButton.exists {
                cancelButton.tap()
            }
        }
    }

    func testNavigationBarAppearance() throws {
        // Test navigation bar styling and behavior
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.waitForExistence(timeout: 5))

        // Check for navigation bar elements
        let navigationBar = app.navigationBars.firstMatch
        XCTAssertTrue(navigationBar.exists, "Navigation bar should exist")

        // Test toolbar items are accessible
        let toolbarButtons = navigationBar.buttons
        XCTAssertGreaterThan(toolbarButtons.count, 0, "Navigation bar should have toolbar items")
    }

    func testDynamicTypeSupport() throws {
        // Test that UI adapts to different text sizes (basic check)
        let teamGridView = app.otherElements["teamGridView"]
        XCTAssertTrue(teamGridView.waitForExistence(timeout: 5), "Team grid should be visible with dynamic type")

        // Test that text elements are readable
        let buttons = app.buttons.allElementsBoundByIndex
        XCTAssertGreaterThan(buttons.count, 0, "App should have interactive elements")
    }
}