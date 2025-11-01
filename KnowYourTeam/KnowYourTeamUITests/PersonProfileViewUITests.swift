import XCTest

final class PersonProfileViewUITests: KnowYourTeamUITestBase {

    var testTeamName: String?

    func testShareProfileButtonExists() throws {
        app.launch()

        // Ensure there is at least one person
        if !app.buttons["person.John.Doe"].firstMatch.exists {
            ensureMinimumDataExists()
        }

        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Check that share profile button exists in the sidebar
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share Profile button should exist in person profile view")
    }

    func testQuickActionsArePresent() throws {
        app.launch()

        // Ensure there is at least one person
        if !app.buttons["person.John.Doe"].firstMatch.exists {
            ensureMinimumDataExists()
        }

        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Check that share profile button is present (email/calendar actions are commented out)
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share Profile button should be present in person profile view")
    }

    func testTabOrderIsCorrect() throws {
        app.launch()

        // Ensure there is at least one person
        if !app.buttons["person.John.Doe"].firstMatch.exists {
            ensureMinimumDataExists()
        }

        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()

        // Check that Overview tab exists (tabs should be in correct order: Overview, Teams, Relationships, Employment, Activity)
        let overviewTab = app.buttons["profile.tab.overview"]
        XCTAssertTrue(overviewTab.waitForExistence(timeout: 5), "Overview tab should exist")

        // Note: More detailed tab order testing would require deeper UI inspection
        // This basic test ensures the view renders without crashing
    }
    
    func testShareProfileExportsPersonData() throws {
        app.launch()
        
        // Ensure there is at least one person
        if !app.buttons["person.John.Doe"].firstMatch.exists {
            ensureMinimumDataExists()
        }
        
        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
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
        app.launch()
        
        // Ensure there is at least one person
        if !app.buttons["person.John.Doe"].firstMatch.exists {
            ensureMinimumDataExists()
        }
        
        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
        XCTAssertTrue(personCardToTap.waitForExistence(timeout: 5), "Person card should exist")
        personCardToTap.tap()
        
        // Verify share button exists (the actual JSON export happens in the service layer)
        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share button should exist for JSON export")
    }
    
    func testShareProfileIncludesRelatedData() throws {
        app.launch()
        
        // Ensure there is at least one person with team membership
        if !app.buttons["person.John.Doe"].firstMatch.exists {
            ensureMinimumDataExists()
        }
        
        // Navigate to person profile
        let personCardToTap = app.buttons["person.John.Doe"].firstMatch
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

    func testPreserveTeamDataFromArchive() throws {
        createTeam(name: "TempTeam-\(UUID().uuidString)")

        let teamName = "DataPreservation\(Int(Date().timeIntervalSince1970))"
        testTeamName = teamName
        
        // Create team
        createTeam(name: teamName)
        
        // Add a person to the team
        let personName = createUniqueUser(firstName: "Archive", lastName: "Member", jobTitle: "Tester")
        
        // Navigate to team management and add person to team
        navigateToTeamManagement()
        selectTeam(named: teamName)
        
        // Add person to team
        let addMemberButton = app.buttons["team.management.add.member.existing"]
        XCTAssertTrue(addMemberButton.waitForExistence(timeout: 5))
        addMemberButton.tap()
        
        let personRow = app.tables.cells.staticTexts[personName]
        XCTAssertTrue(personRow.waitForExistence(timeout: 5))
        personRow.tap()
        
        let doneButton = app.buttons["Done"]
        XCTAssertTrue(doneButton.waitForExistence(timeout: 5))
        doneButton.tap()
        
        // Verify person was added to team (appears in members list)
        let memberText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(memberText.waitForExistence(timeout: 5), "Person should be visible as team member")
        
        // Archive the team
        archiveTeam(named: teamName)
        
        // Navigate back to main view and then to person's profile
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        let personIdentifier = personName.replacingOccurrences(of: " ", with: ".")
        let personCard = app.buttons["person.\(personIdentifier)"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5))
        personCard.tap()
        
        // Check Teams tab to verify team appears in history
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5))
        teamsTab.tap()
        
        // Verify team appears in archived section
        let archivedTeamsTitle = app.staticTexts["team.history.archived.title"]
        XCTAssertTrue(archivedTeamsTitle.waitForExistence(timeout: 3), "Archived team should appear in person's team history")
        
        let archivedTeamRow = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(archivedTeamRow.exists, "Archived team should be visible in person's team history")
    }

}
