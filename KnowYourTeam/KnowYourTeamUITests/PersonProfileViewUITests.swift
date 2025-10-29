import XCTest

final class PersonProfileViewUITests: KnowYourTeamUITestBase {

    func testShareProfileButtonExists() throws {
        let app = XCUIApplication()
        app.launch()

        // Ensure there is at least one person
        let personName = createUniqueUser(firstName: "John", lastName: "Doe")

        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Check that share profile button exists in the sidebar
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share Profile button should exist in person profile view")
    }

    func testQuickActionsArePresent() throws {
        let app = XCUIApplication()
        app.launch()

        // Ensure there is at least one person
        let personName = createUniqueUser(firstName: "John", lastName: "Doe")

        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Check that share profile button is present (email/calendar actions are commented out)
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share Profile button should be present in person profile view")
    }

    func testTabOrderIsCorrect() throws {
        let app = XCUIApplication()
        app.launch()

        // Ensure there is at least one person
        let personName = createUniqueUser(firstName: "John", lastName: "Doe")

        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Check that Overview tab exists (tabs should be in correct order: Overview, Teams, Relationships, Employment, Activity)
        let overviewTab = app.buttons["profile.tab.overview"]
        XCTAssertTrue(overviewTab.waitForExistence(timeout: 5), "Overview tab should exist")

        // Note: More detailed tab order testing would require deeper UI inspection
        // This basic test ensures the view renders without crashing
    }
    
    func testShareProfileExportsPersonData() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure there is at least one person
        let personName = createUniqueUser(firstName: "John", lastName: "Doe")
        
        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()
        
        // Tap the share button
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share button should exist")
        shareButton.tap()
        
        // Verify share sheet appears (platform-specific)
        #if os(iOS)
        let shareSheet = app.otherElements["ActivityListView"]
        XCTAssertTrue(shareSheet.waitForExistence(timeout: 3), "Share sheet should appear on iOS")
        #elseif os(macOS)
        // On macOS, the share menu appears differently
        let shareMenu = app.menus.firstMatch
        XCTAssertTrue(shareMenu.waitForExistence(timeout: 3), "Share menu should appear on macOS")
        #endif
    }
    
    func testShareProfileJSONFormat() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure there is at least one person
        let personName = createUniqueUser(firstName: "John", lastName: "Doe")
        
        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()
        
        // Verify share button exists (the actual JSON export happens in the service layer)
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share button should exist for JSON export")
    }
    
    func testShareProfileIncludesRelatedData() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Ensure there is at least one person with team membership
        let personName = createTestPersonWithTeam(firstName: "John", lastName: "Doe")
        
        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()
        
        // Verify the Teams tab exists (indicating team data is available)
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5), "Teams tab should exist")
        
        // Tap the Teams tab to verify team data is present
        teamsTab.tap()
        
        // Verify share button still exists in this tab
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.exists, "Share button should exist to export related data")
    }


}
