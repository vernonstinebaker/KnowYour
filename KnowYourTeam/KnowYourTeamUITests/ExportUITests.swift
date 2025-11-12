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
    // MARK: - Share Sheet Helpers (iOS)
    /// Drives the iOS share sheet to select "Save to Files" and complete the save flow.
    /// - Note: This interacts only with system UI. No app implementation changes required.
    func saveExportViaShareSheet(timeout: TimeInterval = UITestTimeout.extended, file: StaticString = #file, line: UInt = #line) {
        
        print(app.debugDescription)

        #if os(iOS)
        // Wait for the system share sheet to appear
//        let shareSheet = app.sheets.element(boundBy: 0)
//        guard shareSheet.waitForExistence(timeout: timeout) else {
//            print("Share sheet did not appear in time. Debug tree:\n\(app.debugDescription)")
//            XCTFail("Share sheet should appear", file: file, line: line)
//            return
//        }

        // Try to locate the "Save to Files" action; it may be off-screen in a horizontally scrolling list
        var saveToFilesCell = app.collectionViews.cells["Save to Files"].firstMatch
        let activityList = app.collectionViews.firstMatch
        var attempts = 0
        while (!saveToFilesCell.exists || !saveToFilesCell.isHittable) && activityList.exists && attempts < 6 {
            // Swipe left to reveal more actions
            activityList.swipeLeft()
            waitForAnimation(timeout: UITestDelay.veryShort)
            saveToFilesCell = app.collectionViews.cells["Save to Files"].firstMatch
            attempts += 1
        }

        // Fallbacks: try alternative matchers and tap directly
        if !saveToFilesCell.exists || !saveToFilesCell.isHittable {
            let saveButton = app.buttons["Save to Files"].firstMatch
            if saveButton.exists && saveButton.isHittable {
                saveButton.tap()
            } else {
                let label = app.staticTexts["Save to Files"].firstMatch
                guard label.waitForExistence(timeout: UITestTimeout.standard) else {
                    print("Could not find 'Save to Files'. Debug tree:\n\(app.debugDescription)")
                    XCTFail("The 'Save to Files' option should be visible in the share sheet", file: file, line: line)
                    return
                }
                label.tap()
            }
        } else {
            saveToFilesCell.tap()
        }

        // Files save panel should appear with a navigation bar containing a Save button
        let saveButton = app.navigationBars.buttons["Save"].firstMatch
        guard saveButton.waitForExistence(timeout: UITestTimeout.extended) else {
            print("Files save panel did not appear. Debug tree:\n\(app.debugDescription)")
            XCTFail("The 'Save' button in Files should appear", file: file, line: line)
            return
        }

        // If Save is disabled, select a destination (first visible cell)
        if !saveButton.isEnabled {
            // Prefer a table of locations; otherwise try a collection view
            if app.tables.firstMatch.exists {
                let firstCell = app.tables.firstMatch.cells.firstMatch
                if firstCell.exists && firstCell.isHittable {
                    firstCell.tap()
                } else {
                    app.tables.firstMatch.swipeUp()
                    waitForAnimation(timeout: UITestDelay.veryShort)
                }
            } else if app.collectionViews.firstMatch.exists {
                let firstCell = app.collectionViews.firstMatch.cells.firstMatch
                if firstCell.exists && firstCell.isHittable {
                    firstCell.tap()
                } else {
                    app.collectionViews.firstMatch.swipeDown()
                    waitForAnimation(timeout: UITestDelay.veryShort)
                }
            } else {
                // Try tapping a common location by label if present
                let onMyIPhone = app.staticTexts["On My iPhone"].firstMatch
                if onMyIPhone.exists && onMyIPhone.isHittable { onMyIPhone.tap() }
            }

            // Poll for Save to become enabled
            let start = Date()
            while !saveButton.isEnabled && Date().timeIntervalSince(start) < UITestTimeout.extended {
                RunLoop.main.run(until: Date().addingTimeInterval(0.2))
            }
        }

        guard saveButton.isEnabled else {
            print("Save button remained disabled. Debug tree:\n\(app.debugDescription)")
            XCTFail("Save button in Files remained disabled", file: file, line: line)
            return
        }

        saveButton.tap()

        // Wait for Files sheet to dismiss
        let disappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: saveButton)
        wait(for: [disappeared], timeout: UITestTimeout.extended)
        #endif
    }
}


