import XCTest

final class macOSSpecificUITests: XCTestCase {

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

    func testWindowManagement() throws {
        // Test that the main window is properly configured
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.waitForExistence(timeout: 5), "Main window should exist")

        // Test window title
        XCTAssertEqual(mainWindow.title, "KnowYourTeam", "Window should have correct title")
    }

    func testMenuBarIntegration() throws {
        // Test menu bar items
        let menuBar = app.menuBars.firstMatch
        XCTAssertTrue(menuBar.exists, "Menu bar should exist")

        // Test KnowYourTeam menu
        let appMenu = menuBar.menuBarItems["KnowYourTeam"]
        XCTAssertTrue(appMenu.exists, "App menu should exist")

        appMenu.click()

        // Test menu items
        let aboutItem = app.menuItems["About KnowYourTeam"]
        XCTAssertTrue(aboutItem.exists, "About menu item should exist")

        // Test File menu
        let fileMenu = menuBar.menuBarItems["File"]
        XCTAssertTrue(fileMenu.exists, "File menu should exist")

        fileMenu.click()

        // Test import/export menu items
        let importItem = app.menuItems["Import Data…"]
        let exportItem = app.menuItems["Share Data…"]

        XCTAssertTrue(importItem.exists, "Import menu item should exist")
        XCTAssertTrue(exportItem.exists, "Export menu item should exist")
    }

    func testToolbarIntegration() throws {
        // Test toolbar presence and functionality
        let toolbar = app.toolbars.firstMatch
        XCTAssertTrue(toolbar.exists, "Toolbar should exist")

        // Test toolbar buttons
        let addPersonButton = toolbar.buttons["addPersonButton"]
        XCTAssertTrue(addPersonButton.exists, "Add person toolbar button should exist")

        let settingsButton = toolbar.buttons["settingsButton"]
        XCTAssertTrue(settingsButton.exists, "Settings toolbar button should exist")

        // Test toolbar button functionality
        addPersonButton.click()

        // Verify sheet/modal is presented
        let addPersonSheet = app.sheets["Add Person"]
        XCTAssertTrue(addPersonSheet.exists, "Add person sheet should be presented")

        // Dismiss sheet
        let cancelButton = addPersonSheet.buttons["Cancel"]
        if cancelButton.exists {
            cancelButton.tap()
        }
    }

    func testWindowToolbarCustomization() throws {
        // Test macOS-specific toolbar customization
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.exists)

        // Test toolbar visibility toggle (if implemented)
        // This would test collapsing/expanding the toolbar

        // Test toolbar item grouping
        let toolbar = app.toolbars.firstMatch
        XCTAssertTrue(toolbar.exists)

        // Verify toolbar contains expected items
        let toolbarButtons = toolbar.buttons
        XCTAssertGreaterThan(toolbarButtons.count, 0, "Toolbar should have buttons")

        // Test toolbar item accessibility
        for button in toolbarButtons.allElementsBoundByIndex {
            XCTAssertFalse(button.label.isEmpty, "Toolbar button should have accessible label")
        }
    }

    func testSheetPresentationOnMac() throws {
        // Test that sheets are presented as modal windows on macOS
        let addPersonButton = app.buttons["addPersonButton"]
        XCTAssertTrue(addPersonButton.waitForExistence(timeout: 5), "Add person button should exist")

        addPersonButton.click()

        // On macOS, sheets appear as separate windows
        let allWindows = app.windows
        var sheetWindow: XCUIElement?

        // Find a window with "Add" in the title
        for i in 0..<allWindows.count {
            let window = allWindows.element(boundBy: i)
            if window.title.contains("Add") {
                sheetWindow = window
                break
            }
        }

        XCTAssertNotNil(sheetWindow, "Add person should appear as modal window on macOS")
    }

    func testFileDialogPresentation() throws {
        // Test file open/save dialogs on macOS
        let importButton = app.buttons["importDataButton"]
        XCTAssertTrue(importButton.exists)

        importButton.click()

        // On macOS, this should present a file open dialog
        // The exact dialog depends on the implementation

        // Test that we can interact with file dialogs
        let fileDialog = app.dialogs.firstMatch
        if fileDialog.exists {
            // Test cancel functionality
            let cancelButton = fileDialog.buttons["Cancel"]
            if cancelButton.exists {
                cancelButton.tap()
            }
        }
    }

    func testContextMenuOnMac() throws {
        // Test right-click context menus on macOS
        let personCard = app.buttons["personCard_Alice"].firstMatch
        XCTAssertTrue(personCard.exists)

        // Right-click to show context menu
        personCard.rightClick()

        // Check if context menu appears
        let contextMenu = app.menus.firstMatch
        if contextMenu.exists {
            // Test context menu items
            let editItem = contextMenu.menuItems["Edit"]
            if editItem.exists {
                editItem.click()

                // Verify navigation to edit view
                let editView = app.otherElements["personEditView"]
                XCTAssertTrue(editView.exists, "Should navigate to edit view")
            }
        }
    }

    func testWindowResizingBehavior() throws {
        // Test how the UI adapts to window resizing
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.exists)

        // Test different window sizes
        let sizes = [
            CGSize(width: 800, height: 600),
            CGSize(width: 1200, height: 800),
            CGSize(width: 400, height: 300) // Very small
        ]

        for size in sizes {
            // Note: Window resizing not directly supported in XCUITest
            // mainWindow.resize(to: size)

            // Verify content is still accessible
            let teamGridView = app.otherElements["teamGridView"]
            XCTAssertTrue(teamGridView.exists, "Team grid should remain visible at size \(size)")

            // Test that scrolling works if needed
            let scrollView = app.scrollViews.firstMatch
            if scrollView.exists {
                scrollView.swipeUp()
                scrollView.swipeDown()
            }
        }
    }

    func testMenuBarDataOperations() throws {
        // Test data operations through menu bar
        let menuBar = app.menuBars.firstMatch
        let fileMenu = menuBar.menuBarItems["File"]
        XCTAssertTrue(fileMenu.exists)

        fileMenu.click()

        // Test export through menu
        let exportItem = app.menuItems["Share Data…"]
        XCTAssertTrue(exportItem.exists)

        exportItem.click()

        // Verify export interface appears
        let exportView = app.otherElements["shareExportView"]
        XCTAssertTrue(exportView.exists, "Export view should appear")

        // Test cancel
        let cancelButton = app.buttons["Cancel"]
        if cancelButton.exists {
            cancelButton.tap()
        }
    }

    func testKeyboardShortcuts() throws {
        // Test keyboard shortcuts on macOS
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.exists)

        // Test common shortcuts (if implemented)
        // Cmd+N for new person
        mainWindow.typeKey("n", modifierFlags: .command)

        // Check if add person interface appears
        let addPersonSheet = app.sheets["Add Person"]
        let addPersonWindow = app.windows["Add Person"]

        if addPersonSheet.exists || addPersonWindow.exists {
            // Dismiss it
            let cancelButton = app.buttons["Cancel"]
            if cancelButton.exists {
                cancelButton.tap()
            }
        }

        // Test Cmd+, for preferences
        mainWindow.typeKey(",", modifierFlags: .command)

        // Check if settings appear
        let settingsView = app.otherElements["settingsView"]
        if settingsView.exists {
            // Dismiss settings
            let doneButton = app.buttons["Done"]
            if doneButton.exists {
                doneButton.tap()
            }
        }
    }

    func testFullScreenMode() throws {
        // Test full screen functionality on macOS
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.exists)

        // Enter full screen (if supported)
        // Note: This might not work in all test environments
        mainWindow.typeKey("f", modifierFlags: [.command, .control])

        // Test that UI still works in full screen
        let teamGridView = app.otherElements["teamGridView"]
        XCTAssertTrue(teamGridView.exists, "Team grid should work in full screen")

        // Exit full screen
        mainWindow.typeKey("f", modifierFlags: [.command, .control])
    }
}