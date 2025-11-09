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
        navigate(to: .teamGrid)
    }
    
    func testExportScopeSelectionTeam() throws {
        let testTeam = createUniqueTestTeam(baseName: "TestTeam")
        let testPerson = createUniqueTestPerson(firstName: "TeamMember", jobTitle: "Engineer")
        addPersonToTeam(personName: testPerson, teamName: testTeam)
        navigate(to: .teamGrid)
        navigate(to: .shareExport)
        verifyExportCounts(people: 1, teams: 1)
        let teamScope = app.buttons["share.export.scope.team"].firstMatch
        XCTAssertTrue(teamScope.exists, "Team scope pill should exist")
        teamScope.tap()
        verifyExportCounts(people: 1, teams: 1)
        XCTAssertTrue(teamScope.isSelected, "Team scope should be selected after tap")
    }
    
    func testExportSettingsToggles() throws {
        seedMinimumPeople()
        navigate(to: .shareExport)
        let includeToggle = app.switches["share.export.settings.include"].firstMatch
        let initialInclude = includeToggle.value as? String == "1"
        includeToggle.tap()
        let newInclude = includeToggle.value as? String == "1"
        XCTAssertNotEqual(initialInclude, newInclude, "Include settings toggle should change state")
        let prettyToggle = app.switches["share.export.settings.pretty"].firstMatch
        let initialPretty = prettyToggle.value as? String == "1"
        prettyToggle.tap()
        let newPretty = prettyToggle.value as? String == "1"
        XCTAssertNotEqual(initialPretty, newPretty, "Pretty print toggle should change state")
        waitForAnimation(timeout: UITestDelay.long)
        let shareButton = app.buttons["share.export.share.button"].firstMatch
        XCTAssertTrue(shareButton.isEnabled, "Share button should remain enabled after settings change")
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
        let checksumLabel = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Checksum'")).firstMatch
        XCTAssertTrue(checksumLabel.exists, "Checksum should be displayed for integrity")
    }
    
    func testExportShareButton() throws {
        seedMinimumPeople()
        navigate(to: .shareExport)
        let includeToggle = app.switches["share.export.settings.include"].firstMatch
        includeToggle.tap()
        waitForAnimation(timeout: UITestDelay.long)
        let shareButton = app.buttons["share.export.share.button"].firstMatch
        XCTAssertTrue(shareButton.isEnabled, "Share button should enable with configured export")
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
    }
}
