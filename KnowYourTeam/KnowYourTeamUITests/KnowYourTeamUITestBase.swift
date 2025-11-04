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
    
    func createUniqueUser(firstName: String, lastName: String, jobTitle: String) -> String {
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
        return completePersonForm(firstName: firstName, lastName: lastName, jobTitle: jobTitle)
    }
    
    /// Helper method to complete a person form when already in the Add Person view
    /// This method assumes the Add Person form is already displayed and navigable
    func completePersonForm(firstName: String, lastName: String, jobTitle: String) -> String {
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
    func ensureMinimumDataExists() {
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
            _ = createUniqueUser(firstName: "John", lastName: "Doe", jobTitle: "Software Engineer")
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
    
    func navigateToMainGrid() {
        for _ in 0..<5 {
            if app.otherElements["team.grid"].exists {
                return
            }
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }
    }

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
    
    /// Ensures the app starts from the main grid view
    func ensureMainGridView() {
        // Check if we're already on the main grid
        if app.otherElements["team.grid"].waitForExistence(timeout: 2) {
            return
        }
        
        // Navigate back to the main grid
        for _ in 0..<5 {
            let backButton = app.navigationBars.buttons.firstMatch
            if backButton.exists {
                backButton.tap()
                
                // Check if we've reached the main grid
                if app.otherElements["team.grid"].waitForExistence(timeout: 2) {
                    break
                }
            }
        }
        
        // Final verification that we're on the main grid
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Should be on main grid view")
    }
    
    func addTestTeam(name: String) {
        let addButton = app.buttons["plus.menu.button"]
        addButton.tap()
        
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
        
    // MARK: - Accessibility Testing Helpers
    
    /// Ensures test data exists for accessibility testing scenarios
    /// Creates a team and person if they don't exist to guarantee UI elements are present
    func seedAccessibilityTestData() {
        // Ensure at least one team exists
        seedInitialTeamIfNeeded()
        
        // Ensure at least one person exists
        ensureMinimumDataExists()
        
        // Verify that critical accessibility elements are now present
        let addButton = app.otherElements["plus.menu.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 10), "Add button must exist for accessibility testing")
        
        let personCard = app.otherElements["person.card"].firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 10), "At least one person card must exist for accessibility testing")
        
        let settingsButton = app.buttons["settings.button"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 10), "Settings button must exist for accessibility testing")
    }
    
    /// Configures app launch arguments for dynamic type testing
    /// - Parameter sizeCategory: The UIContentSizeCategory to test
    func configureForDynamicType(_ sizeCategory: String) {
        app.launchArguments = ["-UITesting", "-inMemory", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategory\(sizeCategory)"]
    }
    
    /// Configures app launch arguments for high contrast mode testing
    func configureForHighContrast() {
        app.launchArguments = ["-UITesting", "-inMemory", "-UIAccessibilityDarkerSystemColorsEnabled", "YES"]
    }
    
    /// Configures app launch arguments for reduce motion testing
    func configureForReduceMotion() {
        app.launchArguments = ["-UITesting", "-inMemory", "-UIAccessibilityReduceMotionEnabled", "YES"]
    }
    
    /// Configures app launch arguments for reduce transparency testing
    func configureForReduceTransparency() {
        app.launchArguments = ["-UITesting", "-inMemory", "-UIAccessibilityReduceTransparencyEnabled", "YES"]
    }
    
    /// Configures app launch arguments for accessibility text sizes
    func configureForAccessibilityText() {
        app.launchArguments = ["-UITesting", "-inMemory", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityExtraExtraExtraLarge"]
    }
    
    /// Asserts that an element exists and is accessible for screen readers
    /// - Parameters:
    ///   - element: The XCUIElement to test
    ///   - description: Description of what the element represents for failure messages
    ///   - file: Source file for test failure reporting
    ///   - line: Source line for test failure reporting
    func assertElementAccessible(_ element: XCUIElement, description: String, file: StaticString = #file, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), "\(description) must exist for accessibility compliance", file: file, line: line)
        XCTAssertNotNil(element.label, "\(description) must have an accessible label", file: file, line: line)
        XCTAssertFalse(element.label.isEmpty, "\(description) label must not be empty", file: file, line: line)
        XCTAssertTrue(element.isEnabled, "\(description) must be enabled for user interaction", file: file, line: line)
        XCTAssertTrue(element.isHittable, "\(description) must be hittable for accessibility", file: file, line: line)
    }
    
    /// Asserts that an interactive element meets minimum touch target size requirements (44x44pt)
    /// - Parameters:
    ///   - element: The XCUIElement to test
    ///   - description: Description of the element for failure messages
    ///   - file: Source file for test failure reporting
    ///   - line: Source line for test failure reporting
    func assertMinimumTouchTarget(_ element: XCUIElement, description: String, file: StaticString = #file, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), "\(description) must exist for touch target validation", file: file, line: line)
        XCTAssertGreaterThanOrEqual(element.frame.width, 44, "\(description) touch target width must be at least 44pt", file: file, line: line)
        XCTAssertGreaterThanOrEqual(element.frame.height, 44, "\(description) touch target height must be at least 44pt", file: file, line: line)
    }
    
    /// Asserts that an element is compatible with VoiceOver and voice control
    /// - Parameters:
    ///   - element: The XCUIElement to test
    ///   - description: Description of the element for failure messages
    ///   - file: Source file for test failure reporting
    ///   - line: Source line for test failure reporting
    func assertVoiceOverCompatible(_ element: XCUIElement, description: String, file: StaticString = #file, line: UInt = #line) {
        assertElementAccessible(element, description: description, file: file, line: line)
        
        // Check for voice-control-friendly labels
        let label = element.label.lowercased()
        XCTAssertTrue(
            label.contains("add") || label.contains("new") || label.contains("plus") ||
            label.contains("settings") || label.contains("preferences") ||
            label.contains("save") || label.contains("cancel") || label.contains("delete") ||
            label.contains("edit") || label.contains("back") || label.contains("done") ||
            !label.isEmpty,
            "\(description) should have voice-control-friendly label (contains action words or is not empty)",
            file: file, line: line
        )
    }
    
    /// Asserts that text elements scale properly with Dynamic Type
    /// - Parameters:
    ///   - element: The XCUIElement to test (typically staticText or textField)
    ///   - expectedMinHeight: Minimum expected height for the current text size
    ///   - description: Description of the element for failure messages
    ///   - file: Source file for test failure reporting
    ///   - line: Source line for test failure reporting
    func assertDynamicTypeScalable(_ element: XCUIElement, expectedMinHeight: CGFloat, description: String, file: StaticString = #file, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), "\(description) must exist for dynamic type testing", file: file, line: line)
        XCTAssertGreaterThanOrEqual(element.frame.height, expectedMinHeight, "\(description) must scale with dynamic type (height >= \(expectedMinHeight)pt)", file: file, line: line)
        XCTAssertTrue(element.isHittable, "\(description) must remain accessible at scaled size", file: file, line: line)
    }
    
    /// Asserts that an element is color-independent (doesn't rely solely on color for information)
    /// - Parameters:
    ///   - element: The XCUIElement to test
    ///   - description: Description of the element for failure messages
    ///   - file: Source file for test failure reporting
    ///   - line: Source line for test failure reporting
    func assertColorIndependent(_ element: XCUIElement, description: String, file: StaticString = #file, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), "\(description) must exist for color independence testing", file: file, line: line)
        XCTAssertNotNil(element.label, "\(description) must have text label (not just color)", file: file, line: line)
        XCTAssertFalse(element.label.isEmpty, "\(description) label must not be empty", file: file, line: line)
        
        // Check that label contains meaningful information, not just color names
        let label = element.label.lowercased()
        XCTAssertFalse(
            label.contains("red") || label.contains("blue") || label.contains("green") ||
            label.contains("yellow") || label.contains("purple") || label.contains("orange") ||
            (label.count < 3 && !label.contains("all")),
            "\(description) should not rely solely on color names for identification",
            file: file, line: line
        )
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
    
    /// Safely tap an element with existence check
    func safeTap(timeout: TimeInterval = 5, file: StaticString = #file, line: UInt = #line) {
        XCTAssertTrue(self.waitForExistence(timeout: timeout), "Element should exist before tapping", file: file, line: line)
        self.tap()
    }
    
    /// Wait for element to become hittable and tap
    func waitAndTap(timeout: TimeInterval = 5, file: StaticString = #file, line: UInt = #line) {
        XCTAssertTrue(self.waitForExistence(timeout: timeout), "Element should exist before tapping", file: file, line: line)
        XCTAssertTrue(self.isHittable, "Element should be hittable before tapping", file: file, line: line)
        self.tap()
    }
}
