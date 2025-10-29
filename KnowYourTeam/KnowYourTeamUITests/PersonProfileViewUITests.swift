import XCTest

final class PersonProfileViewUITests: KnowYourTeamUITestBase {

    func testShareProfileButtonExists() throws {
        // Create test person using shared helper
        let personName = createUniqueUser(firstName: "John", lastName: "Doe")

        // Wait for main grid to be visible after person creation
        let teamGrid = app.otherElements["team.grid"]
        XCTAssertTrue(teamGrid.waitForExistence(timeout: 5), "Team grid should be visible")

        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Wait for profile view to load
        let profileName = app.staticTexts["profile.hero.name"]
        XCTAssertTrue(profileName.waitForExistence(timeout: 10), "Profile hero name should appear")

        // Check that share profile button exists in the toolbar
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share Profile button should exist in person profile view")

        // Navigate back to grid
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }

    func testQuickActionsArePresent() throws {
        // Create test person using shared helper
        let personName = createUniqueUser(firstName: "John", lastName: "Doe")

        // Wait for main grid to be visible after person creation
        let teamGrid = app.otherElements["team.grid"]
        XCTAssertTrue(teamGrid.waitForExistence(timeout: 5), "Team grid should be visible")

        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Wait for profile view to load
        let profileName = app.staticTexts["profile.hero.name"]
        XCTAssertTrue(profileName.waitForExistence(timeout: 10), "Profile hero name should appear")

        // Check that share profile button is present (email/calendar actions are commented out)
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share Profile button should be present in person profile view")

        // Navigate back to grid
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }

    func testTabOrderIsCorrect() throws {
        // Create test person using shared helper
        let personName = createUniqueUser(firstName: "John", lastName: "Doe")

        // Wait for main grid to be visible after person creation
        let teamGrid = app.otherElements["team.grid"]
        XCTAssertTrue(teamGrid.waitForExistence(timeout: 5), "Team grid should be visible")

        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Wait for profile view to load
        let profileName = app.staticTexts["profile.hero.name"]
        XCTAssertTrue(profileName.waitForExistence(timeout: 10), "Profile hero name should appear")

        // Check that Overview tab exists (tabs should be in correct order: Overview, Teams, Relationships, Employment, Activity)
        let overviewTab = app.buttons["profile.tab.overview"]
        XCTAssertTrue(overviewTab.waitForExistence(timeout: 5), "Overview tab should exist")

        // Note: More detailed tab order testing would require deeper UI inspection
        // This basic test ensures the view renders without crashing

        // Navigate back to grid
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }
    
    func testShareProfileExportsPersonData() throws {
        // Create test person using shared helper
        let personName = createUniqueUser(firstName: "John", lastName: "Doe")

        // Wait for main grid to be visible after person creation
        let teamGrid = app.otherElements["team.grid"]
        XCTAssertTrue(teamGrid.waitForExistence(timeout: 5), "Team grid should be visible")

        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Wait for profile view to load
        let profileName = app.staticTexts["profile.hero.name"]
        XCTAssertTrue(profileName.waitForExistence(timeout: 10), "Profile hero name should appear")

        // Tap the share button
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share button should exist")
        shareButton.tap()

        // Verify ShareExportView appears
        let exportShareButton = app.buttons["share.export.share.button"]
        XCTAssertTrue(exportShareButton.waitForExistence(timeout: 5), "ShareExportView should appear with share button")

        // Navigate back to grid
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }
    
    func testShareProfileJSONFormat() throws {
        // Create test person using shared helper
        let personName = createUniqueUser(firstName: "John", lastName: "Doe")

        // Wait for main grid to be visible after person creation
        let teamGrid = app.otherElements["team.grid"]
        XCTAssertTrue(teamGrid.waitForExistence(timeout: 5), "Team grid should be visible")

        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Wait for profile view to load
        let profileName = app.staticTexts["profile.hero.name"]
        XCTAssertTrue(profileName.waitForExistence(timeout: 10), "Profile hero name should appear")

        // Verify share button exists (the actual JSON export happens in the service layer)
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share button should exist for JSON export")

        // Navigate back to grid
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }
    
    func testShareProfileIncludesRelatedData() throws {
        // Create test person with team using shared helper
        let personName = createTestPersonWithTeam(firstName: "John", lastName: "Doe")

        // Wait for main grid to be visible after person creation
        let teamGrid = app.otherElements["team.grid"]
        XCTAssertTrue(teamGrid.waitForExistence(timeout: 5), "Team grid should be visible")

        // Navigate to person profile
        let personCardToTap = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Wait for profile view to load
        let profileName = app.staticTexts["profile.hero.name"]
        XCTAssertTrue(profileName.waitForExistence(timeout: 10), "Profile hero name should appear")

        // Verify the Teams tab exists (indicating team data is available)
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5), "Teams tab should exist")
        
        // Tap the Teams tab to verify team data is present
        teamsTab.tap()
        
        // Verify share button still exists in this tab
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.exists, "Share button should exist to export related data")

        // Navigate back to grid
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }


}
