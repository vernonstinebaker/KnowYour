import XCTest

class TeamManagementViewTests: KnowYourTeamUITestBase {
        
    func testCreateAndAddPersonToTeamFromManageTeamsScreen() throws {
        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        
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
        
        createTeam(name: teamName)
        
        let personName = createUniqueUser(firstName: "MainGrid", lastName: "Tester", jobTitle: "QA")
        
        selectPerson(named: personName)
                
        app.buttons["person.3"].tap()
        let assignButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(teamName)"))
        assignButton.tap()
        
        // Tap the team pill to navigate to team management
        let teamPill = app.buttons[teamName]
        teamPill.tap()
        
        // Verify the person is now in the team
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person should appear in the team after assignment")
    }
}
