import XCTest

final class ContentViewTests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    func testContentViewLoads() throws {
        // Test that the main content view loads successfully
        // The app should show either the empty state or the main content
        let emptyStateButton = app.buttons["empty.state.add.team.button"]
        let floatingAddButton = app.buttons["add.person.button"]
        
        // Either empty state or main content should be visible
        let contentExists = emptyStateButton.waitForExistence(timeout: 5) || floatingAddButton.waitForExistence(timeout: 5)
        XCTAssertTrue(contentExists, "ContentView should load and show either empty state or main content")
    }
    
    func testAddPersonNotificationOpensSheet() throws {
        // Ensure we have at least one team
        let floatingAddButton = app.buttons["add.person.button"]
        if !floatingAddButton.waitForExistence(timeout: 5) {
            // Add a team first
            let addTeamButton = app.buttons["empty.state.add.team.button"]
            XCTAssertTrue(addTeamButton.waitForExistence(timeout: 10))
            addTeamButton.tap()
            
            let teamNameField = app.textFields["Team Name"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3))
            teamNameField.tap()
            teamNameField.typeText("Test Team")
            
            let saveButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveButton.waitForExistence(timeout: 3))
            saveButton.tap()
            
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5))
        }
        
        // Tap the add button to open the menu
        floatingAddButton.tap()
        
        // Verify the Add Person menu item appears
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()
        
        // Verify the Add Person sheet opens
        let addPersonNavigationBar = app.navigationBars["Add Team Member"]
        XCTAssertTrue(addPersonNavigationBar.waitForExistence(timeout: 3), "Add Person sheet should open")
        
        // Close the sheet
        let cancelButton = app.buttons["Cancel"].firstMatch
        if cancelButton.exists {
            cancelButton.tap()
        }
    }
    
    func testAddTeamNotificationOpensSheet() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Check if we're in empty state
        let emptyStateButton = app.buttons["empty.state.add.team.button"]
        let floatingAddButton = app.buttons["add.person.button"]
        
        if emptyStateButton.waitForExistence(timeout: 5) {
            // In empty state, tap the add team button
            emptyStateButton.tap()
        } else if floatingAddButton.waitForExistence(timeout: 5) {
            // In main content, use the floating button
            floatingAddButton.tap()
            let addTeamMenuItem = app.buttons["Add Team"].firstMatch
            XCTAssertTrue(addTeamMenuItem.waitForExistence(timeout: 3))
            addTeamMenuItem.tap()
        } else {
            XCTFail("Could not find a way to add a team")
        }
        
        // Verify the Add Team sheet opens
        let addTeamNavigationBar = app.navigationBars["Add Team"]
        XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 3), "Add Team sheet should open")
        
        // Close the sheet
        let cancelButton = app.buttons["Cancel"].firstMatch
        if cancelButton.exists {
            cancelButton.tap()
        }
    }
    
    func testProfileNavigationViaPersonCard() throws {
        // Ensure we have at least one person
        let floatingAddButton = app.buttons["add.person.button"]
        if !floatingAddButton.waitForExistence(timeout: 5) {
            // Add a team and person first
            let addTeamButton = app.buttons["empty.state.add.team.button"]
            XCTAssertTrue(addTeamButton.waitForExistence(timeout: 10))
            addTeamButton.tap()
            
            let teamNameField = app.textFields["Team Name"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3))
            teamNameField.tap()
            teamNameField.typeText("Test Team")
            
            let saveButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveButton.waitForExistence(timeout: 3))
            saveButton.tap()
            
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5))
        }
        
        // Look for any person card
        let personCards = app.buttons.matching(identifier: "person.card")
        if personCards.count == 0 {
            // Add a person
            floatingAddButton.tap()
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3))
            addPersonMenuItem.tap()
            
            let firstNameField = app.textFields["First Name"]
            XCTAssertTrue(firstNameField.waitForExistence(timeout: 3))
            firstNameField.tap()
            firstNameField.typeText("Test")
            
            let lastNameField = app.textFields["Last Name"]
            lastNameField.tap()
            lastNameField.typeText("User")
            
            let savePersonButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(savePersonButton.waitForExistence(timeout: 3))
            savePersonButton.tap()
        }
        
        // Wait for person cards to appear
        XCTAssertTrue(personCards.firstMatch.waitForExistence(timeout: 5), "At least one person card should exist")
        
        // Tap on the first person card
        personCards.firstMatch.tap()
        
        // Verify the person profile view opens
        // This could be a sheet or navigation depending on platform
        let profileView = app.otherElements["person.profile.view"]
        let profileNavigationBar = app.navigationBars.containing(NSPredicate(format: "identifier CONTAINS 'profile'")).firstMatch
        
        let profileOpened = profileView.waitForExistence(timeout: 3) || profileNavigationBar.waitForExistence(timeout: 3)
        XCTAssertTrue(profileOpened, "Person profile should open when tapping person card")
    }
}
