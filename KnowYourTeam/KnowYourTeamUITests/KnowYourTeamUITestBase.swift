import XCTest

class KnowYourTeamUITestBase: XCTestCase {
    
    var app: XCUIApplication!
    var personNameToDelete: String?
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITesting", "-inMemory"]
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
    
    func createPerson(firstName: String, lastName: String, jobTitle: String) -> String {
        let fullName = "\(firstName) \(lastName)"
        personNameToDelete = fullName
        
        // Handle navigation to Add Person form
        let floatingAddButton = app.buttons["plus.menu.button"]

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
        
        // Use the extracted form completion logic
        return fillOutPersonForm(firstName: firstName, lastName: lastName, jobTitle: jobTitle)
    }
    
    /// Helper method to complete a person form when already in the Add Person view
    /// This method assumes the Add Person form is already displayed and navigable
    func fillOutPersonForm(firstName: String, lastName: String, jobTitle: String) -> String {
        let fullName = "\(firstName) \(lastName)"
        personNameToDelete = fullName
        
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
    func seedMinimumPeople() {
        // Check if we need to add a team first
        let addTeamButton = app.buttons["empty.state.add.team.button"]
        if addTeamButton.waitForExistence(timeout: 5) {
            // App is in empty state, add a team
            addTeamButton.tap()

            let addTeamNavigationBar = app.navigationBars["Add Team"]
            XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 3), "Add Team sheet should appear")

            let teamNameField = app.textFields["add.team.name.field"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3), "Team Name field should exist")
            teamNameField.tap()
            teamNameField.typeText("Test Team")

            let saveTeamButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 3), "Save button should exist")
            saveTeamButton.tap()

            XCTAssertFalse(addTeamNavigationBar.exists, "Add Team sheet should dismiss")
        }
        
        // Ensure a person named John Doe exists
        let johnDoeCard = app.buttons["person.John.Doe"]
        if !johnDoeCard.waitForExistence(timeout: 5) {
            _ = createPerson(firstName: "John", lastName: "Doe", jobTitle: "Software Engineer")
        }
    }
    
    // MARK: - Team Management Helper Methods
    
    func createTeam(name: String) {
        let floatingAddButton = app.buttons["plus.menu.button"]

        if floatingAddButton.waitForExistence(timeout: 5) {
            // When data exists, use the floating add button menu
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist when data is present")
            floatingAddButton.tap()
            
            Thread.sleep(forTimeInterval: 1) // Allow time for menu to appear
            let addTeamMenuItem = app.buttons["Add Team"].firstMatch
            XCTAssertTrue(addTeamMenuItem.waitForExistence(timeout: 3), "Add Team menu item should appear")
            addTeamMenuItem.tap()
        } else {
            // When no data exists, use the empty state add team button
            let emptyStateAddTeamButton = app.buttons["empty.state.add.team.button"]
            emptyStateAddTeamButton.tap()
        }
        
        let teamNameField = app.textFields["add.team.name.field"]
        teamNameField.tap()
        teamNameField.typeText(name)
        
        let saveButton = app.buttons["add.team.save.button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Save button should exist")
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
        let maxIterations = 5
        var iterations = 0
        let startTime = Date()
        let timeout: TimeInterval = 15.0
        
        while iterations < maxIterations && Date().timeIntervalSince(startTime) < timeout {
            let backButton = app.navigationBars.buttons.firstMatch
            if backButton.exists {
                backButton.tap()
                
                // Wait briefly for navigation to settle
                Thread.sleep(forTimeInterval: 1)
                
                // Check if we've reached the main grid
                if app.otherElements["team.grid"].waitForExistence(timeout: 2) {
                    return  // Success
                }
            } else {
                break  // No back button available
            }
            iterations += 1
        }
        
        // If we exit the loop without success, fail the test
        XCTFail("Failed to navigate back to TeamGridView within \(timeout) seconds after \(iterations) attempts")
    }
        
    func addTestTeam(name: String) {
        openAddTeamSheet()
        let addTeamMenuItem = app.buttons["Add Team"].firstMatch
        if addTeamMenuItem.waitForExistence(timeout: 3) {
            addTeamMenuItem.tap()
        
            let teamNameField = app.textFields["add.team.name.field"]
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

    /// Waits for a UI element to disappear from the screen.
    ///
    /// This is useful for avoiding race conditions when waiting for dismissal animations to complete.
    ///
    /// - Parameters:
    ///   - element: The `XCUIElement` to wait for.
    ///   - timeout: The maximum time to wait.
    ///   - file: The file where the expectation is being checked.
    ///   - line: The line number where the expectation is being checked.
    func waitForDisappearance(_ element: XCUIElement, timeout: TimeInterval = 5, file: StaticString = #file, line: UInt = #line) {
        let predicate = NSPredicate(format: "exists == false")
        let exp = expectation(for: predicate, evaluatedWith: element)
        let result = XCTWaiter.wait(for: [exp], timeout: timeout)
        XCTAssertEqual(result, .completed, "Element did not disappear in time", file: file, line: line)
    }

    // MARK: - Team Flow Helpers

    /// Opens the Add Team sheet from known team-related entry points.
    ///
    /// This helper will first check for the empty state button and tap it if available.
    /// If not, it will fall back to using the floating action button.
    ///
    func openAddTeamSheet() {
        // 1) Use empty-state Add Team button when no teams exist
        let emptyStateAddTeam = app.buttons["empty.state.add.team.button"]
        if emptyStateAddTeam.waitForExistence(timeout: 3) {
            emptyStateAddTeam.tap()
        } else {
            // 2) Use floating add button menu when teams already exist
            let floatingAddButton = app.buttons["plus.menu.button"]
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 10), "Floating add button should exist when teams are present")
            floatingAddButton.tap()

            let addTeamMenuItem = app.buttons["Add Team"].firstMatch
            XCTAssertTrue(addTeamMenuItem.waitForExistence(timeout: 5), "Add Team menu item should appear from floating + menu")
            addTeamMenuItem.tap()
        }

        // Verify the Add Team form appears
        let teamNameField = app.textFields["add.team.name.field"]
        XCTAssertTrue(teamNameField.waitForExistence(timeout: 10), "Add Team form should appear with team name field")
    }

    /// Ensures at least one team exists for tests that require a pre-existing team.
    ///
    /// If no teams are present (empty state), this function will create a new team named "Initial Team".
    ///
    func seedInitialTeamIfNeeded() {
        let emptyStateNoTeams = app.otherElements["empty.state.no.teams"]
        if emptyStateNoTeams.waitForExistence(timeout: 5) {
            let addTeamButton = app.buttons["empty.state.add.team.button"]
            XCTAssertTrue(addTeamButton.waitForExistence(timeout: 5), "Add Team button should exist in empty state")
            addTeamButton.tap()
            
            let teamNameField = app.textFields["add.team.name.field"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 5), "Team Name field should appear")
            teamNameField.tap()
            teamNameField.typeText("Initial Team")

            let saveButton = app.buttons["add.team.save.button"]
            XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Save button should appear")
            saveButton.tap()
            
            // Wait for grid to appear
            let gridView = app.otherElements["team.grid"]
            XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Grid should appear after adding team")
        }
    }
    
    func navigateToTeamManagement() {
        if app.buttons["team.management.view.archived"].exists {
            return
        }

        let moreActionsMenu = app.navigationBars.buttons["More actions menu"]
        XCTAssertTrue(moreActionsMenu.waitForExistence(timeout: 5), "More actions menu should exist")
        moreActionsMenu.tap()
        
        let manageTeamsButton = app.buttons["Manage Teams"]
        XCTAssertTrue(manageTeamsButton.waitForExistence(timeout: 5), "Manage Teams button should appear")
        manageTeamsButton.tap()
        
        // Allow time for navigation to complete
        Thread.sleep(forTimeInterval: 1)
        
        // Wait for navigation to complete by checking for team management elements
        let viewArchivedButton = app.buttons["team.management.view.archived"]
        XCTAssertTrue(viewArchivedButton.waitForExistence(timeout: 5), "Should navigate to team management view")
    }
    
    func navigateToArchivedTeams() {
        navigateToTeamManagement()
        
        let viewArchivedButton = app.buttons["team.management.view.archived"]
        XCTAssertTrue(viewArchivedButton.waitForExistence(timeout: 5), "View Archived Teams button should be available")
        viewArchivedButton.tap()
        
        // On iOS, archived teams opens as a sheet, so look for the navigation title instead
        let archivedTeamsNavigationBar = app.navigationBars["Archived Teams"]
        XCTAssertTrue(archivedTeamsNavigationBar.waitForExistence(timeout: 5), "Archived Teams sheet should open")
    }
    
    func selectTeam(named teamName: String) -> String {
        // Look for team using the correct accessibility identifier pattern from TeamManagementView
        let teamButton = app.buttons.matching(NSPredicate(format: "identifier CONTAINS[c] 'team.management.team.select' AND label CONTAINS[c] %@", teamName)).firstMatch
        if !teamButton.exists {
            // Fallback to looking for team by name in label
            return app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch.waitForExistence(timeout: 10) ? teamName : teamName
        }
        
        XCTAssertTrue(teamButton.waitForExistence(timeout: 10), "Team '\(teamName)' should be visible in team management")
        
        let identifier = teamButton.identifier
        let components = identifier.components(separatedBy: ".")
        let teamId = components.last ?? teamName
        
        teamButton.tap()
        
        return teamId
    }
    
    func archiveTeam(named teamName: String) -> String {
        navigateToTeamManagement()
        let teamId = selectTeam(named: teamName)
        
        let editButton = app.buttons["team.management.edit.button"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 5))
        editButton.tap()
        
        let archiveButton = app.buttons["team.management.archive.button"]
        XCTAssertTrue(archiveButton.waitForExistence(timeout: 5))
        archiveButton.tap()
        
        let archiveAlert = app.alerts["Archive Team?"]
        XCTAssertTrue(archiveAlert.waitForExistence(timeout: 5))
        let confirmArchive = archiveAlert.buttons["Archive"]
        confirmArchive.tap()
        
        // On iPhone (compact), the sheet dismisses automatically after archiving
        // On iPad/macOS, we need to tap Done to exit edit mode
        if app.navigationBars.buttons["Done"].waitForExistence(timeout: 2) {
            app.navigationBars.buttons["Done"].tap()
        }
        // If Done doesn't exist, the sheet was already dismissed
        return teamId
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
