import XCTest

class KnowYourTeamUITestBase: XCTestCase {
    
    var app: XCUIApplication!
    var personNameToDelete: String?
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITesting"]
        app.launch()
    }
    
    override func tearDownWithError() throws {
        if let personNameToDelete {
            // Navigate back to the main grid view if necessary
            if app.buttons["profile.edit.button"].exists {
                app.navigationBars.buttons.element(boundBy: 0).tap() // General back button
            }
            
            let selectButton = app.buttons["Enter selection mode"]
            if selectButton.waitForExistence(timeout: 5) {
                selectButton.tap()
                
                let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personNameToDelete)).firstMatch
                if personCard.waitForExistence(timeout: 5) {
                    personCard.tap()
                    
                    let deleteButton = app.buttons["Delete selected people"]
                    if deleteButton.waitForExistence(timeout: 5) {
                        deleteButton.tap()
                        
                        let confirmDeleteButton = app.alerts["Delete Selected People"].buttons["Delete"]
                        if confirmDeleteButton.waitForExistence(timeout: 5) {
                            confirmDeleteButton.tap()
                        }
                    }
                }
            }
        }
        try super.tearDownWithError()
    }
    
    func createUniqueUser(firstName: String, lastName: String, jobTitle: String) -> String {
        let fullName = "\(firstName) \(lastName)"
        personNameToDelete = fullName
        
        let floatingAddButton = app.buttons["add.person.button"]

        if floatingAddButton.waitForExistence(timeout: 5) {
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist when data is present")
            floatingAddButton.tap()
            
            Thread.sleep(forTimeInterval: 1) // Allow time for menu to appear
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
            addPersonMenuItem.tap()
        } else {
            let emptyStateAddButton = app.buttons["empty.state.add.member.button"]
            emptyStateAddButton.tap()
        }
        
        let firstNameField = app.textFields["First Name"]
        firstNameField.tap()
        firstNameField.typeText(firstName)
        
        let lastNameField = app.textFields["Last Name"]
        lastNameField.tap()
        lastNameField.typeText(lastName)
        
        let jobTitleTextField = app.textFields["Job Title"]
        XCTAssertTrue(jobTitleTextField.waitForExistence(timeout: 3))
        jobTitleTextField.tap()
        jobTitleTextField.typeText(jobTitle)
        
        app.buttons["Save"].tap()
        
        return fullName
    }
    
    /// Helper method to ensure minimum data exists for tests
    func ensureMinimumDataExists() {
        // Check if we need to add a team first
        let addTeamButton = app.buttons["empty.state.add.team.button"]
        if addTeamButton.waitForExistence(timeout: 5) {
            // App is in empty state, add a team
            addTeamButton.tap()

            let addTeamNavigationBar = app.navigationBars["Add Team"]
            XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 3), "Add Team sheet should appear")

            let teamNameField = app.textFields["Team Name"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3), "Team Name field should exist")
            teamNameField.tap()
            teamNameField.typeText("Test Team")

            let saveTeamButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 3), "Save button should exist")
            saveTeamButton.tap()

            XCTAssertFalse(addTeamNavigationBar.exists, "Add Team sheet should dismiss")
        }
    }
    
    // MARK: - Team Management Helper Methods
    
    func createTeam(name: String) {
        let addButton = app.buttons["add.person.button"]
        addButton.tap()
        
        let addTeamMenuItem = app.buttons["Add Team"].firstMatch
        addTeamMenuItem.tap()
        
        let teamNameField = app.textFields["Team Name"]
        teamNameField.tap()
        teamNameField.typeText(name)
        
        let saveButton = app.buttons["Save"].firstMatch
        saveButton.tap()
    }
    
    func deleteTeam(named teamName: String) {
        app.navigationBars.buttons["More actions menu"].tap()
        app.buttons["Manage Teams"].tap()
        
        let teamElement = app.buttons[teamName]
        if teamElement.waitForExistence(timeout: 3) {
            teamElement.tap()
            
            // Look for delete button (implementation depends on UI)
            let deleteButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'delete' OR label CONTAINS[c] 'remove'")).firstMatch
            if deleteButton.exists {
                deleteButton.tap()
            }
        }
    }
    
    func addPersonToTeam(personName: String, teamName: String) {
        app.navigationBars.buttons["More actions menu"].tap()
        app.buttons["Manage Teams"].tap()
        
        let teamElement = app.buttons[teamName]
        if teamElement.waitForExistence(timeout: 3) {
            teamElement.tap()
            
            let addMemberButton = app.buttons["management.add.member.button"]
            if addMemberButton.waitForExistence(timeout: 3) {
                addMemberButton.tap()
                
                let addExistingButton = app.buttons["team.management.add.member.existing"]
                if addExistingButton.waitForExistence(timeout: 3) {
                    addExistingButton.tap()
                    
                    let personCell = app.tables.cells.staticTexts[personName]
                    if personCell.waitForExistence(timeout: 3) {
                        personCell.tap()
                        
                        let doneButton = app.buttons["Done"]
                        if doneButton.waitForExistence(timeout: 3) {
                            doneButton.tap()
                        }
                    }
                }
            }
        }
    }
    
    func selectPerson(named personName: String) {
        let selectButton = app.buttons["Enter selection mode"]
        if selectButton.waitForExistence(timeout: 5) {
            selectButton.tap()
            
            let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
            if personCard.waitForExistence(timeout: 5) {
                personCard.tap()
            }
        }
    }
    
    // MARK: - Navigation Helper Methods
    
    func navigateBackToGrid() {
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
        }
        
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Should return to main grid")
    }
    
    func addTestTeam(name: String) {
        let addButton = app.buttons["add.person.button"]
        addButton.tap()
        
        let addTeamMenuItem = app.buttons["Add Team"].firstMatch
        if addTeamMenuItem.waitForExistence(timeout: 3) {
            addTeamMenuItem.tap()
            
            let teamNameField = app.textFields["Team Name"]
            if teamNameField.waitForExistence(timeout: 3) {
                teamNameField.tap()
                teamNameField.typeText(name)
                
                let saveButton = app.buttons["Save"]
                if saveButton.waitForExistence(timeout: 3) {
                    saveButton.tap()
                }
            }
        }
    }
}

extension XCUIElement {
    func clearAndEnterText(text: String) {
        guard let stringValue = self.value as? String else {
            XCTFail("Tried to clear and enter text into a non-string value")
            return
        }

        self.tap()
        
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
        
        self.typeText(text)
    }
}