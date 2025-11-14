import XCTest

final class ImportUITests: KnowYourTeamUITestBase {

    func testImportFileSelection() throws {
        // Navigate to import via menu - this tests the file picker flow
        let moreMenuButton = app.buttons[AccessibilityIdentifiers.moreActionsMenu].firstMatch
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: UITestTimeout.standard), "More actions menu button should be accessible")
        moreMenuButton.tap()

        // Tap Import Data using button label
        let importDataButton = app.buttons["Import Data"].firstMatch
        XCTAssertTrue(importDataButton.waitForExistence(timeout: UITestTimeout.standard), "Import Data menu item should appear")
        importDataButton.tap()

        // File picker should appear with Recents option
        let recentButton = app.buttons["Recents"].firstMatch
        XCTAssertTrue(recentButton.waitForExistence(timeout: UITestTimeout.standard), "Recent button should appear in file picker")
        
        // Cancel the file picker since we can't actually select a file in UI tests
        let cancelButton = app.buttons["Cancel"].firstMatch
        if cancelButton.exists {
            cancelButton.tap()
        }
        
        // Verify we return to the main view after canceling
        let teamGrid = app.otherElements[AccessibilityIdentifiers.teamGrid].firstMatch
        XCTAssertTrue(teamGrid.waitForExistence(timeout: UITestTimeout.standard), "Should return to team grid after canceling file picker")
    }

    func testImportFilePickerBrowseOptions() throws {
        // Test that file picker shows expected browsing options
        let moreMenuButton = app.buttons[AccessibilityIdentifiers.moreActionsMenu].firstMatch
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: UITestTimeout.standard), "More actions menu button should be accessible")
        moreMenuButton.tap()

        let importDataButton = app.buttons["Import Data"].firstMatch
        XCTAssertTrue(importDataButton.waitForExistence(timeout: UITestTimeout.standard), "Import Data menu item should appear")
        importDataButton.tap()

        // Verify common file picker locations are available
        let recentButton = app.buttons["Recents"].firstMatch
        XCTAssertTrue(recentButton.waitForExistence(timeout: UITestTimeout.standard), "Recent button should appear")
        
        // Look for other common file picker options (may vary by iOS version)
        let browseButton = app.buttons["Browse"].firstMatch
        if browseButton.exists {
            XCTAssertTrue(browseButton.isHittable, "Browse button should be tappable")
        }
        
        // Cancel the picker
        let cancelButton = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(cancelButton.waitForExistence(timeout: UITestTimeout.short), "Cancel button should be available")
        cancelButton.tap()
    }

    func testImportMenuAccessibility() throws {
        // Test that the import menu items are properly accessible
        let moreMenuButton = app.buttons[AccessibilityIdentifiers.moreActionsMenu].firstMatch
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: UITestTimeout.standard), "More actions menu button should be accessible")
        moreMenuButton.tap()

        let importDataButton = app.buttons["Import Data"].firstMatch
        XCTAssertTrue(importDataButton.waitForExistence(timeout: UITestTimeout.standard), "Import Data menu item should appear")
        XCTAssertTrue(importDataButton.isHittable, "Import Data button should be tappable")
        
        // Test that we can dismiss the menu without selecting anything
        // Tap outside the menu or wait for it to dismiss
        app.tap() // Tap outside to dismiss
        waitForAnimation(timeout: UITestDelay.short)
        
        // Verify we're back at the main view
        let teamGrid = app.otherElements[AccessibilityIdentifiers.teamGrid].firstMatch
        XCTAssertTrue(teamGrid.exists, "Should return to team grid after dismissing menu")
    }

    func testImportFlowCancellation() throws {
        // Test various cancellation scenarios in the import flow
        let moreMenuButton = app.buttons[AccessibilityIdentifiers.moreActionsMenu].firstMatch
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: UITestTimeout.standard), "More actions menu button should be accessible")
        moreMenuButton.tap()

        let importDataButton = app.buttons["Import Data"].firstMatch
        XCTAssertTrue(importDataButton.waitForExistence(timeout: UITestTimeout.standard), "Import Data menu item should appear")
        importDataButton.tap()

        // Test file picker cancellation
        let cancelButton = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(cancelButton.waitForExistence(timeout: UITestTimeout.standard), "Cancel button should be available in file picker")
        cancelButton.tap()

        // Verify we're back at the main view
        let teamGrid = app.otherElements[AccessibilityIdentifiers.teamGrid].firstMatch
        XCTAssertTrue(teamGrid.waitForExistence(timeout: UITestTimeout.standard), "Should return to team grid after canceling")
        
        // Verify we can start the import flow again
        moreMenuButton.tap()
        let importDataButtonSecond = app.buttons["Import Data"].firstMatch
        XCTAssertTrue(importDataButtonSecond.waitForExistence(timeout: UITestTimeout.standard), "Import Data should still be accessible after cancellation")
        
        // Cancel the second time as well
        let cancelButtonSecond = app.buttons["Cancel"].firstMatch
        if cancelButtonSecond.waitForExistence(timeout: UITestTimeout.short) {
            cancelButtonSecond.tap()
        }
    }
}