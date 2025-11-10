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
        let _ = createUniqueTestPerson()
        let initialPersonCount = app.buttons.matching(NSPredicate(format: "identifier == 'person.card'")).count
        XCTAssertEqual(initialPersonCount, 1, "Initial person count should be 1")
        navigate(to: .shareExport)
        verifyExportCounts(people: 1, teams: 1)
        app.buttons["share.export.share.button"].firstMatch.tap()
        navigate(to: .teamGrid)
        navigate(to: .shareImport)
        let strategyPicker = app.segmentedControls["share.import.strategy.picker"].firstMatch
        strategyPicker.buttons.element(boundBy: 1).tap()
        verifyImportImpact(peopleAdds: 0, teamsAdds: 0, addsLabel: "Import")
        let importButton = app.buttons["share.import.import.button"].firstMatch
        importButton.tap()
        let confirmButton = app.alerts.buttons.element(boundBy: 1)
        if confirmButton.exists { confirmButton.tap() }
        waitForAnimation(timeout: UITestDelay.long)
        navigate(to: .teamGrid)
        let postPersonCount = app.buttons.matching(NSPredicate(format: "identifier == 'person.card'")).count
        XCTAssertEqual(postPersonCount, 0, "Replace should clear existing data")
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
