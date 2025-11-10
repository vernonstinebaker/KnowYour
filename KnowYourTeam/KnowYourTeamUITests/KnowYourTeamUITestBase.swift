import XCTest

/// Centralized constants for UI test timeouts and delays
struct UITestTimeout {
    static let short: TimeInterval = 2.0
    static let medium: TimeInterval = 3.0
    static let standard: TimeInterval = 5.0
    static let long: TimeInterval = 10.0
    static let extended: TimeInterval = 15.0
}

/// Centralized constants for animation and interaction delays
struct UITestDelay {
    static let veryShort: TimeInterval = 0.5
    static let short: TimeInterval = 1.0
    static let medium: TimeInterval = 1.5
    static let long: TimeInterval = 2.0
}

/// Centralized accessibility identifiers used throughout the UI
struct AccessibilityIdentifiers {
    // Navigation
    static let teamGrid = "team.grid"
    static let moreActionsMenu = "More actions menu"
    static let settings = "Settings"
    static let manageTeams = "Manage Teams"
    static let backButton = "Back"
    
    // Profile
    static let profileEditButton = "profile.edit.button"
    static let doneButton = "Done"
    
    // Selection Mode
    static let enterSelectionMode = "Enter selection mode"
    static let deleteSelectedPeople = "Delete selected people"
    static let deleteSelectedAlert = "Delete Selected People"
    static let deleteButton = "Delete"
    
    // Team Management
    static let teamManagementEditButton = "team.management.edit.button"
    static let teamManagementViewArchived = "team.management.view.archived"
    static let teamManagementArchiveButton = "team.management.archive.button"
    static let teamManagementAddMemberButton = "management.add.member.button"
    static let teamManagementAddMemberExisting = "team.management.add.member.existing"
    
    // Add Person
    static let firstNameField = "First Name"
    static let lastNameField = "Last Name"
    static let jobTitleField = "Job Title"
    static let saveButton = "Save"
    
    // Add Team
    static let addTeamNameField = "add.team.name.field"
    static let addTeamSaveButton = "add.team.save.button"
    
    // Floating Menu
    static let plusMenuButton = "plus.menu.button"
    static let addPersonMenuItem = "Add Person"
    static let addTeamMenuItem = "Add Team"
    
    // Empty State
    static let emptyStateAddMemberButton = "empty.state.add.member.button"
    static let emptyStateAddTeamButton = "empty.state.add.team.button"
    static let emptyStateNoTeams = "empty.state.no.teams"
    
    // Archive
    static let archiveTeamAlert = "Archive Team?"
    static let archiveButton = "Archive"
}

class KnowYourTeamUITestBase: XCTestCase {
    
    var app: XCUIApplication!
    var personNameToDelete: String?
    
    // Phase 3: Enhanced test data tracking
    private var testDataToCleanUp: [TestData] = []
    
    // MARK: - Unique Test Data Generation
    
    /// Shared timestamp for all test data creation in a single test run
    /// Ensures consistency across all test data created within the same test
    private static let testTimestamp = String(format: "%.0f", Date().timeIntervalSince1970 * 1000)
    
    /// Generates a unique test team name using the required format TestTeam{timestamp}
    /// - Parameter baseName: Optional base name to customize the team name prefix
    /// - Returns: A unique team name in the format "TestTeam{timestamp}"
    func generateUniqueTestTeamName(baseName: String = "TestTeam") -> String {
        return "\(baseName)\(Self.testTimestamp)"
    }
    
    /// Generates a unique test user name using the required format UserLast{timestamp}
    /// - Parameter baseLastName: Optional base last name to customize the user name
    /// - Returns: A unique user last name in the format "UserLast{timestamp}"
    func generateUniqueTestUserName(baseLastName: String = "UserLast") -> String {
        return "\(baseLastName)\(Self.testTimestamp)"
    }
    
    /// Represents test data created during tests for automatic cleanup
    struct TestData: Equatable {
        enum DataType: Equatable {
            case person(name: String)
            case team(name: String)
        }
        
        let type: DataType
        let createdAt: Date
        
        var identifier: String {
            switch type {
            case .person(let name): return name
            case .team(let name): return name
            }
        }
    }
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITesting", "-inMemory"]
        app.launch()
    }
    
    override func tearDownWithError() throws {
        // Clean up all test data tracked during the test
        for data in testDataToCleanUp {
            switch data.type {
            case .person(let name):
                deletePerson(named: name)
            case .team(let name):
                deleteTeam(named: name)
            }
        }
        testDataToCleanUp.removeAll()
        
        try super.tearDownWithError()
    }
    
    /// Deletes a person by name through the selection interface
    private func deletePerson(named personName: String) {
        navigateBackToRoot()
        
        // First, check if the person exists on the grid. If not, nothing to do.
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        if !personCard.waitForExistence(timeout: 2) {
            print("Person \(personName) not found for deletion, assuming already deleted.")
            return
        }
 
        let selectButton = app.buttons[AccessibilityIdentifiers.enterSelectionMode]
        // If the select button doesn't exist, but we found the person card, that's a problem.
        // But if there are no people at all, it won't exist, so we should check that first.
        if !selectButton.waitForExistence(timeout: UITestTimeout.standard) {
            // If the person card is also gone now, we're fine.
            if !personCard.exists {
                return
            }
            XCTFail("Enter selection mode button should exist when people are on the grid.")
        }
        selectButton.tap()
        
        personCard.tap()
        
        let deleteButton = app.buttons[AccessibilityIdentifiers.deleteSelectedPeople]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: UITestTimeout.standard), "Delete selected people button should exist")
        deleteButton.tap()
        
        let confirmDeleteButton = app.alerts[AccessibilityIdentifiers.deleteSelectedAlert].buttons[AccessibilityIdentifiers.deleteButton]
        XCTAssertTrue(confirmDeleteButton.waitForExistence(timeout: UITestTimeout.standard), "Delete confirmation button should exist")
        confirmDeleteButton.tap()
    }
    
    /// Permanently deletes a team by name by archiving first, then deleting from Archived Teams
    private func deleteTeam(named teamName: String) {
        let teamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        if !teamPill.waitForExistence(timeout: UITestTimeout.standard) {
            return
        }
        
        let _ = archiveTeam(named: teamName)
        let viewArchivedButton = app.buttons["team.management.view.archived"]
        XCTAssertTrue(viewArchivedButton.waitForExistence(timeout: UITestTimeout.standard), "View Archived Teams button should be available")
        viewArchivedButton.tap()
        let archivedTeamsNavigationBar = app.navigationBars["Archived Teams"]
        XCTAssertTrue(archivedTeamsNavigationBar.waitForExistence(timeout: UITestTimeout.standard), "Archived Teams sheet should open")
        let archivedTeamText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        if !archivedTeamText.waitForExistence(timeout: UITestTimeout.standard) {
            archivedTeamsNavigationBar.buttons["Done"].tap()
            app.navigationBars.buttons.element(boundBy: 0).tap()
            return
        }
        archivedTeamText.tap()
        let deleteButton = app.buttons["Delete Forever"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: UITestTimeout.standard), "Delete Forever button should be available on detail screen")
        deleteButton.tap()
        let deleteAlert = app.alerts["Permanently Delete Team"]
        XCTAssertTrue(deleteAlert.waitForExistence(timeout: UITestTimeout.standard), "Permanent delete confirmation should appear")
        let confirmDelete = deleteAlert.buttons["Delete Forever"]
        XCTAssertTrue(confirmDelete.waitForExistence(timeout: UITestTimeout.standard))
        confirmDelete.tap()
        let archivedTeamDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: archivedTeamText)
        wait(for: [archivedTeamDisappeared], timeout: UITestTimeout.standard)
        archivedTeamsNavigationBar.buttons["Done"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        let teamPillDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: teamPill)
        wait(for: [teamPillDisappeared], timeout: UITestTimeout.standard)
    }
    
    // MARK: - Phase 2: Navigation Improvements
    
    /// Waits for animations to complete using XCTest expectations instead of Thread.sleep
    func waitForAnimation(timeout: TimeInterval = UITestDelay.short) {
        let expectation = XCTestExpectation(description: "Wait for animation")
        DispatchQueue.main.asyncAfter(deadline: .now() + timeout) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: timeout + UITestDelay.veryShort)
    }
    
    /// Type-safe navigation destinations for improved code clarity and maintainability
    enum NavigationDestination {
        case teamGrid
        case teamManagement
        case personProfile(name: String)
        case settings
        case archivedTeams
        case addPerson
        case addTeam
        case shareExport
        case shareImport
    }
    
    /// Centralized navigation method that handles all navigation scenarios with proper error handling
    func navigate(to destination: NavigationDestination, timeout: TimeInterval = UITestTimeout.long) {
        switch destination {
        case .teamGrid:
            navigateBackToRoot(timeout: timeout)
        case .teamManagement:
            navigateToTeamManagement()
        case .personProfile(let name):
            navigateToPersonProfile(named: name)
        case .settings:
            openSettings()
        case .archivedTeams:
            navigateToArchivedTeams()
        case .addPerson:
            navigateToAddPersonForm()
        case .addTeam:
            openAddTeamSheet()
        case .shareExport:
            navigateToShareExport()
        case .shareImport:
            navigateToShareImport()
        }
    }
    
    /// Enhanced navigation back to root with proper error handling and timeout management
    private func navigateBackToRoot(timeout: TimeInterval = UITestTimeout.extended) {
        let startTime = Date()
        
        while Date().timeIntervalSince(startTime) < timeout {
            // Check if we're already at root
            if app.otherElements[AccessibilityIdentifiers.teamGrid].waitForExistence(timeout: UITestTimeout.short) {
                return
            }
            
            // Look for a "Done" button to dismiss sheets
            let doneButton = app.buttons["Done"].firstMatch
            if doneButton.exists && doneButton.isHittable {
                doneButton.tap()
                waitForAnimation(timeout: UITestDelay.veryShort)
                continue // Continue the loop to check if we're at root
            }
            
            // Look for back button
            let backButton = app.navigationBars.buttons.firstMatch
            if backButton.exists && backButton.isHittable {
                backButton.tap()
                waitForAnimation(timeout: UITestDelay.veryShort)
            } else {
                break
            }
        }
        
        if !app.otherElements[AccessibilityIdentifiers.teamGrid].waitForExistence(timeout: UITestTimeout.short) {
            XCTFail("Failed to navigate back to root within \(timeout) seconds")
        }
    }
    
    /// Helper to open settings
    private func openSettings() {
        app.navigationBars.buttons[AccessibilityIdentifiers.moreActionsMenu].tap()
        let settingsButton = app.buttons[AccessibilityIdentifiers.settings]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: UITestTimeout.standard), "Settings button should appear")
        settingsButton.tap()
    }
    
    func createPerson(firstName: String, lastName: String, jobTitle: String) -> String {
        let fullName = "\(firstName) \(lastName)"
        
        // Track for cleanup using new system
        let dataType = TestData.DataType.person(name: fullName)
        testDataToCleanUp.append(TestData(type: dataType, createdAt: Date()))
        
        // Maintain backward compatibility
        personNameToDelete = fullName
        
        // Use shared navigation method to avoid code duplication
        navigateToAddPersonForm()
        
        // Fill out the form
        return fillOutPersonForm(firstName: firstName, lastName: lastName, jobTitle: jobTitle)
    }
    
    func createUniqueTestPerson(firstName: String? = nil, jobTitle: String = "Test Engineer") -> String {
        let uniqueLastName = generateUniqueTestUserName()
        let actualFirstName = firstName ?? "UserFirst"
        let fullName = "\(actualFirstName) \(uniqueLastName)"
        
        // Track for cleanup using existing system
        let dataType = TestData.DataType.person(name: fullName)
        testDataToCleanUp.append(TestData(type: dataType, createdAt: Date()))
        
        // Maintain backward compatibility
        personNameToDelete = fullName
        
        // Use existing navigation and form filling logic
        navigateToAddPersonForm()
        return fillOutPersonForm(firstName: actualFirstName, lastName: uniqueLastName, jobTitle: jobTitle)
    }
    
    /// Helper method to complete a person form when already in the Add Person view
    func fillOutPersonForm(firstName: String, lastName: String, jobTitle: String) -> String {
        let fullName = "\(firstName) \(lastName)"
        personNameToDelete = fullName
        
        let firstNameField = app.textFields[AccessibilityIdentifiers.firstNameField]
        firstNameField.tap()
        firstNameField.typeText(firstName)
        
        let lastNameField = app.textFields[AccessibilityIdentifiers.lastNameField]
        lastNameField.tap()
        lastNameField.typeText(lastName)
        
        let jobTitleTextField = app.textFields[AccessibilityIdentifiers.jobTitleField]
        XCTAssertTrue(jobTitleTextField.waitForExistence(timeout: UITestTimeout.medium))
        jobTitleTextField.tap()
        jobTitleTextField.typeText(jobTitle)
        
        app.buttons[AccessibilityIdentifiers.saveButton].tap()
        
        return fullName
    }
    
    // MARK: - Navigation Helper Methods
    
    /// Navigates to the Add Person form from either the floating add button menu or empty state
    private func navigateToAddPersonForm() {
        let floatingAddButton = app.buttons[AccessibilityIdentifiers.plusMenuButton]

        if floatingAddButton.waitForExistence(timeout: UITestTimeout.standard) {
            floatingAddButton.tap()
            waitForAnimation(timeout: UITestDelay.short)

            let addPersonMenuItem = app.buttons[AccessibilityIdentifiers.addPersonMenuItem].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: UITestTimeout.medium), "Add Person menu item should appear")
            addPersonMenuItem.tap()
        } else {
            let emptyStateAddButton = app.buttons[AccessibilityIdentifiers.emptyStateAddMemberButton]
            XCTAssertTrue(emptyStateAddButton.waitForExistence(timeout: UITestTimeout.medium), "Empty state add button should exist when no data present")
            emptyStateAddButton.tap()
        }

        let firstNameField = app.textFields[AccessibilityIdentifiers.firstNameField]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: UITestTimeout.medium), "First Name field should appear when Add Person form opens")
    }

    /// Navigates to ShareExportView via the "More actions menu" "Share Data" option
    private func navigateToShareExport() {
        // Tap More actions menu (same as navigateToTeamManagement)
        let moreActionsMenu = app.navigationBars.buttons[AccessibilityIdentifiers.moreActionsMenu]
        XCTAssertTrue(moreActionsMenu.waitForExistence(timeout: UITestTimeout.standard), "More actions menu should exist")
        moreActionsMenu.tap()
        
        // Tap Share Data
        let shareDataButton = app.buttons["Share Data"]
        XCTAssertTrue(shareDataButton.waitForExistence(timeout: UITestTimeout.standard), "Share Data menu item should appear")
        shareDataButton.tap()
        
        let exportRoot = app.otherElements["share.export.root"]
        XCTAssertTrue(exportRoot.waitForExistence(timeout: UITestTimeout.standard), "ShareExportView should open")
    }

    /// Navigates to ShareImportView via the "More actions menu" "Import Data" option
    private func navigateToShareImport() {
        // Tap More actions menu (same as navigateToTeamManagement)
        let moreActionsMenu = app.navigationBars.buttons[AccessibilityIdentifiers.moreActionsMenu]
        XCTAssertTrue(moreActionsMenu.waitForExistence(timeout: UITestTimeout.standard), "More actions menu should exist")
        moreActionsMenu.tap()
        
        // Tap Import Data
        let importDataButton = app.buttons["Import Data"]
        XCTAssertTrue(importDataButton.waitForExistence(timeout: UITestTimeout.standard), "Import Data menu item should appear")
        importDataButton.tap()
        
        // Wait for view
        waitForAnimation(timeout: UITestDelay.short)
        
        let strategyPicker = app.segmentedControls["share.import.strategy.picker"]
        XCTAssertTrue(strategyPicker.waitForExistence(timeout: UITestTimeout.standard), "ShareImportView should open with strategy picker")
    }
    
    /// Navigates to a person's profile view by tapping their card
    /// - Parameter personName: The name of the person to navigate to
    private func navigateToPersonProfile(named personName: String) {
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: UITestTimeout.standard), "Person card for \(personName) should exist")
        personCard.tap()
    }
    
    /// Enters edit mode and selects a specific tab in the person profile view
    /// - Parameter tabIdentifier: The accessibility identifier of the tab to select
    func enterEditModeAndSelectTab(_ tabIdentifier: String) {
        app.buttons[AccessibilityIdentifiers.profileEditButton].tap()
        
        let tabButton = app.buttons[tabIdentifier]
        XCTAssertTrue(tabButton.waitForExistence(timeout: UITestTimeout.medium), "Tab '\(tabIdentifier)' should be available")
        tabButton.tap()
    }
    
    /// Helper method to ensure minimum data exists for tests using unique naming
    func seedMinimumPeople() {
        // Check if we need to add a team first
        let addTeamButton = app.buttons[AccessibilityIdentifiers.emptyStateAddTeamButton]
        if addTeamButton.waitForExistence(timeout: UITestTimeout.standard) {
            // App is in empty state, add a team with unique name
            addTeamButton.tap()
 
            let addTeamNavigationBar = app.navigationBars["Add Team"]
            XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: UITestTimeout.medium), "Add Team sheet should appear")
 
            let teamNameField = app.textFields[AccessibilityIdentifiers.addTeamNameField]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: UITestTimeout.medium), "Team Name field should exist")
            teamNameField.tap()
            teamNameField.typeText(generateUniqueTestTeamName(baseName: "InitialTeam"))
 
            let saveTeamButton = app.buttons[AccessibilityIdentifiers.saveButton].firstMatch
            XCTAssertTrue(saveTeamButton.waitForExistence(timeout: UITestTimeout.medium), "Save button should exist")
            saveTeamButton.tap()
 
            XCTAssertFalse(addTeamNavigationBar.exists, "Add Team sheet should dismiss")
        }
        
        // Ensure a person with unique name exists
        let uniquePersonName = createUniqueTestPerson(firstName: "John", jobTitle: "Software Engineer")
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", uniquePersonName)).firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: UITestTimeout.standard), "Created person should exist")
    }
    
    // MARK: - Team Management Helper Methods
    
    func createTeam(name: String) {
        // Track for cleanup using new system
        testDataToCleanUp.append(TestData(type: .team(name: name), createdAt: Date()))
        
        // Use centralized navigation
        navigate(to: .addTeam)
        
        let teamNameField = app.textFields[AccessibilityIdentifiers.addTeamNameField]
        teamNameField.tap()
        teamNameField.typeText(name)
        
        let saveButton = app.buttons[AccessibilityIdentifiers.addTeamSaveButton]
        XCTAssertTrue(saveButton.waitForExistence(timeout: UITestTimeout.standard), "Save button should exist")
        saveButton.tap()
        
        waitForAnimation(timeout: UITestDelay.short)
    }
    
    /// Creates a unique test team with timestamp-based naming and tracks it for automatic cleanup
    ///
    /// - Parameter baseName: Optional base name to customize the team name prefix (defaults to "TestTeam")
    /// - Returns: The unique team name in format "TestTeam{timestamp}"
    /// - Note: The created team will be automatically deleted during tearDown
    func createUniqueTestTeam(baseName: String = "TestTeam") -> String {
        let uniqueTeamName = generateUniqueTestTeamName(baseName: baseName)
        
        // Track for cleanup using existing system
        testDataToCleanUp.append(TestData(type: .team(name: uniqueTeamName), createdAt: Date()))
        
        // Use existing team creation logic
        navigate(to: .addTeam)
        
        let teamNameField = app.textFields[AccessibilityIdentifiers.addTeamNameField]
        teamNameField.tap()
        teamNameField.typeText(uniqueTeamName)
        
        let saveButton = app.buttons[AccessibilityIdentifiers.addTeamSaveButton]
        XCTAssertTrue(saveButton.waitForExistence(timeout: UITestTimeout.standard), "Save button should exist")
        saveButton.tap()
        
        waitForAnimation(timeout: UITestDelay.short)
        return uniqueTeamName
    }
    
    func addPersonToTeam(personName: String, teamName: String) {
        app.navigationBars.buttons[AccessibilityIdentifiers.moreActionsMenu].tap()
        app.buttons[AccessibilityIdentifiers.manageTeams].tap()
        
        let teamElement = app.buttons[teamName]
        XCTAssertTrue(teamElement.waitForExistence(timeout: UITestTimeout.medium), "Team \(teamName) should exist")
        teamElement.tap()
        
        let addMemberButton = app.buttons[AccessibilityIdentifiers.teamManagementAddMemberButton]
        XCTAssertTrue(addMemberButton.waitForExistence(timeout: UITestTimeout.medium), "Add member button should exist")
        addMemberButton.tap()
        
        let addExistingButton = app.buttons[AccessibilityIdentifiers.teamManagementAddMemberExisting]
        XCTAssertTrue(addExistingButton.waitForExistence(timeout: UITestTimeout.medium), "Add existing member button should exist")
        addExistingButton.tap()
        
        let personCell = app.tables.cells.staticTexts[personName]
        XCTAssertTrue(personCell.waitForExistence(timeout: UITestTimeout.medium), "Person \(personName) should be available for team assignment")
        personCell.tap()
        
        let doneButton = app.buttons[AccessibilityIdentifiers.doneButton]
        XCTAssertTrue(doneButton.waitForExistence(timeout: UITestTimeout.medium), "Done button should exist")
        doneButton.tap()
    }
    
    func selectPerson(named personName: String) {
        let selectButton = app.buttons[AccessibilityIdentifiers.enterSelectionMode]
        XCTAssertTrue(selectButton.waitForExistence(timeout: UITestTimeout.standard), "Enter selection mode button should exist")
        selectButton.tap()
        
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: UITestTimeout.standard), "Person card for \(personName) should exist for selection")
        personCard.tap()
    }
 
    // MARK: - Navigation Helper Methods
 
    /// Waits for a UI element to disappear from the screen.
    ///
    /// This is useful for avoiding race conditions when waiting for dismissal animations to complete.
    ///
    /// - Parameters:
    ///   - element: The `XCUIElement` to wait for.
    ///   - timeout: The maximum time to wait.
    ///   - file: The file where the expectation is being checked.
    ///   - line: The line number where the expectation is being checked.
    func waitForDisappearance(_ element: XCUIElement, timeout: TimeInterval = UITestTimeout.standard, file: StaticString = #file, line: UInt = #line) {
        let predicate = NSPredicate(format: "exists == false")
        let exp = expectation(for: predicate, evaluatedWith: element)
        let result = XCTWaiter.wait(for: [exp], timeout: timeout)
        XCTAssertEqual(result, .completed, "Element did not disappear in time", file: file, line: line)
    }
    
    // MARK: - Phase 5: Performance & Reliability Helpers
    
    /// Enhanced wait helper that provides better error reporting and timing information
    ///
    /// - Parameters:
    ///   - element: The element to wait for
    ///   - timeout: Maximum time to wait (defaults to standard timeout)
    ///   - file: The file where the expectation is being checked
    ///   - line: The line number where the expectation is being checked
    /// - Returns: The element if found, nil otherwise
    func waitForElement(_ element: XCUIElement, timeout: TimeInterval = UITestTimeout.standard, file: StaticString = #file, line: UInt = #line) -> XCUIElement? {
        let startTime = Date()
        
        if element.waitForExistence(timeout: timeout) {
            let elapsed = Date().timeIntervalSince(startTime)
            print("✓ Element found after \(String(format: "%.2f", elapsed))s")
            return element
        }
        
        let elapsed = Date().timeIntervalSince(startTime)
        takeScreenshotOnFailure(description: "Element not found after \(String(format: "%.2f", elapsed))s")
        XCTFail("Element not found within \(timeout) seconds", file: file, line: line)
        return nil
    }
    
    /// Waits for an element with a specific predicate
    ///
    /// - Parameters:
    ///   - predicate: The predicate to match against
    ///   - timeout: Maximum time to wait
    ///   - file: The file where the expectation is being checked
    ///   - line: The line number where the expectation is being checked
    /// - Returns: The matching element if found, nil otherwise
    func waitForElement(matching predicate: NSPredicate, timeout: TimeInterval = UITestTimeout.standard, file: StaticString = #file, line: UInt = #line) -> XCUIElement? {
        let startTime = Date()
        let element = app.descendants(matching: .any).matching(predicate).firstMatch
        
        if element.waitForExistence(timeout: timeout) {
            let elapsed = Date().timeIntervalSince(startTime)
            print("✓ Element found with predicate after \(String(format: "%.2f", elapsed))s")
            return element
        }
        
        let elapsed = Date().timeIntervalSince(startTime)
        takeScreenshotOnFailure(description: "Element not found with predicate after \(String(format: "%.2f", elapsed))s")
        XCTFail("Element not found with predicate within \(timeout) seconds", file: file, line: line)
        return nil
    }
    
    /// Enhanced scroll to element with bidirectional scrolling and better error handling
    ///
    /// - Parameters:
    ///   - element: The element to scroll to
    ///   - direction: The direction to scroll (up, down, left, right)
    ///   - maxScrolls: Maximum number of scroll attempts
    ///   - scrollAmount: Amount to scroll each attempt
    ///   - file: The file where the expectation is being checked
    ///   - line: The line number where the expectation is being checked
    func scrollToElement(_ element: XCUIElement, direction: ScrollDirection = .down, maxScrolls: Int = 10, scrollAmount: CGFloat = 300, file: StaticString = #file, line: UInt = #line) {
        var scrollCount = 0
        
        // Check if element is already visible
        if element.isHittable && element.exists {
            print("✓ Element already visible")
            return
        }
        
        // Determine the container to scroll
        let scrollContainer = app.scrollViews.firstMatch
        guard scrollContainer.exists else {
            takeScreenshotOnFailure(description: "No scroll container found")
            XCTFail("No scroll container found for scrolling", file: file, line: line)
            return
        }
        
        // Perform bidirectional scrolling
        while scrollCount < maxScrolls {
            if element.isHittable && element.exists {
                print("✓ Element found after \(scrollCount) scroll(s)")
                return
            }
            
            // Scroll in the specified direction
            switch direction {
            case .up:
                scrollContainer.swipeUp()
            case .down:
                scrollContainer.swipeDown()
            case .left:
                scrollContainer.swipeLeft()
            case .right:
                scrollContainer.swipeRight()
            }
            
            waitForAnimation(timeout: UITestDelay.veryShort)
            scrollCount += 1
        }
        
        // If element still not found, try opposite direction
        let oppositeDirection: ScrollDirection
        switch direction {
        case .up: oppositeDirection = .down
        case .down: oppositeDirection = .up
        case .left: oppositeDirection = .right
        case .right: oppositeDirection = .left
        }
        
        print("⚠ Element not found in \(direction) direction, trying \(oppositeDirection)")
        scrollCount = 0
        
        while scrollCount < maxScrolls / 2 {
            if element.isHittable && element.exists {
                print("✓ Element found after \(scrollCount) scroll(s) in \(oppositeDirection) direction")
                return
            }
            
            switch oppositeDirection {
            case .up:
                scrollContainer.swipeUp()
            case .down:
                scrollContainer.swipeDown()
            case .left:
                scrollContainer.swipeLeft()
            case .right:
                scrollContainer.swipeRight()
            }
            
            waitForAnimation(timeout: UITestDelay.veryShort)
            scrollCount += 1
        }
        
        takeScreenshotOnFailure(description: "Element not found after \(maxScrolls) scroll attempts")
        XCTFail("Element not found after \(maxScrolls) scroll attempts", file: file, line: line)
    }
    
    /// Captures a screenshot on test failure with descriptive filename
    ///
    /// - Parameters:
    ///   - description: Description of the failure context
    ///   - file: The file where the expectation is being checked
    ///   - line: The line number where the expectation is being checked
    func takeScreenshotOnFailure(description: String, file: StaticString = #file, line: UInt = #line) {
        let timestamp = String(format: "%.0f", Date().timeIntervalSince1970 * 1000)
        let filename = "failure_\(description.replacingOccurrences(of: " ", with: "_"))_\(timestamp).png"
        let screenshot = app.windows.firstMatch.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = filename
        attachment.lifetime = .keepAlways
        add(attachment)
        print("Screenshot captured: \(filename)")
    }

    /// Scroll direction enum for bidirectional scrolling
    enum ScrollDirection {
        case up, down, left, right
    }
    
    /// Verifies export integrity counts in ShareExportView
    func verifyExportCounts(people: Int, teams: Int, timeout: TimeInterval = UITestTimeout.standard, file: StaticString = #file, line: UInt = #line) {
        // Look for the count elements with specific accessibility identifiers and verify their labels match the expected counts
        let peopleElement = app.staticTexts["share.export.integrity.people.count"].firstMatch
        XCTAssertTrue(peopleElement.waitForExistence(timeout: timeout), "People count should be \(people)", file: file, line: line)
        XCTAssertEqual(peopleElement.label, "\(people)", "People count should match \(people)", file: file, line: line)
        
        let teamsElement = app.staticTexts["share.export.integrity.teams.count"].firstMatch
        XCTAssertTrue(teamsElement.waitForExistence(timeout: timeout), "Teams count should be \(teams)", file: file, line: line)
        XCTAssertEqual(teamsElement.label, "\(teams)", "Teams count should match \(teams)", file: file, line: line)
    }
    
    /// Verifies import impact stats in ShareImportView for given strategy
    func verifyImportImpact(peopleAdds: Int, teamsAdds: Int, addsLabel: String, timeout: TimeInterval = UITestTimeout.standard, file: StaticString = #file, line: UInt = #line) {
        print("Entering verifyImprotImpact with peopleAdds: \(peopleAdds), teamsAdds: \(teamsAdds), addsLabel: \(addsLabel)")
        let peopleImpact = waitForElement(matching: NSPredicate(format: "label CONTAINS '\(addsLabel)' AND label CONTAINS '\(peopleAdds)'"), timeout: timeout, file: file, line: line)
        XCTAssertNotNil(peopleImpact, "People \(addsLabel.lowercased()) should match \(peopleAdds)", file: file, line: line)
        print("✓ Verified people impact: \(peopleAdds) \(addsLabel.lowercased())")
        
        let teamsImpact = waitForElement(matching: NSPredicate(format: "label CONTAINS '\(addsLabel)' AND label CONTAINS '\(teamsAdds)'"), timeout: timeout, file: file, line: line)
        print("✓ Verified teams impact: \(teamsAdds) \(addsLabel.lowercased())")
        XCTAssertNotNil(teamsImpact, "Teams \(addsLabel.lowercased()) should match \(teamsAdds)", file: file, line: line)
    }
    
    // MARK: - Team Flow Helpers
    
    /// Opens the Add Team sheet from known team-related entry points.
    ///
    /// This helper will first check for the empty state button and tap it if available.
    /// If not, it will fall back to using the floating action button.
    ///
    private func openAddTeamSheet() {
        // 1) Use empty-state Add Team button when no teams exist
        let emptyStateAddTeam = app.buttons[AccessibilityIdentifiers.emptyStateAddTeamButton]
        if emptyStateAddTeam.waitForExistence(timeout: UITestTimeout.medium) {
            emptyStateAddTeam.tap()
        } else {
            // 2) Use floating add button menu when teams already exist
            let floatingAddButton = app.buttons[AccessibilityIdentifiers.plusMenuButton]
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: UITestTimeout.long), "Floating add button should exist when teams are present")
            floatingAddButton.tap()
 
            let addTeamMenuItem = app.buttons[AccessibilityIdentifiers.addTeamMenuItem].firstMatch
            XCTAssertTrue(addTeamMenuItem.waitForExistence(timeout: UITestTimeout.standard), "Add Team menu item should appear from floating + menu")
            addTeamMenuItem.tap()
        }
 
        // Verify the Add Team form appears
        let teamNameField = app.textFields[AccessibilityIdentifiers.addTeamNameField]
        XCTAssertTrue(teamNameField.waitForExistence(timeout: UITestTimeout.long), "Add Team form should appear with team name field")
    }
 
    func seedInitialTeamIfNeeded() {
        let emptyStateNoTeams = app.otherElements[AccessibilityIdentifiers.emptyStateNoTeams]
        if emptyStateNoTeams.waitForExistence(timeout: UITestTimeout.standard) {
            let addTeamButton = app.buttons[AccessibilityIdentifiers.emptyStateAddTeamButton]
            XCTAssertTrue(addTeamButton.waitForExistence(timeout: UITestTimeout.standard), "Add Team button should exist in empty state")
            addTeamButton.tap()
            
            let teamNameField = app.textFields[AccessibilityIdentifiers.addTeamNameField]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: UITestTimeout.standard), "Team Name field should appear")
            teamNameField.tap()
            teamNameField.typeText("Initial Team")
 
            let saveButton = app.buttons[AccessibilityIdentifiers.addTeamSaveButton]
            XCTAssertTrue(saveButton.waitForExistence(timeout: UITestTimeout.standard), "Save button should appear")
            saveButton.tap()
            
            // Wait for grid to appear
            let gridView = app.otherElements[AccessibilityIdentifiers.teamGrid]
            XCTAssertTrue(gridView.waitForExistence(timeout: UITestTimeout.standard), "Grid should appear after adding team")
        }
    }
    
    private func navigateToTeamManagement() {
        // Check if already in team management view via root identifier or navigation title
        let isAlreadyInTeamManagement = app.otherElements["team.management.root"].exists || app.navigationBars[AccessibilityIdentifiers.manageTeams].exists
        if isAlreadyInTeamManagement {
            print("✓ Already in team management view")
            print(app.debugDescription)
            return
        }
 
        let moreActionsMenu = app.navigationBars.buttons[AccessibilityIdentifiers.moreActionsMenu]
        XCTAssertTrue(moreActionsMenu.waitForExistence(timeout: UITestTimeout.standard), "More actions menu should exist")
        moreActionsMenu.tap()
        
        let manageTeamsButton = app.buttons[AccessibilityIdentifiers.manageTeams]
        XCTAssertTrue(manageTeamsButton.waitForExistence(timeout: UITestTimeout.standard), "Manage Teams button should appear")
        manageTeamsButton.tap()
        
        // Allow time for navigation to complete
        waitForAnimation(timeout: UITestDelay.short)
        
        // Wait for navigation to complete by checking for team management elements
        let viewArchivedButton = app.buttons[AccessibilityIdentifiers.teamManagementViewArchived]
        XCTAssertTrue(viewArchivedButton.waitForExistence(timeout: UITestTimeout.standard), "Should navigate to team management view")
    }
    
    private func navigateToArchivedTeams() {
        navigateToTeamManagement()
        
        let viewArchivedButton = app.buttons[AccessibilityIdentifiers.teamManagementViewArchived]
        XCTAssertTrue(viewArchivedButton.waitForExistence(timeout: UITestTimeout.standard), "View Archived Teams button should be available")
        viewArchivedButton.tap()
        
        // On iOS, archived teams opens as a sheet, so look for the navigation title instead
        let archivedTeamsNavigationBar = app.navigationBars["Archived Teams"]
        XCTAssertTrue(archivedTeamsNavigationBar.waitForExistence(timeout: UITestTimeout.standard), "Archived Teams sheet should open")
    }
    
    func selectTeam(named teamName: String) -> String {
        // Look for team using the correct accessibility identifier pattern from TeamManagementView
        let teamButton = app.buttons.matching(NSPredicate(format: "identifier CONTAINS[c] 'team.management.team.select' AND label CONTAINS[c] %@", teamName)).firstMatch
        
        let actualTeamButton: XCUIElement
        if teamButton.exists {
            actualTeamButton = teamButton
        } else {
            // Fallback to looking for team by name in label
            actualTeamButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        }
        
        XCTAssertTrue(actualTeamButton.waitForExistence(timeout: UITestTimeout.long), "Team '\(teamName)' should be visible in team management")
        
        let identifier = actualTeamButton.identifier
        let components = identifier.components(separatedBy: ".")
        let teamId = components.last ?? teamName
        
        actualTeamButton.tap()
        
        return teamId
    }
    
    func findTeamPill(named teamName: String) -> XCUIElement {
        let teamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(teamPill.waitForExistence(timeout: UITestTimeout.standard), "Team pill for \(teamName) should exist")
        return teamPill
    }
    
    func archiveTeam(named teamName: String) -> String {
        navigateToTeamManagement()
        let teamId = selectTeam(named: teamName)
        
        let editButton = app.buttons[AccessibilityIdentifiers.teamManagementEditButton]
        XCTAssertTrue(editButton.waitForExistence(timeout: UITestTimeout.standard), "Edit button should exist")
        editButton.tap()
        
        let archiveButton = app.buttons[AccessibilityIdentifiers.teamManagementArchiveButton]
        XCTAssertTrue(archiveButton.waitForExistence(timeout: UITestTimeout.standard), "Archive button should exist")
        archiveButton.tap()
        
        let archiveAlert = app.alerts[AccessibilityIdentifiers.archiveTeamAlert]
        XCTAssertTrue(archiveAlert.waitForExistence(timeout: UITestTimeout.standard), "Archive alert should appear")
        let confirmArchive = archiveAlert.buttons[AccessibilityIdentifiers.archiveButton]
        confirmArchive.tap()
        
        // On iPhone (compact), the sheet dismisses automatically after archiving
        // On iPad/macOS, we need to tap Done to exit edit mode
        let doneButton = app.navigationBars.buttons[AccessibilityIdentifiers.doneButton]
        if doneButton.waitForExistence(timeout: UITestTimeout.short) {
            doneButton.tap()
        }
        // If Done doesn't exist, the sheet was already dismissed (iPhone behavior)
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

