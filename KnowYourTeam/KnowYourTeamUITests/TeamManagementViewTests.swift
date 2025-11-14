import XCTest

class TeamManagementViewTests: KnowYourTeamUITestBase {

    func testCreateAndAddPersonToTeamFromManageTeamsScreen() throws {
        let teamName = createUniqueTestTeam()
        navigate(to: .teamManagement)

        _ = selectTeam(named: teamName)
        
        app.buttons["management.add.member.button"].tap()
        let personName = fillOutPersonForm(firstName: "New", lastName: "Person", jobTitle: "QA")

        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5))
    }

    func testCreatePersonStillWorksFromMainGrid() throws {
        let personName = createUniqueTestPerson()

        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in main grid when created via createPerson")
    }

    func testAddExistingPersonToTeamFromManageTeamsScreen() throws {
        let teamName = createUniqueTestTeam()
        let personName = createUniqueTestPerson()
        
        navigate(to: .teamManagement)
        
        _ = selectTeam(named: teamName)
        
        app.buttons["team.management.add.member.existing"].tap()
        
        let personButton = app.buttons[personName]
        personButton.tap()

        let cancelButton = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 5), "Cancel button should be available on select screen")
        cancelButton.tap()
        
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in main grid when created via createPerson")
    }
    

    func testRemovePersonFromTeamFromManageTeamsScreen() throws {
        let teamName = createUniqueTestTeam()
        let personName = createUniqueTestPerson()

        navigate(to: .teamManagement)
        
        _ = selectTeam(named: teamName)

        app.buttons["team.management.add.member.existing"].tap()

        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in main grid when created via createPerson")
        personButton.tap()
        
        let cancleButton = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(cancleButton.waitForExistence(timeout: 5), "Cancle button should be available on select screen")
        cancleButton.tap()
        
        app.buttons["team.management.select.toggle"].tap()
        
        personButton.tap()
        
        app.buttons["team.management.remove.selected"].tap()

        app.buttons["Remove"].tap()

        let personRowDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: personButton)
        self.wait(for: [personRowDisappeared], timeout: 5, enforceOrder: true)
    }

    func testAddPersonToTeamFromMainGrid() throws {
        let _ = createUniqueTestTeam()
        let personName = createUniqueTestPerson()

        app.buttons["Enter selection mode"].tap()
        app.buttons[personName].tap()
        
        app.buttons["person.3"].tap()
        
        let teamButton = app.buttons.element(matching: NSPredicate(format: "label BEGINSWITH[c] %@", "Assign to Team:")).firstMatch
        XCTAssertTrue(teamButton.waitForExistence(timeout: 5), "Assign to Team button should be available on select screen")
        teamButton.tap()

        let personButton = app.buttons[personName]
        XCTAssertTrue(personButton.waitForExistence(timeout: 5), "Person should appear in the team's grid after assignment")
    }
}
