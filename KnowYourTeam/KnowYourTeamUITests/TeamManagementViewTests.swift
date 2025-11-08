import XCTest

class TeamManagementViewTests: KnowYourTeamUITestBase {
        
    func testCreateAndAddPersonToTeamFromManageTeamsScreen() throws {
        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        
        createTeam(name: teamName)
        
        navigate(to: .teamManagement)
        
        let _ = selectTeam(named: teamName)
        
        app.buttons["management.add.member.button"].tap()
        app.buttons["team.management.add.member.new"].tap()
        
        // Use the extracted form completion logic
        let personName = fillOutPersonForm(firstName: "New", lastName: "Person", jobTitle: "QA")
        
        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5))
    }
        
    func testCreatePersonStillWorksFromMainGrid() throws {
        // Ensure backward compatibility - createPerson should still work from main grid
        let personName = createPerson(firstName: "BackwardCompat", lastName: "Test", jobTitle: "QA")
        
        // Verify the person was created and exists in the main grid
        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in main grid when created via createPerson")
        
        // Verify the person name contains the expected components
        XCTAssertTrue(personName.contains("BackwardCompat"), "Person name should contain first name")
        XCTAssertTrue(personName.contains("Test"), "Person name should contain last name")
    }
    
    func testAddExistingPersonToTeamFromManageTeamsScreen() throws {
        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        
        createTeam(name: teamName)
        
        let personName = createPerson(firstName: "Existing", lastName: "User", jobTitle: "Explorer")
        
        navigate(to: .teamManagement)
        
        let _ = selectTeam(named: teamName)
        
        app.buttons["team.management.add.member.existing"].tap()
        
        let personButton = app.buttons[personName]
        personButton.tap()
        
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in main grid when created via createPerson")
    }
    
    func testRemovePersonFromTeamFromManageTeamsScreen() throws {

        let teamName = "Omega\(Int(Date().timeIntervalSince1970))"
        
        createTeam(name: teamName)
        
        let personName = createPerson(firstName: "Existing", lastName: "User", jobTitle: "Explorer")
        
        navigate(to: .teamManagement)
        
        let _ = selectTeam(named: teamName)
        
        app.buttons["team.management.add.member.existing"].tap()
        
        let personButton = app.buttons[personName]
        personButton.tap()
        
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in main grid when created via createPerson")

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
        
        let personName = createPerson(firstName: "MainGrid", lastName: "Tester", jobTitle: "QA")
        
        // Enter selection mode
        app.buttons["Enter selection mode"].tap()
        
        // Select the person
        app.buttons[personName].tap()
        
        // Tap the "Add to Team" button in the selection toolbar
        app.buttons["Add selected to team"].tap()
        
        // In the sheet, find the team and tap to assign
        let assignButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH %@", "Assign to team: \(teamName)"))
        XCTAssertTrue(assignButton.waitForExistence(timeout: 5), "Assign to team button should appear in the sheet")
        assignButton.tap()
        
        // Verification: select the team pill and ensure the person is there
        app.buttons[teamName].tap()
        
        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in the team's grid after assignment")
    }
}
