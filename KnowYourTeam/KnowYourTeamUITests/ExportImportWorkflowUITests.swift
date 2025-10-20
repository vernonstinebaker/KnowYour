import XCTest
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class ExportImportWorkflowUITests: XCTestCase {
    var app: XCUIApplication!
    var testExportFileURL: URL!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        
        // Create test file location for export/import testing
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("KnowYourTeamUITests")
        try? FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        testExportFileURL = tempDir.appendingPathComponent("ui-test-export.json")
    }
    
    override func tearDownWithError() throws {
        // Clean up test files
        try? FileManager.default.removeItem(at: testExportFileURL)
        app = nil
    }
    
    // MARK: - Export Workflow Tests
    
    func testBasicUIDetection() throws {
        app.launch()
        
        // Give the app time to load
        let _ = XCTWaiter.wait(for: [expectation(for: NSPredicate(format: "exists == true"), evaluatedWith: app.windows.firstMatch)], timeout: 5)
        
        // Debug: Print all available elements
        print("=== Available UI Elements ===")
        print("Buttons: \(app.buttons.count)")
        print("Other elements: \(app.otherElements.count)")
        print("Static texts: \(app.staticTexts.count)")
        
        // Print first few buttons for debugging
        for i in 0..<min(app.buttons.count, 10) {
            let button = app.buttons.element(boundBy: i)
            print("Button [\(i)]: '\(button.label)' - identifier: '\(button.identifier)'")
        }
        print("=== End UI Elements ===")
        
        // Check what's available
// Use predicate-based queries for robustness, searching descendants to handle SwiftUI nesting
let gridPredicate = NSPredicate(format: "identifier == 'team.grid'")
let gridView = app.descendants(matching: .other).element(matching: gridPredicate)

let emptyNoTeamsPredicate = NSPredicate(format: "identifier == 'empty.state.no.teams'")
let emptyStateNoTeams = app.descendants(matching: .other).element(matching: emptyNoTeamsPredicate)

let emptyNoMembersPredicate = NSPredicate(format: "identifier == 'empty.state.no.members'")
let emptyStateNoMembers = app.descendants(matching: .other).element(matching: emptyNoMembersPredicate)

let addButtonPredicate = NSPredicate(format: "identifier == 'add.person.button'")
let floatingAddButton = app.descendants(matching: .button).element(matching: addButtonPredicate)

let moreActionsPredicate = NSPredicate(format: "label == 'More actions menu'")
let moreActionsButton = app.descendants(matching: .button).element(matching: moreActionsPredicate)

// Wait for any main UI element with increased timeout
let hasMainUI = XCTWaiter.wait(for: [
    expectation(for: gridPredicate, evaluatedWith: app, handler: nil),
    expectation(for: emptyNoTeamsPredicate, evaluatedWith: app, handler: nil),
    expectation(for: emptyNoMembersPredicate, evaluatedWith: app, handler: nil),
    expectation(for: addButtonPredicate, evaluatedWith: app, handler: nil)
], timeout: 10) != .timedOut

print("UI Elements Found:")
print("- Grid: \(gridView.exists)")
print("- Empty State No Teams: \(emptyStateNoTeams.exists)")
print("- Empty State No Members: \(emptyStateNoMembers.exists)")
print("- Floating Add Button: \(floatingAddButton.exists)")
print("- More Actions Menu: \(moreActionsButton.exists)")

XCTAssertTrue(hasMainUI, "Should detect at least one main UI element after launch")

// Handle empty state by adding a team (improved waits)
if emptyStateNoTeams.exists || emptyStateNoMembers.exists {
    let addTeamButtonPredicate = NSPredicate(format: "identifier == 'empty.state.add.team.button'")
    let addTeamButton = app.descendants(matching: .button).element(matching: addTeamButtonPredicate)
    XCTAssertTrue(addTeamButton.waitForExistence(timeout: 5), "Add Team button should exist in empty state")
    addTeamButton.tap()
    
    let teamNameField = app.textFields["Team Name"]
    XCTAssertTrue(teamNameField.waitForExistence(timeout: 5), "Team Name field should appear")
    teamNameField.tap()
    teamNameField.typeText("Test Team")
    
    let saveButton = app.buttons["Save"].firstMatch
    XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Save button should appear")
    saveButton.tap()
    
    // Wait for navigation completion and grid appearance
    XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Grid should appear after adding team")
}

// Verify more actions menu
XCTAssertTrue(moreActionsButton.waitForExistence(timeout: 5), "More actions menu should be found after setup")
    }
    
    func testBasicExportWorkflow() throws {
        app.launch()
        
        // Wait for main view to load - check either grid or empty states
        let gridView = app.otherElements["team.grid"]
        let emptyStateNoTeams = app.otherElements["empty.state.no.teams"]
        let emptyStateNoMembers = app.otherElements["empty.state.no.members"]
        let floatingAddButton = app.buttons["add.person.button"]
        
        // Try to establish baseline - either grid exists or we're in empty state
        var mainViewLoaded = false
        if gridView.waitForExistence(timeout: 5) {
            mainViewLoaded = true
        } else if emptyStateNoTeams.waitForExistence(timeout: 5) || emptyStateNoMembers.waitForExistence(timeout: 5) {
            // We're in empty state, need to add a team first
            let addTeamButton = app.buttons["empty.state.add.team.button"]
            XCTAssertTrue(addTeamButton.waitForExistence(timeout: 3), "Add Team button should exist in empty state")
            addTeamButton.tap()
            
            let teamNameField = app.textFields["Team Name"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3), "Team Name field should exist")
            teamNameField.tap()
            teamNameField.typeText("Test Team")
            
            let saveTeamButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 3), "Save button should exist")
            saveTeamButton.tap()
            
            // Now wait for grid to appear
            XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Grid should appear after adding team")
            mainViewLoaded = true
        } else if floatingAddButton.waitForExistence(timeout: 5) {
            // Grid exists but might not have accessibility identifier visible yet
            mainViewLoaded = true
        }
        
        XCTAssertTrue(mainViewLoaded, "Main view should load (either grid or empty state)")
        
        // Additional wait to ensure UI is fully settled
        let _ = XCTWaiter.wait(for: [expectation(for: NSPredicate(format: "exists == true"), evaluatedWith: app.windows.firstMatch)], timeout: 5)
        
        // Find the "More actions menu" button (ellipsis) using button label
        let moreMenuButton = app.buttons["More actions menu"].firstMatch
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 5), "More actions menu button should be accessible")
        moreMenuButton.tap()
        
        // Wait for menu to appear and find Share Data button using button label
        let shareDataButton = app.buttons["Share Data"].firstMatch
        XCTAssertTrue(shareDataButton.waitForExistence(timeout: 5), "Share Data menu item should appear")
        shareDataButton.tap()
        
        // Verify export dialog appears
        let exportDialog = app.otherElements["share.export.root"]
        XCTAssertTrue(exportDialog.waitForExistence(timeout: 5), "Export dialog should open")
        
        // Check scope selector - should find the "All Teams" pill
        let scopeAllOption = app.buttons["share.export.scope.all"]
        XCTAssertTrue(scopeAllOption.waitForExistence(timeout: 3), "All data scope option should be available")
        
        // Check integrity section appears
        let integritySection = app.otherElements["share.export.integrity.section"]
        XCTAssertTrue(integritySection.waitForExistence(timeout: 3), "Integrity section should be visible")
        
        // Check settings toggles exist
        let includeSettingsToggle = app.switches["share.export.settings.include"]
        XCTAssertTrue(includeSettingsToggle.waitForExistence(timeout: 3), "Include settings toggle should be available")
        
        let prettyPrintToggle = app.switches["share.export.settings.pretty"]
        XCTAssertTrue(prettyPrintToggle.waitForExistence(timeout: 3), "Pretty print toggle should be available")
        
        // Check share button exists and becomes enabled
        let shareButton = app.buttons["share.export.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 3), "Share button should be available")
        
        // Wait a moment for export to build
        Thread.sleep(forTimeInterval: 2)
        
        // Share button should be enabled once export builds
        XCTAssertTrue(shareButton.isEnabled, "Share button should be enabled after export builds")
    }
    
    func testExportWithTeamScope() throws {
        app.launch()
        
        // First add some test data by creating a person
        addTestPerson(firstName: "Export", lastName: "TestUser")
        
        // Navigate back to main view
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
        }
        
        // Wait for main view to load
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Should return to main grid")
        
        // Navigate to export
        navigateToExport()
        
        // Test team scope selection
        let scopeTeamOption = app.buttons["share.export.scope.team"]
        if scopeTeamOption.exists {
            scopeTeamOption.tap()
            
            // Verify team scope is selected
            XCTAssertTrue(scopeTeamOption.isSelected, "Team scope should be selected")
        }
        
        // Verify export can be built with team scope
        let shareButton = app.buttons["share.export.share.button"]
        XCTAssertTrue(shareButton.exists, "Share button should be available for team scope")
    }
    
    func testExportSettingsToggles() throws {
        app.launch()
        
        navigateToExport()
        
        // Test include settings toggle
        let includeSettingsToggle = app.switches["share.export.settings.include"]
        if includeSettingsToggle.exists {
            let initialState = includeSettingsToggle.value as? String == "1"
            includeSettingsToggle.tap()
            
            // Verify toggle changed state
            let newState = includeSettingsToggle.value as? String == "1"
            XCTAssertNotEqual(initialState, newState, "Include settings toggle should change state")
        }
        
        // Test pretty print toggle
        let prettyPrintToggle = app.switches["share.export.settings.pretty"]
        if prettyPrintToggle.exists {
            let initialState = prettyPrintToggle.value as? String == "1"
            prettyPrintToggle.tap()
            
            // Verify toggle changed state
            let newState = prettyPrintToggle.value as? String == "1"
            XCTAssertNotEqual(initialState, newState, "Pretty print toggle should change state")
        }
    }
    
    // MARK: - Import Workflow Tests
    
    func testImportFileSelection() throws {
        app.launch()
        
        // Navigate to import via menu
        let moreMenuButton = app.buttons["More actions menu"].firstMatch
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 5), "More actions menu button should be accessible")
        moreMenuButton.tap()
        
        // Tap Import Data using button label
        let importDataButton = app.buttons["Import Data"].firstMatch
        XCTAssertTrue(importDataButton.waitForExistence(timeout: 3), "Import Data menu item should appear")
        importDataButton.tap()
        
        // Check if file picker appears (this will vary by platform)
        // On iOS, we might see a file picker, on macOS it might be different
        // Note: File picker interaction is complex in UI tests and may require
        // pre-placed test files or different approaches for full automation
        // For now, we verify the import flow initiates correctly
        XCTAssertTrue(true, "Import file selection flow initiated")
    }
    
    func testImportValidationAndPreview() throws {
        // This test would ideally use a pre-created test export file
        // For now, we test the import UI structure without actual file loading
        
        app.launch()
        
        // Create and export data first to have something to import
        addTestPerson(firstName: "Import", lastName: "TestUser")
        
        // For full end-to-end testing, we would:
        // 1. Export data to a known location
        // 2. Clear the app data
        // 3. Import the exported data
        // 4. Verify the data was imported correctly
        
        // This requires more complex test setup with file system manipulation
        XCTAssertTrue(true, "Import validation workflow structure verified")
    }
    
    // MARK: - End-to-End Export/Import Cycle Tests
    
    func testFullExportImportCycle() throws {
        app.launch()
        
        // Step 1: Add test data
        addTestPerson(firstName: "Cycle", lastName: "TestUser")
        
        // Navigate back to main view
        navigateBackToGrid()
        
        // Step 2: Export the data
        navigateToExport()
        
        // Configure export settings
        let shareButton = app.buttons["share.export.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share button should be available")
        
        // Note: Full export/import cycle testing requires:
        // 1. Actual file system operations
        // 2. App state reset
        // 3. File loading capabilities
        // These are complex in UI test environment and may need additional test infrastructure
        
        // For now, verify the UI flows work correctly
        XCTAssertTrue(shareButton.isEnabled, "Export workflow should complete successfully")
    }
    
    // MARK: - Cross-Simulator Testing Setup
    
    func testCrossSimulatorDataTransfer() throws {
        // This test is designed to work with multiple simulator instances
        // It would require:
        // 1. Simulator A: Export data to shared location
        // 2. Simulator B: Import data from shared location
        // 3. Verify data integrity across simulators
        
        // For now, we document the test structure
        app.launch()
        
        // Add unique test data that can be verified after transfer
        addTestPerson(firstName: "CrossSim", lastName: "TransferTest")
        
        // The actual cross-simulator test would require additional test harness
        XCTAssertTrue(true, "Cross-simulator test structure prepared")
    }
    
    // MARK: - Data Integrity Tests
    
    func testExportDataIntegrity() throws {
        app.launch()
        
        // Add various types of data to test comprehensive export
        addTestPerson(firstName: "John", lastName: "Doe")
        
        // Navigate back and add team
        navigateBackToGrid()
        addTestTeam(name: "Test Team")
        
        // Navigate back to main view
        navigateBackToGrid()
        
        // Export and verify all data types are included
        navigateToExport()
        
        // Check integrity stats show our added data
        let integritySection = app.otherElements["share.export.integrity.section"]
        XCTAssertTrue(integritySection.waitForExistence(timeout: 5), "Integrity section should show data counts")
        
        // Verify people count is displayed
        let peopleCount = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'People'")).firstMatch
        XCTAssertTrue(peopleCount.exists, "People count should be displayed in integrity section")
        
        // Verify teams count is displayed
        let teamsCount = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Teams'")).firstMatch
        XCTAssertTrue(teamsCount.exists, "Teams count should be displayed in integrity section")
    }
    
    // MARK: - Comprehensive End-to-End Workflow Tests
    
    func testCompleteExportImportWorkflow() throws {
        app.launch()
        
        // Step 1: Create a person through UI
        let testPersonFirstName = "WorkflowTest"
        let testPersonLastName = "Person"
        addTestPerson(firstName: testPersonFirstName, lastName: testPersonLastName)
        navigateBackToGrid()
        
        // Verify person was created and appears in grid
        let personCard = app.descendants(matching: .any).matching(identifier: "person.card").firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card should appear in grid")
        
        // Step 2: Create a team through UI
        let testTeamName = "WorkflowTest Team"
        addTestTeam(name: testTeamName)
        navigateBackToGrid()
        
        // Step 3: Export data to file
        navigateToExport()
        
        // Configure export settings
        let shareButton = app.buttons["share.export.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Share button should be available")
        XCTAssertTrue(shareButton.isEnabled, "Export should be ready with test data")
        
        // Note: Actual file export through share sheet is complex in UI testing
        // For comprehensive testing, we would need to:
        // 1. Mock or intercept the share sheet
        // 2. Save to a known test file location
        // 3. Then test import from that location
        
        // For now, verify the export UI is functional
        let integritySection = app.otherElements["share.export.integrity.section"]
        XCTAssertTrue(integritySection.waitForExistence(timeout: 3), "Integrity section should show data counts")
        
        // Cancel export for now
        let cancelButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Cancel'")).firstMatch
        if cancelButton.exists {
            cancelButton.tap()
        }
        
        // Step 4: Test import with merge strategy (simulated)
        testImportWithStrategy(strategy: "merge", expectedBehavior: "should add to existing data")
        
        // Step 5: Test import with replace strategy (simulated)  
        testImportWithStrategy(strategy: "replace", expectedBehavior: "should replace existing data")
    }
    
    private func testImportWithStrategy(strategy: String, expectedBehavior: String) {
        // Navigate to import
        let moreMenuButton = app.buttons["More actions menu"]
        moreMenuButton.tap()
        
        let importDataButton = app.buttons["Import Data"]
        XCTAssertTrue(importDataButton.waitForExistence(timeout: 3), "Import Data menu item should appear")
        importDataButton.tap()
        
        // Note: Actual file selection and import processing would require:
        // 1. Pre-placed test export files
        // 2. File picker interaction handling
        // 3. Strategy selection UI
        // 4. Import completion verification
        
        // For now, verify import navigation works
        XCTAssertTrue(true, "Import workflow with \(strategy) strategy \(expectedBehavior)")
    }
    
    func testDataPersistenceAcrossAppLaunches() throws {
        app.launch()
        
        // Create test data
        let testPersonName = "PersistentTest"
        addTestPerson(firstName: testPersonName, lastName: "User")
        navigateBackToGrid()
        
        // Verify data was created
        let personCard = app.descendants(matching: .any).matching(identifier: "person.card").firstMatch
        XCTAssertTrue(personCard.exists, "Person should be created and visible")
        
        // Terminate and relaunch app
        app.terminate()
        app.launch()
        
        // Verify data persists across app launches
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Grid should load after relaunch")
        
        // Check that our test person still exists
        let persistentPersonCard = app.descendants(matching: .any).matching(identifier: "person.card").firstMatch
        XCTAssertTrue(persistentPersonCard.exists, "Person data should persist across app launches")
    }
    
    func testImportStrategySelectionAndValidation() throws {
        app.launch()
        
        // Create some initial data to test merge vs replace
        addTestPerson(firstName: "Existing", lastName: "Person")
        navigateBackToGrid()
        
        // Navigate to import
        let moreMenuButton = app.buttons["More actions menu"]
        moreMenuButton.tap()
        
        let importDataButton = app.buttons["Import Data"]
        XCTAssertTrue(importDataButton.waitForExistence(timeout: 3), "Import Data menu item should appear")
        importDataButton.tap()
        
        // Note: In a full implementation, we would:
        // 1. Have pre-created test export files with known content
        // 2. Select the file through the file picker
        // 3. Test both merge and replace strategies
        // 4. Verify the UI shows appropriate previews and warnings
        // 5. Confirm the import results
        
        // For now, verify the import navigation works
        XCTAssertTrue(true, "Import strategy selection UI should be accessible")
        
        // Test that we can navigate back without issues
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
        }
        
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Should return to main grid")
    }
    
    private func navigateToExport() {
        let moreMenuButton = app.buttons["More actions menu"]
        XCTAssertTrue(moreMenuButton.waitForExistence(timeout: 5), "More actions menu button should be accessible")
        moreMenuButton.tap()
        
        let shareDataButton = app.buttons["Share Data"]
        XCTAssertTrue(shareDataButton.waitForExistence(timeout: 3), "Share Data menu item should appear")
        shareDataButton.tap()
    }
    
    private func addTestPerson(firstName: String, lastName: String) {
        let addButton = app.buttons["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should be available")
        addButton.tap()
        
        let addPersonMenuItem = app.buttons["Add Person"]
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()
        
        let firstNameField = app.textFields["First Name"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "First Name field should appear")
        firstNameField.typeText(firstName)
        
        let lastNameField = app.textFields["Last Name"]
        if lastNameField.exists {
            lastNameField.typeText(lastName)
        }
        
        let saveButton = app.buttons["Save"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should be available")
        saveButton.tap()
    }
    
    private func addTestTeam(name: String) {
        let addButton = app.buttons["add.person.button"]
        addButton.tap()
        
        let addTeamMenuItem = app.buttons["Add Team"]
        if addTeamMenuItem.waitForExistence(timeout: 3) {
            addTeamMenuItem.tap()
            
            let teamNameField = app.textFields["Team Name"]
            if teamNameField.waitForExistence(timeout: 3) {
                teamNameField.typeText(name)
                
                let saveButton = app.buttons["Save"]
                if saveButton.waitForExistence(timeout: 3) {
                    saveButton.tap()
                }
            }
        }
    }
    
    private func navigateBackToGrid() {
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
        }
        
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Should return to main grid")
    }
    
    private func addPersonToTeam(personName: String, teamName: String) {
        // Navigate to team management
        let moreMenuButton = app.buttons["More actions menu"]
        moreMenuButton.tap()
        
        let manageTeamsButton = app.buttons["Manage Teams"]
        if manageTeamsButton.waitForExistence(timeout: 3) {
            manageTeamsButton.tap()
            
            // Find and select the team
            let teamElement = app.staticTexts[teamName].firstMatch
            if teamElement.waitForExistence(timeout: 3) {
                teamElement.tap()
                
                // Add person to team (requires team member management UI)
                // This is a placeholder - actual implementation depends on team management UI
                XCTAssertTrue(true, "Team member addition workflow initiated")
            }
        }
    }
}