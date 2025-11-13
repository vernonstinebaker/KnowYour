import XCTest

final class ExportImportCycleUITests: KnowYourTeamUITestBase {

    func testExportThenImportMerge() throws {
        _ = createUniqueTestPerson()
        _ = createUniqueTestTeam()
        navigate(to: .shareExport)
        verifyExportCounts(people: 1, teams: 1)
        let shareButton = app.buttons["share.export.share.button"].firstMatch
        shareButton.tap()
        #if os(iOS)
//            saveExportViaShareSheet()
        #endif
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
        XCTAssertGreaterThanOrEqual(postPersonCount, 1, "Merge should not reduce existing people count")
    }

    func testExportThenImportReplace() throws {
        let personName = createUniqueTestPerson()
        XCTAssertEqual(app.buttons.matching(identifier: personName).count, 1, "Initial person count should be 1")

        navigate(to: .shareExport)
        verifyExportCounts(people: 1, teams: 0)

        // We no longer rely on Files UI here; ExportUITests covers the Share UI.
        // This test focuses on the replace import behavior using the app's import flow.
        let doneButton = app.buttons["Done"].firstMatch
        XCTAssertTrue(doneButton.waitForExistence(timeout: UITestTimeout.standard), "Done button should be available")
        doneButton.tap()

        // Delete the person to prepare for replace-import
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: UITestTimeout.standard), "Person card should exist before delete")

        let selectButton = app.buttons[AccessibilityIdentifiers.enterSelectionMode]
        XCTAssertTrue(selectButton.waitForExistence(timeout: UITestTimeout.standard), "Select button should be displayed")
        selectButton.tap()

        personCard.tap()

        let deleteButton = app.buttons[AccessibilityIdentifiers.deleteSelectedPeople]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: UITestTimeout.standard), "Delete selected people button should exist")
        deleteButton.tap()

        let confirmDeleteButton = app.alerts[AccessibilityIdentifiers.deleteSelectedAlert].buttons[AccessibilityIdentifiers.deleteButton]
        XCTAssertTrue(confirmDeleteButton.waitForExistence(timeout: UITestTimeout.standard), "Delete confirmation button should exist")
        confirmDeleteButton.tap()

        XCTAssertEqual(app.buttons.matching(identifier: personName).count, 0, "Person should be deleted before import.")

        // Navigate to import UI and use replace strategy against the most recent available export source
        navigate(to: .shareImport)

        let strategyPicker = app.segmentedControls["share.import.strategy.picker"].firstMatch
        XCTAssertTrue(strategyPicker.waitForExistence(timeout: UITestTimeout.standard), "Strategy picker should appear")
        strategyPicker.buttons.element(boundBy: 1).tap() // "Replace" strategy

        let importButton = app.buttons["share.import.import.button"].firstMatch
        XCTAssertTrue(importButton.waitForExistence(timeout: UITestTimeout.standard), "Import button should exist")
        importButton.tap()

        let confirmButton = app.alerts.buttons.element(boundBy: 1) // "Import" or "Replace"
        if confirmButton.waitForExistence(timeout: UITestTimeout.standard) {
            confirmButton.tap()
        }

        navigate(to: .teamGrid)
        let postPersonCount = app.buttons.matching(identifier: personName).count
        XCTAssertEqual(postPersonCount, 1, "Import should have restored the deleted person using replace strategy.")
    }

    func testDataPersistenceAfterImport() throws {
        _ = createUniqueTestPerson()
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
