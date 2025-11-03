import XCTest

class TeamManagementViewTests: KnowYourTeamUITestBase {
        
    func testCreateAndAddPersonToTeamFromManageTeamsScreen() throws {
        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        
        createTeam(name: teamName)
        
        navigateToTeamManagement()
        
        let _ = selectTeam(named: teamName)
        
        app.buttons["management.add.member.button"].tap()
        app.buttons["team.management.add.member.new"].tap()
        
        // Use the extracted form completion logic
        let personName = completePersonForm(firstName: "New", lastName: "Person", jobTitle: "QA")
        
        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5))
    }
        
    func testCreateUniqueUserStillWorksFromMainGrid() throws {
        // Ensure backward compatibility - createUniqueUser should still work from main grid
        let personName = createUniqueUser(firstName: "BackwardCompat", lastName: "Test", jobTitle: "QA")
        
        // Verify the person was created and exists in the main grid
        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in main grid when created via createUniqueUser")
        
        // Verify the person name contains the expected components
        XCTAssertTrue(personName.contains("BackwardCompat"), "Person name should contain first name")
        XCTAssertTrue(personName.contains("Test"), "Person name should contain last name")
    }
    
    func testAddExistingPersonToTeamFromManageTeamsScreen() throws {
        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        
        createTeam(name: teamName)
        
        let personName = createUniqueUser(firstName: "Existing", lastName: "User", jobTitle: "Explorer")
        
        navigateToTeamManagement()
        
        let _ = selectTeam(named: teamName)
        
        app.buttons["team.management.add.member.existing"].tap()
        
        let personButton = app.buttons[personName]
        personButton.tap()
        
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in main grid when created via createUniqueUser")
    }
    
    func testRemovePersonFromTeamFromManageTeamsScreen() throws {

        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        
        createTeam(name: teamName)
        
        let personName = createUniqueUser(firstName: "Existing", lastName: "User", jobTitle: "Explorer")
        
        navigateToTeamManagement()
        
        let _ = selectTeam(named: teamName)
        
        app.buttons["team.management.add.member.existing"].tap()
        
        let personButton = app.buttons[personName]
        personButton.tap()
        
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in main grid when created via createUniqueUser")

        app.buttons["team.management.select.toggle"].tap()
        
        personButton.tap()
        
        app.buttons["team.management.remove.selected"].tap()
        
        print(app.debugDescription)
        
        app.buttons["Remove"].tap()
        
        let personRowDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: personButton)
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
        
        let teamPill = app.buttons[teamName]
        teamPill.tap()
        
        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in the team after assignment")
    }
}
