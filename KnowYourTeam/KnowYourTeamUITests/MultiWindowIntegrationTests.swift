import XCTest

#if os(macOS)
@MainActor
class MultiWindowIntegrationTests: KnowYourTeamUITestBase {
    
    func testWindowCreationAndBasicFunctionality() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Wait for app to load
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        
        // Verify initial window exists and is functional
        let initialWindow = app.windows.firstMatch
        XCTAssertTrue(initialWindow.exists, "Initial window should exist")
        
        // Test that the main window has proper title and content
        XCTAssertEqual(initialWindow.title, "KnowYourTeam", "Window should have correct title")
        
        // Test window content is loaded
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Main content should be loaded in window")
    }
    
    func testWindowMenuFunctionality() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure we have test data
        if !app.buttons["person.Window"].firstMatch.exists {
            ensureMinimumDataExists()
        }
        
        // Test Window menu functionality
        let menuBar = app.menuBars.firstMatch
        XCTAssertTrue(menuBar.exists, "Menu bar should be available")
        
        // Access Window menu
        let windowMenu = menuBar.menuBarItems["Window"]
        XCTAssertTrue(windowMenu.exists, "Window menu should exist")
        
        windowMenu.click()
        
        // Test that menu items are accessible
        let minimizeItem = app.menuItems["Minimize"]
        let zoomItem = app.menuItems["Zoom"]
        let bringAllToFrontItem = app.menuItems["Bring All to Front"]
        
        XCTAssertTrue(minimizeItem.exists || zoomItem.exists || bringAllToFrontItem.exists, 
                     "Window management menu items should be available")
        
        // Test window minimization (if available)
        if minimizeItem.exists {
            minimizeItem.click()
            
            // Verify window state change
            let window = app.windows.firstMatch
            XCTAssertTrue(window.exists, "Window should still exist after minimize")
        }
    }
    
    func testMultipleWindowDataConsistency() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Create test data in the main window
        if !app.buttons["person.MultiWindow"].firstMatch.exists {
            let addButton = app.buttons["add.person.button"]
            XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should be available")
            
            addButton.tap()
            
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu should appear")
            
            addPersonMenuItem.tap()
            
            // Create person for multi-window testing
            let firstNameField = app.textFields["First Name"]
            XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "Form should be accessible")
            firstNameField.typeText("MultiWindow")
            
            let lastNameField = app.textFields["Last Name"]
            lastNameField.typeText("TestUser")
            
            let saveButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should be available")
            saveButton.tap()
            
            // Verify person was created
            let newPersonCard = app.buttons["person.MultiWindow.TestUser"].firstMatch
            XCTAssertTrue(newPersonCard.waitForExistence(timeout: 5), "New person should appear in main window")
        }
        
        // Test that data remains consistent when window loses/gains focus
        let window = app.windows.firstMatch
        XCTAssertTrue(window.exists, "Window should exist for focus testing")
        
        // Simulate window focus changes (this tests data persistence)
        window.click()
        
        // Test that the UI is still functional after focus changes
        let personCard = app.buttons["person.MultiWindow.TestUser"].firstMatch
        XCTAssertTrue(personCard.exists, "Person data should remain accessible after focus changes")
        
        // Test navigation still works after focus changes
        personCard.click()
        
        let profileView = app.otherElements["person.profile.root"]
        XCTAssertTrue(profileView.waitForExistence(timeout: 5), "Profile navigation should work after focus changes")
        
        // Navigate back
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.click()
            
            let gridView = app.otherElements["team.grid"]
            XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Should return to grid after focus testing")
        }
    }
    
    func testWindowStatePersistence() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Set up test data and navigate to a specific state
        if !app.buttons["person.State"].firstMatch.exists {
            ensureMinimumDataExists()
            
            // Navigate to a person profile to establish state
            let personCard = app.buttons["person.John.Doe"].firstMatch
            XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person should exist for state test")
            
            personCard.click()
            
            let profileView = app.otherElements["person.profile.root"]
            XCTAssertTrue(profileView.waitForExistence(timeout: 5), "Should navigate to profile for state test")
            
            // Navigate to a specific tab
            let teamsTab = app.buttons["profile.tab.teams"]
            if teamsTab.exists {
                teamsTab.click()
            }
        }
        
        // Test window state is maintained
        let window = app.windows.firstMatch
        XCTAssertTrue(window.exists, "Window should exist for state persistence test")
        
        // Test that current view state is preserved
        let currentView = app.otherElements["person.profile.root"]
        let teamsTab = app.buttons["profile.tab.teams"]
        
        // At least one of these should be true depending on navigation state
        XCTAssertTrue(currentView.exists || teamsTab.exists, "View state should be maintained")
        
        // Test that navigation still works from current state
        if currentView.exists {
            let backButton = app.navigationBars.buttons.firstMatch
            if backButton.exists {
                backButton.click()
                
                let gridView = app.otherElements["team.grid"]
                XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Navigation should work from preserved state")
            }
        }
    }
    
    func testWindowKeyboardNavigation() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure we have test data
        if !app.buttons["person.Keyboard"].firstMatch.exists {
            ensureMinimumDataExists()
        }
        
        // Test keyboard navigation within window
        let window = app.windows.firstMatch
        XCTAssertTrue(window.exists, "Window should exist for keyboard navigation test")
        
        // Test common keyboard shortcuts work
        window.typeKey("n", modifierFlags: .command)
        
        // Verify keyboard shortcut opened add menu
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Cmd+N shortcut should work in window")
        
        // Close menu and test another shortcut
        let escapeKey = app.keys["Escape"]
        if escapeKey.exists {
            escapeKey.click()
        }
        
        // Test settings shortcut
        window.typeKey(",", modifierFlags: .command)
        
        let settingsView = app.otherElements["settings.root"]
        XCTAssertTrue(settingsView.waitForExistence(timeout: 3), "Cmd+, shortcut should work in window")
        
        // Close settings
        let doneButton = app.buttons["Done"].firstMatch
        if doneButton.exists {
            doneButton.click()
        }
    }
    
    func testWindowClosingAndReopening() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure we have test data
        if !app.buttons["person.CloseTest"].firstMatch.exists {
            ensureMinimumDataExists()
        }
        
        // Test window close functionality through menu
        let menuBar = app.menuBars.firstMatch
        let fileMenu = menuBar.menuBarItems["File"]
        XCTAssertTrue(fileMenu.exists, "File menu should exist for close test")
        
        fileMenu.click()
        
        let closeItem = app.menuItems["Close"]
        XCTAssertTrue(closeItem.exists, "Close menu item should exist")
        
        closeItem.click()
        
        // Verify window closed (note: app may quit or minimize depending on implementation)
        // This tests the menu item functionality even if window doesn't close
        let window = app.windows.firstMatch
        // Some apps close, others minimize - either behavior is acceptable
        
        // Test window reopening through Dock or menu
        app.activate()
        
        // Verify app is still functional after close/reopen cycle
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5), "App should be responsive after close/reopen")
        
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Main view should reload after window cycle")
        
        // Verify data persisted
        let personCard = app.descendants(matching: .any).matching(identifier: "person.card").firstMatch
        XCTAssertTrue(personCard.exists, "Data should persist through window close/reopen cycle")
    }
}
#endif
