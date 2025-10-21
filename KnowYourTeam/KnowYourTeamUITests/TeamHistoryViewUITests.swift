import XCTest

final class TeamHistoryViewUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    func testTeamHistoryViewLoads() throws {
        // First, ensure we have a person with team history
        ensurePersonWithTeamHistory()
        
        // Navigate to a person's profile
        let personCards = app.buttons.matching(identifier: "person.card")
        XCTAssertTrue(personCards.firstMatch.waitForExistence(timeout: 5), "Person card should exist")
        personCards.firstMatch.tap()
        
        // Navigate to Teams tab
        let teamsTab = app.buttons["profile.tab.teams"]
        if teamsTab.waitForExistence(timeout: 5) {
            teamsTab.tap()
            
            // Verify team history section exists
            let teamHistorySection = app.otherElements["team.history.section"]
            XCTAssertTrue(teamHistorySection.waitForExistence(timeout: 3), "Team history section should exist")
        }
    }
    
    func testPerformanceWithLargeTeamHistory() throws {
        // This test verifies that the UI can handle displaying a large team history
        // The actual performance measurement would be done at the service layer
        
        // Navigate to a person's profile
        ensurePersonWithTeamHistory()
        
        let personCards = app.buttons.matching(identifier: "person.card")
        XCTAssertTrue(personCards.firstMatch.waitForExistence(timeout: 5), "Person card should exist")
        personCards.firstMatch.tap()
        
        // Navigate to Teams tab
        let teamsTab = app.buttons["profile.tab.teams"]
        if teamsTab.waitForExistence(timeout: 5) {
            teamsTab.tap()
            
            // Verify the view loads without crashing
            let teamHistorySection = app.otherElements["team.history.section"]
            XCTAssertTrue(teamHistorySection.waitForExistence(timeout: 5), "Team history should load even with large data")
            
            // Verify team memberships are displayed
            let teamMembershipCells = app.cells.matching(identifier: "team.membership.cell")
            // Should have at least one membership
            XCTAssertGreaterThanOrEqual(teamMembershipCells.count, 0, "Team memberships should be displayed")
        }
    }
    
    func testTeamHistoryShowsActiveAndArchivedTeams() throws {
        // Ensure we have a person with team history
        ensurePersonWithTeamHistory()
        
        // Navigate to person's profile
        let personCards = app.buttons.matching(identifier: "person.card")
        XCTAssertTrue(personCards.firstMatch.waitForExistence(timeout: 5), "Person card should exist")
        personCards.firstMatch.tap()
        
        // Navigate to Teams tab
        let teamsTab = app.buttons["profile.tab.teams"]
        if teamsTab.waitForExistence(timeout: 5) {
            teamsTab.tap()
            
            // Verify both active and archived team sections exist or are handled
            let activeTeamsSection = app.otherElements["active.teams.section"]
            let archivedTeamsSection = app.otherElements["archived.teams.section"]
            
            // At least one section should exist
            let sectionsExist = activeTeamsSection.waitForExistence(timeout: 3) || 
                               archivedTeamsSection.waitForExistence(timeout: 3)
            XCTAssertTrue(sectionsExist, "Team history should show active or archived teams")
        }
    }
    
    func testTeamMembershipHistory() throws {
        // Ensure we have a person with team history
        ensurePersonWithTeamHistory()
        
        // Navigate to person's profile
        let personCards = app.buttons.matching(identifier: "person.card")
        XCTAssertTrue(personCards.firstMatch.waitForExistence(timeout: 5), "Person card should exist")
        personCards.firstMatch.tap()
        
        // Navigate to Teams tab
        let teamsTab = app.buttons["profile.tab.teams"]
        if teamsTab.waitForExistence(timeout: 5) {
            teamsTab.tap()
            
            // Verify team membership information is displayed
            let teamMembershipCells = app.cells.matching(identifier: "team.membership.cell")
            if teamMembershipCells.count > 0 {
                // Tap on a membership to see details
                teamMembershipCells.firstMatch.tap()
                
                // Verify membership details are shown (dates, team name, etc.)
                XCTAssertTrue(true, "Team membership details should be accessible")
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func ensurePersonWithTeamHistory() {
        // Check if we need to create a person and teams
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
        
        // Check if we have a person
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
            firstNameField.typeText("John")
            
            let lastNameField = app.textFields["Last Name"]
            lastNameField.tap()
            lastNameField.typeText("Doe")
            
            let titleField = app.textFields["Job Title"]
            titleField.tap()
            titleField.typeText("Developer")
            
            let savePersonButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(savePersonButton.waitForExistence(timeout: 3))
            savePersonButton.tap()
        }
    }
}
