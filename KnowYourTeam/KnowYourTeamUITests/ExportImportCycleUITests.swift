import XCTest

final class ExportImportCycleUITests: KnowYourTeamUITestBase {
    
    func testExportThenImportMerge() throws {
        let _ = createUniqueTestPerson()
        let _ = createUniqueTestTeam()
        navigate(to: .shareExport)
        verifyExportCounts(people: 1, teams: 1)
        let shareButton = app.buttons["share.export.share.button"].firstMatch
        shareButton.tap()
        navigate(to: .teamGrid)
        navigate(to: .shareImport)
        verifyImportImpact(peopleAdds: 0, teamsAdds: 0, addsLabel: "Adds")
        let importButton = app.buttons["share.import.import.button"].firstMatch
        importButton.tap()
        waitForAnimation(timeout: UITestDelay.short)
        let confirmButton = app.alerts.buttons.element(boundBy: 1)
        if confirmButton.exists { confirmButton.tap() }
        waitForAnimation(timeout: UITestDelay.long)
        navigate(to: .teamGrid)
        let postPersonCount = app.buttons.matching(NSPredicate(format: "identifier == 'person.card'")).count
        XCTAssertEqual(postPersonCount, 1, "Merge should preserve existing data (no adds from mock)")
    }
    
    func testExportThenImportReplace() throws {
        let personName = createUniqueTestPerson()
        XCTAssertEqual(app.buttons.matching(identifier: personName).count, 1, "Initial person count should be 1")

        navigate(to: .shareExport)
        verifyExportCounts(people: 1, teams: 0)
        app.buttons["share.export.share.button"].firstMatch.tap()
        
        let saveToFilesButton = app.collectionViews.cells["Save to Files"].firstMatch
        XCTAssertTrue(saveToFilesButton.waitForExistence(timeout: 5), "The 'Save to Files' button should appear in the share sheet.")
        saveToFilesButton.tap()
        
        print(app.debugDescription)
        
        let saveButtonInFiles = app.navigationBars.buttons["Save"].firstMatch
        XCTAssertTrue(saveButtonInFiles.waitForExistence(timeout: 5), "The 'Save' button in the file browser should appear.")
        saveButtonInFiles.tap()

        let replaceButton = app.alerts.buttons["Replace"].firstMatch
        if replaceButton.waitForExistence(timeout: 2) {
            replaceButton.tap()
        }

        app.buttons["checkmark.circle"].firstMatch.tap() // Enter selection mode
        app.buttons[personName].firstMatch.tap() // Select the person
        app.buttons["Delete selected people"].firstMatch.tap() // Tap delete
        app.alerts.buttons["Delete"].firstMatch.tap() // Confirm delete
        
        XCTAssertEqual(app.buttons.matching(identifier: personName).count, 0, "Person should be deleted before import.")

        navigate(to: .shareImport)

        app.buttons["share.import.select.file.button"].firstMatch.tap()
        
        let exportedFile = app.collectionViews.cells.containing(.staticText, identifier: "KnowYourTeam Export.json").firstMatch
        XCTAssertTrue(exportedFile.waitForExistence(timeout: 5), "The exported file should be visible in the file picker.")
        exportedFile.tap()

        let strategyPicker = app.segmentedControls["share.import.strategy.picker"].firstMatch
        strategyPicker.buttons.element(boundBy: 1).tap() // "Replace" strategy
        verifyImportImpact(peopleAdds: 1, teamsAdds: 0, addsLabel: "Replace") // Verify UI updates to show 1 person will be added
        
        let importButton = app.buttons["share.import.import.button"].firstMatch
        importButton.tap()
        
        let confirmButton = app.alerts.buttons.element(boundBy: 1) // "Import" or "Replace"
        if confirmButton.waitForExistence(timeout: 2) {
            confirmButton.tap()
        }

        navigate(to: .teamGrid)
        let postPersonCount = app.buttons.matching(identifier: personName).count
        XCTAssertEqual(postPersonCount, 1, "Import should have restored the deleted person.")
    }
    
    func testDataPersistenceAfterImport() throws {
        let _ = createUniqueTestPerson()
        navigate(to: .teamGrid)
        navigate(to: .shareImport)
        app.buttons["share.import.import.button"].firstMatch.tap()
        let confirm = app.alerts.buttons.element(boundBy: 1)
        if confirm.exists { confirm.tap() }
        navigate(to: .teamGrid)
        let initialCount = app.buttons.matching(NSPredicate(format: "identifier == 'person.card'")).count
        XCTAssertGreaterThan(initialCount, 0, "Data should exist before terminate")
        app.terminate()
        app.launch()
        navigate(to: .teamGrid)
        let postLaunchCount = app.buttons.matching(NSPredicate(format: "identifier == 'person.card'")).count
        XCTAssertEqual(postLaunchCount, initialCount, "Data should persist across app launches")
    }
}
