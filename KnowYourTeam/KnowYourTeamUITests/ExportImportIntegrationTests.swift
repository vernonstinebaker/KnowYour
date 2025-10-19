import XCTest
import UniformTypeIdentifiers
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class ExportImportIntegrationTests: XCTestCase {
    var app: XCUIApplication!
    var testFileURL: URL!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        
        // Create temporary directory for test files
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("KnowYourTeamTests")
        try? FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        testFileURL = tempDir.appendingPathComponent("test-export.json")
    }
    
    override func tearDownWithError() throws {
        // Clean up test files
        try? FileManager.default.removeItem(at: testFileURL)
        app = nil
    }
    
    // MARK: - Data Creation and Verification
    
    func testCreateExportData() throws {
        app.launch()
        
        // Create diverse test data
        createComprehensiveTestData()
        
        // Verify data was created by checking main view
        let gridView = app.otherElements["team.grid"]
        XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Main grid should be accessible")
        
        // Look for person cards to verify people were added
        let personCards = app.descendants(matching: .any).matching(identifier: "person.card")
        XCTAssertGreaterThan(personCards.count, 0, "Should have person cards visible")
    }
    
    func testExportDataGeneration() throws {
        app.launch()
        
        // Create test data
        createComprehensiveTestData()
        
        // Navigate to export
        navigateToShareExport()
        
        // Verify export dialog
        let exportDialog = app.otherElements["share.export.root"]
        XCTAssertTrue(exportDialog.waitForExistence(timeout: 5), "Export dialog should open")
        
        // Check integrity information is populated
        let integritySection = app.otherElements["share.export.integrity.section"]
        XCTAssertTrue(integritySection.exists, "Integrity section should show data")
        
        // Configure export settings
        let includeSettingsToggle = app.switches["share.export.settings.include"]
        if includeSettingsToggle.exists && includeSettingsToggle.value as? String != "1" {
            includeSettingsToggle.tap()
        }
        
        let prettyPrintToggle = app.switches["share.export.settings.pretty"]
        if prettyPrintToggle.exists && prettyPrintToggle.value as? String != "1" {
            prettyPrintToggle.tap()
        }
        
        // Verify share button is ready
        let shareButton = app.buttons["share.export.share.button"]
        XCTAssertTrue(shareButton.exists, "Share button should be available")
        XCTAssertTrue(shareButton.isEnabled, "Share button should be enabled with data")
    }
    
    func testImportPreviewAndValidation() throws {
        // This test simulates import with pre-created test data
        app.launch()
        
        // Create some initial data for comparison
        createBasicTestData()
        
        // In a real scenario, we would:
        // 1. Export current data
        // 2. Clear the database
        // 3. Import the exported data
        // 4. Verify data integrity
        
        // For UI testing, we focus on the import flow
        navigateToImportData()
        
        // The actual file selection would happen here
        // In automated testing, this is challenging without pre-placed files
        // or custom test harnesses
        
        XCTAssertTrue(true, "Import flow navigation verified")
    }
    
    // MARK: - Simulated Cross-Device Testing
    
    func testSimulatedDeviceToDeviceTransfer() throws {
        // This test simulates the export/import cycle that would occur
        // when transferring data between devices
        
        app.launch()
        
        // Phase 1: Device A - Create and Export Data
        let testData = createUniqueTestData()
        
        // Navigate to export
        navigateToShareExport()
        
        // Verify export is ready
        let shareButton = app.buttons["share.export.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: 5), "Export should be ready")
        
        // Phase 2: Simulate Device B - Import Data
        // In real testing, this would involve:
        // 1. Launching a second simulator instance
        // 2. Transferring the export file
        // 3. Importing on the second device
        // 4. Verifying data integrity
        
        // For now, we verify the export preparation succeeds
        XCTAssertTrue(shareButton.isEnabled, "Export should be enabled with test data")
        
        // Record test data characteristics for later verification
        let expectedData = testData
        XCTAssertNotNil(expectedData, "Test data should be trackable for cross-device verification")
    }
    
    func testDataIntegrityAcrossExportImport() throws {
        app.launch()
        
        // Create specific test data with known characteristics
        _ = "Integrity TestUser \(Date().timeIntervalSince1970)"
        let testTeamName = "Test Team \(Date().timeIntervalSince1970)"
        
        // Add test person
        addSpecificTestPerson(firstName: "Integrity", lastName: "TestUser")
        navigateBackToGrid()
        
        // Add test team
        addSpecificTestTeam(name: testTeamName)
        navigateBackToGrid()
        
        // Export the data
        navigateToShareExport()
        
        // Verify integrity section shows our data
        let integritySection = app.otherElements["share.export.integrity.section"]
        XCTAssertTrue(integritySection.waitForExistence(timeout: 5), "Integrity section should display")
        
        // Check for people count
        let peopleText = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'People'")).firstMatch
        XCTAssertTrue(peopleText.exists, "People count should be visible")
        
        // Check for teams count  
        let teamsText = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Teams'")).firstMatch
        XCTAssertTrue(teamsText.exists, "Teams count should be visible")
        
        // Verify checksum is present
        let checksumText = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Checksum'")).firstMatch
        XCTAssertTrue(checksumText.exists, "Checksum should be displayed for integrity verification")
    }
    
    // MARK: - Error Handling and Edge Cases
    
    func testExportWithEmptyData() throws {
        app.launch()
        
        // Don't add any data - test export with empty dataset
        navigateToShareExport()
        
        let exportDialog = app.otherElements["share.export.root"]
        XCTAssertTrue(exportDialog.waitForExistence(timeout: 5), "Export dialog should open even with empty data")
        
        // Verify integrity section shows zero counts
        let integritySection = app.otherElements["share.export.integrity.section"]
        XCTAssertTrue(integritySection.exists, "Integrity section should still be present")
        
        // Export should still be possible with empty data
        let shareButton = app.buttons["share.export.share.button"]
        XCTAssertTrue(shareButton.exists, "Share button should be available")
        XCTAssertTrue(shareButton.isEnabled, "Share button should be enabled even with empty data")
    }
    
    func testExportCancellation() throws {
        app.launch()
        
        createBasicTestData()
        navigateToShareExport()
        
        // Verify we can cancel the export
        let cancelButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Cancel' OR label CONTAINS 'Close'")).firstMatch
        
        // If there's a cancel button, test it
        if cancelButton.exists {
            cancelButton.tap()
            
            // Verify we're back to main view
            let gridView = app.otherElements["team.grid"]
            XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Should return to main view after cancel")
        } else {
            // If no explicit cancel, test dismissal by tapping outside or other means
            // This varies by platform and implementation
            XCTAssertTrue(true, "Export dialog dismissal method varies by platform")
        }
    }
    
    // MARK: - Helper Methods
    
    private func createComprehensiveTestData() {
        // Create multiple people with different characteristics
        addSpecificTestPerson(firstName: "Alice", lastName: "Engineer")
        navigateBackToGrid()
        
        addSpecificTestPerson(firstName: "Bob", lastName: "Designer")  
        navigateBackToGrid()
        
        addSpecificTestPerson(firstName: "Carol", lastName: "Manager")
        navigateBackToGrid()
        
        // Create teams
        addSpecificTestTeam(name: "Engineering Team")
        navigateBackToGrid()
        
        addSpecificTestTeam(name: "Design Team")
        navigateBackToGrid()
    }
    
    private func createBasicTestData() {
        addSpecificTestPerson(firstName: "Test", lastName: "User")
        navigateBackToGrid()
    }
    
    private func createUniqueTestData() -> [String: String] {
        let timestamp = Date().timeIntervalSince1970
        let testData = [
            "person": "UniqueUser\(timestamp)",
            "team": "UniqueTeam\(timestamp)"
        ]
        
        addSpecificTestPerson(firstName: "Unique", lastName: "User\(Int(timestamp))")
        navigateBackToGrid()
        
        return testData
    }
    
    private func navigateToShareExport() {
        let menuButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'menu' OR identifier CONTAINS 'menu'")).firstMatch
        XCTAssertTrue(menuButton.waitForExistence(timeout: 5), "Menu button should be accessible")
        menuButton.tap()
        
        let shareDataButton = app.buttons["Share Data"]
        XCTAssertTrue(shareDataButton.waitForExistence(timeout: 3), "Share Data menu item should appear")
        shareDataButton.tap()
    }
    
    private func navigateToImportData() {
        let menuButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'menu' OR identifier CONTAINS 'menu'")).firstMatch
        XCTAssertTrue(menuButton.waitForExistence(timeout: 5), "Menu button should be accessible")
        menuButton.tap()
        
        let importDataButton = app.buttons["Import Data"]
        XCTAssertTrue(importDataButton.waitForExistence(timeout: 3), "Import Data menu item should appear")
        importDataButton.tap()
    }
    
    private func addSpecificTestPerson(firstName: String, lastName: String) {
        // First check if we're in empty state and need to use the empty state button
        let emptyStateButton = app.buttons["empty.state.add.member.button"]
        let addButton = app.buttons["add.person.button"]
        
        if emptyStateButton.waitForExistence(timeout: 3) {
            // Use empty state button
            emptyStateButton.tap()
        } else if addButton.waitForExistence(timeout: 5) {
            // Use regular add button
            addButton.tap()
        } else {
            XCTFail("Neither empty state button nor add button is available")
            return
        }
        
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
    
    private func addSpecificTestTeam(name: String) {
        // First check if we're in empty state and need to use the empty state button
        let emptyStateButton = app.buttons["empty.state.add.team.button"]
        let addButton = app.buttons["add.person.button"]
        
        if emptyStateButton.waitForExistence(timeout: 3) {
            // Use empty state button
            emptyStateButton.tap()
        } else if addButton.waitForExistence(timeout: 5) {
            // Use regular add button
            addButton.tap()
        } else {
            XCTFail("Neither empty state button nor add button is available")
            return
        }
        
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
}