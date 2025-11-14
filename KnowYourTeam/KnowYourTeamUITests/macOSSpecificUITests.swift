import XCTest

final class macOSSpecificUITests: KnowYourTeamUITestBase {

    func testBasicWindowManagement() throws {
        // Test that the main window is properly configured
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.waitForExistence(timeout: 5), "Main window should exist")

        // Test window title
        XCTAssertEqual(mainWindow.title, "KnowYourTeam", "Window should have correct title")
    }

    func testToolbarIntegration() throws {
        // Test toolbar presence and functionality
        let toolbar = app.toolbars.firstMatch
        XCTAssertTrue(toolbar.exists, "Toolbar should exist")

        // Test toolbar buttons that actually exist
        let moreActionsMenu = app.buttons[AccessibilityIdentifiers.moreActionsMenu]
        XCTAssertTrue(moreActionsMenu.exists, "More actions menu should exist")

        let settingsButton = app.buttons["settings.button"]
        XCTAssertTrue(settingsButton.exists, "Settings toolbar button should exist")

        // Test settings button functionality
        settingsButton.tap()

        // Verify settings sheet is presented
        let settingsView = app.otherElements["settings.root"]
        XCTAssertTrue(settingsView.waitForExistence(timeout: 5), "Settings view should be presented")

        // Dismiss settings
        let doneButton = app.buttons[AccessibilityIdentifiers.doneButton]
        if doneButton.exists {
            doneButton.tap()
        }
    }

    func testMoreActionsMenu() throws {
        // Test more actions menu functionality
        let moreActionsMenu = app.buttons[AccessibilityIdentifiers.moreActionsMenu]
        XCTAssertTrue(moreActionsMenu.waitForExistence(timeout: 5), "More actions menu should exist")

        moreActionsMenu.tap()

        // Test menu items that actually exist
        let manageTeamsItem = app.buttons["Manage Teams"]
        XCTAssertTrue(manageTeamsItem.exists, "Manage Teams menu item should exist")

        let shareDataItem = app.buttons["Share Data"]
        XCTAssertTrue(shareDataItem.exists, "Share Data menu item should exist")

        let importDataItem = app.buttons["Import Data"]
        XCTAssertTrue(importDataItem.exists, "Import Data menu item should exist")

        // Test import functionality
        importDataItem.tap()

        // Verify import interface appears
        let importView = app.otherElements["shareImportView"]
        XCTAssertTrue(importView.waitForExistence(timeout: 3), "Import view should appear")

        // Test cancel
        let cancelButton = app.buttons["Cancel"]
        if cancelButton.exists {
            cancelButton.tap()
        }
    }

    func testSheetPresentationOnMac() throws {
        // Test that sheets are presented as modal windows on macOS
        let plusMenuButton = app.buttons[AccessibilityIdentifiers.plusMenuButton]
        XCTAssertTrue(plusMenuButton.waitForExistence(timeout: 5), "Plus menu button should exist")

        plusMenuButton.tap()

        // Test add person menu item
        let addPersonMenuItem = app.buttons[AccessibilityIdentifiers.addPersonMenuItem]
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should exist")

        addPersonMenuItem.tap()

        // On macOS, sheets appear as separate windows or sheets
        let addPersonSheet = app.sheets.element(boundBy: 0)
        let addPersonWindow = app.windows["Add Person"]

        let sheetExists = addPersonSheet.exists || addPersonWindow.exists
        XCTAssertTrue(sheetExists, "Add person should appear as sheet or modal window on macOS")

        // Dismiss sheet
        let cancelButton = app.buttons["Cancel"]
        if cancelButton.exists {
            cancelButton.tap()
        }
    }

    func testKeyboardShortcuts() throws {
        // Test keyboard shortcuts on macOS
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.waitForExistence(timeout: 5), "Main window should exist")

        // Test Cmd+N for new person (if implemented)
        mainWindow.typeKey("n", modifierFlags: .command)

        // Check if add person interface appears
        let addPersonMenuItem = app.buttons[AccessibilityIdentifiers.addPersonMenuItem]
        if addPersonMenuItem.waitForExistence(timeout: 2) {
            // Close menu if it appeared
            let escapeKey = app.keys["Escape"]
            if escapeKey.exists {
                escapeKey.tap()
            }
        }

        // Test Cmd+, for preferences (if implemented)
        mainWindow.typeKey(",", modifierFlags: .command)

        // Check if settings appear
        let settingsView = app.otherElements["settings.root"]
        if settingsView.waitForExistence(timeout: 2) {
            // Close settings
            let doneButton = app.buttons[AccessibilityIdentifiers.doneButton]
            if doneButton.exists {
                doneButton.tap()
            }
        }
    }

    func testMenuBarExtraOnMac() throws {
        // Test that menu bar extra exists on macOS
        // Note: This tests the MenuBarExtra functionality
        let menuBarExtras = app.menuBarExtras
        if menuBarExtras.count > 0 {
            let menuBarExtra = menuBarExtras.firstMatch
            XCTAssertTrue(menuBarExtra.exists, "Menu bar extra should exist on macOS")
            
            // Test clicking the menu bar extra
            menuBarExtra.click()
            
            // Verify menu bar content appears
            let recentPeopleText = app.staticTexts["Recent People"]
            let addPersonButton = app.buttons["Add Person…"]
            let addTeamButton = app.buttons["Add Team…"]
            
            // At least one of these should exist
            let menuContentExists = recentPeopleText.exists || addPersonButton.exists || addTeamButton.exists
            XCTAssertTrue(menuContentExists, "Menu bar extra content should be accessible")
            
            // Close menu bar extra by clicking elsewhere
            let mainWindow = app.windows.firstMatch
            mainWindow.click()
        }
    }
}