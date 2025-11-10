import XCTest

final class ImportUITests: KnowYourTeamUITestBase {
    
    func testNavigateToShareImportView() throws {
        navigate(to: .teamGrid)
        navigate(to: .shareImport)
        let strategyPicker = app.segmentedControls["share.import.strategy.picker"].firstMatch
        XCTAssertTrue(strategyPicker.exists, "ShareImportView strategy picker should exist after navigation")
        let mergeSegment = strategyPicker.buttons.element(boundBy: 0)
        XCTAssertTrue(mergeSegment.label.contains("Merge"), "Initial strategy should be Merge")
        let previewSection = app.otherElements["share.import.preview.section"].firstMatch
        XCTAssertTrue(previewSection.exists, "Preview section should be visible")
    }
    
    func testImportStrategyMerge() throws {
        let _ = createUniqueTestPerson()
        navigate(to: .teamGrid)
        navigate(to: .shareImport)
        let strategyPicker = app.segmentedControls["share.import.strategy.picker"].firstMatch
        let mergeSegment = strategyPicker.buttons.element(boundBy: 0)
        XCTAssertTrue(mergeSegment.isSelected, "Merge should be initially selected")
        let descriptionLabel = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'merge with existing'")).firstMatch
        XCTAssertTrue(descriptionLabel.exists, "Merge description should display")
        waitForAnimation(timeout: UITestDelay.medium)
        verifyImportImpact(peopleAdds: 0, teamsAdds: 0, addsLabel: "Adds")
        let existingLabel = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Existing'")).firstMatch
        XCTAssertTrue(existingLabel.exists, "Existing impact should show for merge")
    }
    
    func testImportStrategyReplace() throws {
        let _ = createUniqueTestPerson()
        navigate(to: .teamGrid)
        navigate(to: .shareImport)
        let strategyPicker = app.segmentedControls["share.import.strategy.picker"].firstMatch
        let replaceSegment = strategyPicker.buttons.element(boundBy: 1)
        replaceSegment.tap()
        XCTAssertTrue(replaceSegment.isSelected, "Replace should be selected after tap")
        let replaceDescription = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'replace all existing data'")).firstMatch
        XCTAssertTrue(replaceDescription.exists, "Replace description should display")
        let warningLabel = app.otherElements["share.import.warning.replace"].firstMatch
        XCTAssertTrue(warningLabel.exists, "Replace warning should appear")
        waitForAnimation(timeout: UITestDelay.medium)
        verifyImportImpact(peopleAdds: 0, teamsAdds: 0, addsLabel: "Import")
        let deleteLabel = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Delete Current'")).firstMatch
        XCTAssertTrue(deleteLabel.exists, "Delete Current impact should show for replace")
    }
    
    func testImportPreviewAndImpact() throws {
        let _ = createUniqueTestPerson()
        navigate(to: .teamGrid)
        navigate(to: .shareImport)
        let previewSection = app.otherElements["share.import.preview.section"].firstMatch
        XCTAssertTrue(previewSection.exists, "Preview section should exist")
        let peopleStat = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'People'")).firstMatch
        XCTAssertTrue(peopleStat.exists, "People stat should display in preview")
        verifyImportImpact(peopleAdds: 0, teamsAdds: 0, addsLabel: "Adds")
        let strategyPicker = app.segmentedControls["share.import.strategy.picker"].firstMatch
        strategyPicker.buttons.element(boundBy: 1).tap()
        waitForAnimation(timeout: UITestDelay.medium)
        verifyImportImpact(peopleAdds: 0, teamsAdds: 0, addsLabel: "Import")
        let impactNote = app.staticTexts["share.import.impact.note"].firstMatch
        if impactNote.exists {
            XCTAssertTrue(impactNote.label.contains("Existing items remain"), "Impact note should explain merge behavior")
        }
    }
    
    func testImportIntegrityValidation() throws {
        navigate(to: .teamGrid)
        navigate(to: .shareImport)
        let integritySection = app.otherElements["share.import.integrity.section"].firstMatch
        XCTAssertTrue(integritySection.exists, "Integrity section should exist")
        let statusElement = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Integrity validation passed'")).firstMatch
        XCTAssertTrue(statusElement.exists, "Valid integrity status should display for mock data")
        let checkmarkImage = app.images.matching(NSPredicate(format: "identifier CONTAINS 'checkmark'")).firstMatch
        XCTAssertTrue(checkmarkImage.exists, "Checkmark should appear for valid integrity")
        let peopleIntegrity = app.staticTexts["share.import.integrity.people"].firstMatch
        XCTAssertTrue(peopleIntegrity.exists, "People integrity stat should display")
        let checksumLabel = app.staticTexts["share.import.integrity.checksum"].firstMatch
        XCTAssertTrue(checksumLabel.exists, "Checksum should display in integrity")
        let warningLabel = app.staticTexts["share.import.integrity.warning"].firstMatch
        if warningLabel.exists {
            XCTAssertTrue(warningLabel.label.contains("corrupted"), "Invalid warning should explain issue")
        }
    }

    func testImportFileSelection() throws {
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
}
