import XCTest

final class ExportUITests: KnowYourTeamUITestBase {
    
    func testNavigateToShareExportView() throws {
        navigate(to: .teamGrid)
        navigate(to: .shareExport)
        let exportRoot = app.otherElements["share.export.root"].firstMatch
        XCTAssertTrue(exportRoot.exists, "ShareExportView root should exist after navigation")
        let allScope = app.buttons["share.export.scope.all"].firstMatch
        XCTAssertTrue(allScope.exists, "All scope pill should be visible")
        let includeToggle = app.switches["share.export.settings.include"].firstMatch
        XCTAssertTrue(includeToggle.exists, "Include settings toggle should be visible")
    }
    
    func testExportScopeSelectionAll() throws {
        seedMinimumPeople()
        let extraPerson = createUniqueTestPerson(firstName: "Extra", jobTitle: "Tester")
        let personQuery = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", extraPerson))
        XCTAssertTrue(personQuery.firstMatch.exists, "Extra person should appear in grid")
        navigate(to: .teamGrid)
        navigate(to: .shareExport)
        verifyExportCounts(people: 2, teams: 1)
        let shareButton = app.buttons["share.export.share.button"].firstMatch
        XCTAssertTrue(shareButton.waitForExistence(timeout: UITestTimeout.standard), "Share button should exist")
        XCTAssertTrue(shareButton.isEnabled, "Share button should enable after export build")

        //dismiss the export view
        let dismiss = app.buttons["Done"].firstMatch
        XCTAssertTrue(dismiss.exists, "Dismiss button should exist")
        dismiss.tap()
    }
    
    func testExportScopeSelectionTeam() throws {
        let testTeam = createUniqueTestTeam(baseName: "TestTeam")
        let testPerson1 = createUniqueTestPerson()
        let _ = createUniqueTestPerson()
        addPersonToTeam(personName: testPerson1, teamName: testTeam)
        
        navigate(to: .teamGrid)
        navigate(to: .shareExport)
        
        verifyExportCounts(people: 2, teams: 1)
        
        let teamScope = app.buttons["share.export.scope.team"].firstMatch
        XCTAssertTrue(teamScope.waitForExistence(timeout: UITestTimeout.standard), "Team scope pill should exist")
        if !teamScope.isHittable {
            teamScope.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        } else {
            teamScope.tap()
        }
        
        verifyExportCounts(people: 1, teams: 1)
        
        let dismiss = app.buttons["Done"].firstMatch
        XCTAssertTrue(dismiss.exists, "Dismiss button should exist")
        dismiss.tap()
    }
    
    func testExportSettingsToggles() throws {
        seedMinimumPeople()
        navigate(to: .shareExport)

        // Ensure the ShareExport sheet is fully presented
        let exportRoot = app.otherElements["share.export.root"].firstMatch
        XCTAssertTrue(exportRoot.waitForExistence(timeout: UITestTimeout.standard), "ShareExportView root should exist after navigation")

        let includeToggle = app.switches["share.export.settings.include"].firstMatch
        XCTAssertTrue(includeToggle.exists, "Include toggle should be visible")
        let initialInclude = (includeToggle.value as? String) == "1"
        
        let innerIncludeSwitch = includeToggle.switches.firstMatch
        if innerIncludeSwitch.exists {
            innerIncludeSwitch.tap()
        } else {
            includeToggle.tap()
        }
        
        waitForAnimation(timeout: UITestDelay.short)
        let newInclude = (includeToggle.value as? String) == "1"
        XCTAssertNotEqual(initialInclude, newInclude, "Include settings toggle should change state")

        let prettyToggle = app.switches["share.export.settings.pretty"].firstMatch
        XCTAssertTrue(prettyToggle.exists, "Pretty print toggle should be visible")
        let initialPretty = (prettyToggle.value as? String) == "1"
        
        let innerPrettySwitch = prettyToggle.switches.firstMatch
        if innerPrettySwitch.exists {
            innerPrettySwitch.tap()
        } else {
            prettyToggle.tap()
        }
        
        waitForAnimation(timeout: UITestDelay.short)
        let newPretty = (prettyToggle.value as? String) == "1"
        XCTAssertNotEqual(initialPretty, newPretty, "Pretty print toggle should change state")

        // Just assert the share button still exists; enablement is covered elsewhere
        let shareButton = app.buttons["share.export.share.button"].firstMatch
        XCTAssertTrue(shareButton.exists, "Share button should exist after settings change")

        // Dismiss the export view
        let dismiss = app.buttons["Done"].firstMatch
        XCTAssertTrue(dismiss.exists, "Dismiss button should exist")
        dismiss.tap()
    }
    
    func testExportIntegrityDisplay() throws {
        seedMinimumPeople()
        let _ = createUniqueTestPerson(firstName: "Integrity", jobTitle: "Tester")
        navigate(to: .teamGrid)
        navigate(to: .shareExport)
        let integritySection = app.otherElements["share.export.integrity.section"].firstMatch
        XCTAssertTrue(integritySection.exists, "Integrity section should be visible")
        let peopleLabel = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'People'")).firstMatch
        XCTAssertTrue(peopleLabel.exists, "People label should display in integrity")
        let teamsLabel = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Teams'")).firstMatch
        XCTAssertTrue(teamsLabel.exists, "Teams label should display in integrity")
        
        //dismiss the export view
        let dismiss = app.buttons["Done"].firstMatch
        XCTAssertTrue(dismiss.exists, "Dismiss button should exist")
        dismiss.tap()
    }
    
    func testExportShareButton() throws {
        seedMinimumPeople()
        navigate(to: .shareExport)
        
        addTeardownBlock {
            let doneButton = self.app.buttons["Done"].firstMatch
            if doneButton.exists {
                doneButton.tap()
            }
        }
        
        let includeToggle = app.switches["share.export.settings.include"].firstMatch
        
        let innerIncludeSwitch = includeToggle.switches.firstMatch
        if innerIncludeSwitch.exists {
            innerIncludeSwitch.tap()
        } else {
            includeToggle.tap()
        }
        
        // Wait for the share button to become enabled
        let shareButton = app.buttons["share.export.share.button"].firstMatch
        let predicate = NSPredicate(format: "isEnabled == true")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: shareButton)
        wait(for: [expectation], timeout: UITestTimeout.long)
        
        XCTAssertTrue(shareButton.isEnabled, "Share button should enable with configured export")
        XCTAssertFalse(app.staticTexts["Export Error"].exists, "No export error should be displayed")
        shareButton.tap()
        waitForAnimation(timeout: UITestDelay.medium)
        #if os(iOS)
        let shareSheet = app.sheets.element(boundBy: 0)
        if shareSheet.waitForExistence(timeout: UITestTimeout.short) {
            XCTAssertTrue(shareSheet.exists, "Share sheet should appear on iOS")
            shareSheet.buttons["Cancel"].firstMatch.tap()
        }
        #endif
        let exportRoot = app.otherElements["share.export.root"].firstMatch
        if !exportRoot.exists {
            navigate(to: .teamGrid)
        }
        //dismiss the export view
        let dismiss = app.buttons["Done"].firstMatch
        XCTAssertTrue(dismiss.exists, "Dismiss button should exist")
        dismiss.tap()
    }
    
    func testCompleteExportFlow() throws {
        seedMinimumPeople()
        navigate(to: .shareExport)
        
        let shareButton = app.buttons["share.export.share.button"].firstMatch
        let predicate = NSPredicate(format: "isEnabled == true")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: shareButton)
        wait(for: [expectation], timeout: UITestTimeout.long)
        
        XCTAssertTrue(shareButton.isEnabled, "Share button should enable with configured export")
        XCTAssertFalse(app.staticTexts["Export Error"].exists, "No export error should be displayed")
        shareButton.tap()
        
        #if os(iOS)
        saveExportViaShareSheet()
        #endif
        let exportRoot = app.otherElements["share.export.root"].firstMatch
        if !exportRoot.exists {
            navigate(to: .teamGrid)
        }
        //dismiss the export view
        let dismiss = app.buttons["Done"].firstMatch
        XCTAssertTrue(dismiss.exists, "Dismiss button should exist")
        dismiss.tap()
    }
}
