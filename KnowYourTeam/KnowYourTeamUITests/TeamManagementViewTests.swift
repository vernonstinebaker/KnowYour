import XCTest

class TeamManagementViewTests: KnowYourTeamUITestBase {
    
    var teamNameToDelete: String?

    override func tearDownWithError() throws {
        if let teamName = teamNameToDelete {
            deleteTeam(named: teamName)
        }
        try super.tearDownWithError()
    }
    
    func testCreateAndAddPersonToTeamFromManageTeamsScreen() throws {
        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        teamNameToDelete = teamName
        
        createTeam(name: teamName)
        
        app.navigationBars.buttons["More actions menu"].tap()
        app.buttons["Manage Teams"].tap()
        
        app.buttons.staticTexts[teamName].tap()
        
        app.buttons["management.add.member.button"].tap()
        app.buttons["team.management.add.member.new"].tap()
        
        let personName = createUniqueUser(firstName: "New", lastName: "Person", jobTitle: "QA")
        
        let personRow = app.tables.cells.containing(.staticText, identifier: personName).firstMatch
        XCTAssertTrue(personRow.waitForExistence(timeout: 5))
    }
    
    func testAddExistingPersonToTeamFromManageTeamsScreen() throws {
        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        teamNameToDelete = teamName
        
        createTeam(name: teamName)
        
        let personName = createUniqueUser(firstName: "Existing", lastName: "User", jobTitle: "Explorer")
        
        app.navigationBars.buttons["More actions menu"].tap()
        app.buttons["Manage Teams"].tap()
        
        app.buttons.staticTexts[teamName].tap()
        
        app.buttons["management.add.member.button"].tap()
        app.buttons["team.management.add.member.existing"].tap()
        
        app.tables.cells.staticTexts[personName].tap()
        app.buttons["Done"].tap()
        
        let personRow = app.tables.cells.containing(.staticText, identifier: personName).firstMatch
        XCTAssertTrue(personRow.waitForExistence(timeout: 5))
    }
    
    func testRemovePersonFromTeamFromManageTeamsScreen() throws {
        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        teamNameToDelete = teamName
        
        createTeam(name: teamName)
        
        let personName = createUniqueUser(firstName: "Existing", lastName: "User", jobTitle: "Explorer")
        
        addPersonToTeam(personName: personName, teamName: teamName)
        
        app.navigationBars.buttons["More actions menu"].tap()
        app.buttons["Manage Teams"].tap()
        
        app.buttons.staticTexts[teamName].tap()
        
        let personRow = app.tables.cells.containing(.staticText, identifier: personName).firstMatch
        personRow.swipeLeft()
        app.buttons["Delete"].tap()
        
        let personRowDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: personRow)
        self.wait(for: [personRowDisappeared], timeout: 5, enforceOrder: true)
    }
    
    func testAddPersonToTeamFromMainGrid() throws {
        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        teamNameToDelete = teamName
        
        createTeam(name: teamName)
        
        let personName = createUniqueUser(firstName: "MainGrid", lastName: "User", jobTitle: "Tester")
        
        selectPerson(named: personName)
        
        app.buttons["person.3"].tap()
        
        let teamPill = app.buttons[teamName]
        teamPill.tap()
        
        let personIdentifier = personName.replacingOccurrences(of: " ", with: ".")
        let personCard = app.buttons["person.\(personIdentifier)"]
        XCTAssertTrue(personCard.waitForExistence(timeout: 5))
        personCard.tap()
        
        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: 5), "Teams tab should exist.")
        teamsTab.tap()
        
        let omegaTeamRow = app.staticTexts[teamName]
        XCTAssertTrue(omegaTeamRow.waitForExistence(timeout: 3), "Current team '\(teamName)' should be listed.")
    }
}