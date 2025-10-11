import XCTest
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
class ShareImportViewSnapshotTests: XCTestCase {
    func testShareImportViewInitialAccessibility() async throws {
        // Create test data for ShareImportView
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        
        let testData = TeamDataExport(people: [], teams: [])
        let view = ShareImportView(importData: testData)
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)
        let identifiers = AccessibilityProbe.identifiers(of: view)

        // Should surface import UI identifiers
        XCTAssertTrue(identifiers.contains("share.import.strategy.section"))
        XCTAssertTrue(identifiers.contains("share.import.preview.section"))
    }

    func testShareImportViewWithDataAccessibility() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        
        let export = try await TestDataFactory.createSampleExport()
        let view = ShareImportView(importData: export)
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)
        let identifiers = AccessibilityProbe.identifiers(of: view)

        // Should surface import UI identifiers
        XCTAssertTrue(identifiers.contains("share.import.strategy.section"))
        XCTAssertTrue(identifiers.contains("share.import.preview.section"))
        XCTAssertTrue(identifiers.contains("share.import.integrity.section"))
        XCTAssertTrue(identifiers.contains("share.import.impact.section"))
    }

    func testShareImportViewShowsImportButton() throws {
        // Provide environment objects to avoid missing dependency crashes
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        let testData = TeamDataExport(people: [], teams: [])
        let view = ShareImportView(importData: testData)
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)

        let identifiers = AccessibilityProbe.identifiers(of: view)

        XCTAssertTrue(identifiers.contains("share.import.strategy.section"))
        XCTAssertTrue(identifiers.contains("share.import.import.button"))
    }
}
