import XCTest

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

@MainActor
class CrossPlatformIntegrationTests: KnowYourTeamUITestBase {
    
    // MARK: - Core Functionality Cross-Platform Tests
    
    func testCompletePersonCreationWorkflow() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure we start with clean state
        if !app.buttons["person.CrossPlatform"].firstMatch.exists {
            // Test complete person creation workflow that should work identically on both platforms
            let addButton = app.buttons["plus.menu.button"]
            XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should be available on both platforms")
            
            addButton.tap()
            
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu should appear on both platforms")
            XCTAssertFalse(addPersonMenuItem.label.isEmpty, "Menu item should have accessible label")
            
            addPersonMenuItem.tap()
            
            // Test form interaction
            let firstNameField = app.textFields["First Name"]
            XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "Form should be accessible on both platforms")
            XCTAssertFalse(firstNameField.label.isEmpty, "Form field should have accessible label")
            
            firstNameField.tap()
            firstNameField.typeText("CrossPlatform")
            
            let lastNameField = app.textFields["Last Name"]
            XCTAssertTrue(lastNameField.waitForExistence(timeout: 3), "Form should have all required fields on both platforms")
            lastNameField.tap()
            lastNameField.typeText("TestUser")
            
            let titleField = app.textFields["Job Title"]
            if titleField.exists {
                titleField.tap()
                titleField.typeText("QA Engineer")
            }
            
            // Test save functionality
            let saveButton = app.buttons["add.team.save.button"]
            XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should be available on both platforms")
            XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled after valid input")
            
            saveButton.tap()
            
            // Verify person was created successfully on both platforms
            let gridView = app.otherElements["team.grid"]
            XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Should return to main view after creation on both platforms")
            
            let newPersonCard = app.buttons["person.CrossPlatform.TestUser"].firstMatch
            XCTAssertTrue(newPersonCard.waitForExistence(timeout: 5), "New person should appear in grid on both platforms")
        }
    }
    
    func testTeamCreationAndManagementAcrossPlatforms() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Test team creation workflow that should be consistent across platforms
        if !app.buttons["team.CrossPlatform.Test.Team"].firstMatch.exists {
            let addButton = app.buttons["plus.menu.button"]
            addButton.tap()
            
            let addTeamMenuItem = app.buttons["Add Team"].firstMatch
            XCTAssertTrue(addTeamMenuItem.waitForExistence(timeout: 3), "Add Team should be available on both platforms")
            
            addTeamMenuItem.tap()
            
            let teamNameField = app.textFields["add.team.name.field"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3), "Team creation form should work on both platforms")
            teamNameField.tap()
            teamNameField.typeText("CrossPlatform Test Team")
            
            let descriptionField = app.textFields["Team Description"]
            if descriptionField.exists {
                descriptionField.tap()
                descriptionField.typeText("Testing cross-platform functionality")
            }
            
            let saveButton = app.buttons["add.team.save.button"]
            XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save team should work on both platforms")
            XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled for valid team data")
            
            saveButton.tap()
            
            // Verify team creation worked
            let teamPill = app.otherElements.matching(identifier: "team.pill").firstMatch
            if teamPill.waitForExistence(timeout: 5) {
                XCTAssertFalse(teamPill.label.isEmpty, "Team should have accessible label on both platforms")
            }
        }
    }
    
    func testDataPersistenceAcrossPlatforms() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Create test data
        if !app.buttons["person.Persistence"].firstMatch.exists {
            ensureMinimumDataExists()
            
            // Add a second person to test data persistence
            let addButton = app.buttons["plus.menu.button"]
            addButton.tap()
            
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            addPersonMenuItem.tap()
            
            let firstNameField = app.textFields["First Name"]
            firstNameField.typeText("Persistence")
            
            let lastNameField = app.textFields["Last Name"]
            lastNameField.typeText("Test")
            
            let saveButton = app.buttons["Save"]
            saveButton.tap()
        }
        
        // Verify data exists
        let personCard1 = app.buttons["person.John.Doe"].firstMatch
        let personCard2 = app.buttons["person.Persistence.Test"].firstMatch
        
        XCTAssertTrue(personCard1.exists || personCard2.exists, "At least one person should exist for persistence test")
        
        // Terminate and relaunch app to test persistence
        app.terminate()
        app.launch()
        
        // Verify data persisted across app restart on both platforms
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Grid should load after relaunch on both platforms")
        
        let personCardAfterRelaunch = app.descendants(matching: .any).matching(identifier: "person.card").firstMatch
        XCTAssertTrue(personCardAfterRelaunch.exists, "Person data should persist across app relaunch on both platforms")
    }
    
    func testNavigationPatternsConsistency() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure we have test data
        if !app.buttons["person.Navigation"].firstMatch.exists {
            ensureMinimumDataExists()
        }
        
        // Test navigation patterns that should work consistently across platforms
        let personCard = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card should exist for navigation test on both platforms")
        
        // Test navigation to person profile
        personCard.tap()
        
        let profileView = app.otherElements["person.profile.root"]
        XCTAssertTrue(profileView.waitForExistence(timeout: 5), "Profile navigation should work on both platforms")
        
        // Test profile tab navigation
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 3), "Profile tabs should be available on both platforms")
        XCTAssertFalse(teamsTab.label.isEmpty, "Profile tabs should have accessible labels")
        
        teamsTab.tap()
        
        // Verify tab content loaded
        let teamsContent = app.otherElements["profile.teams.content"]
        XCTAssertTrue(teamsContent.waitForExistence(timeout: 3), "Tab content should load on both platforms")
        
        // Test navigation back
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
            
            let gridView = app.otherElements["team.grid"]
            XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Back navigation should work on both platforms")
        }
    }
    
    func testSettingsAndPreferencesAccessibility() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Test settings access that should work consistently across platforms
        let moreMenuButton = app.buttons["More actions menu"]
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 5), "More actions menu should be available on both platforms")
        
        moreMenuButton.tap()
        
        let settingsButton = app.buttons["Settings"].firstMatch
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 3), "Settings should be accessible on both platforms")
        XCTAssertFalse(settingsButton.label.isEmpty, "Settings button should have accessible label")
        
        settingsButton.tap()
        
        // Test settings view accessibility
        let settingsView = app.otherElements["settings.root"]
        XCTAssertTrue(settingsView.waitForExistence(timeout: 5), "Settings view should load on both platforms")
        
        // Test settings form elements
        let notificationToggle = app.switches["settings.notifications.enabled"].firstMatch
        if notificationToggle.exists {
            XCTAssertFalse(notificationToggle.label.isEmpty, "Settings toggles should have accessible labels")
            
            // Test toggle functionality
            let initialState = notificationToggle.value as? String == "1"
            notificationToggle.tap()
            
            let newState = notificationToggle.value as? String == "1"
            XCTAssertNotEqual(initialState, newState, "Settings toggles should work on both platforms")
        }
        
        // Test back navigation from settings
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
            
            let gridView = app.otherElements["team.grid"]
            XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Settings back navigation should work on both platforms")
        }
    }
    
    func testResponsiveDesignConsistency() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure we have test data for responsive design testing
        if !app.buttons["person.Responsive"].firstMatch.exists {
            ensureMinimumDataExists()
        }
        
        // Test that UI adapts appropriately across different screen contexts
        // This verifies the app's responsive design works consistently
        
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Main grid should be responsive on both platforms")
        
        // Test person card layout and interaction
        let personCard = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person cards should be responsive on both platforms")
        
        // Verify person card has proper accessibility
        XCTAssertFalse(personCard.label.isEmpty, "Person cards should have accessible labels")
        XCTAssertTrue(personCard.isHittable, "Person cards should be interactive")
        
        // Test interaction doesn't break layout
        personCard.tap()
        
        let profileView = app.otherElements["person.profile.root"]
        XCTAssertTrue(profileView.waitForExistence(timeout: 5), "Profile view should maintain responsive layout on both platforms")
        
        // Navigate back to test layout restoration
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
            
            XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Grid layout should restore properly on both platforms")
        }
    }
}
