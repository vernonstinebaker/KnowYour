import XCTest
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
class ShareImportViewSnapshotTests: XCTestCase {
    func testShareImportViewInitialAccessibility() async throws {
        let view = ShareImportView()
        let identifiers = AccessibilityProbe.identifiers(of: view)
        
        // Should surface file selection section identifiers when no data is preloaded
        XCTAssertTrue(identifiers.contains("share.import.file.section"))
        XCTAssertTrue(identifiers.contains("share.import.file.picker"))
        // Strategy section should not appear before data is loaded
        XCTAssertFalse(identifiers.contains("share.import.strategy.section"))
    }

    func testShareImportViewWithPreloadedDataAccessibility() async throws {
        // Build a small, valid export using SampleDataProvider
        let export = SampleDataProvider.createSampleDataExport()
        
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        
        let view = ShareImportView(preloadedImport: export)
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)
        
        let identifiers = AccessibilityProbe.identifiers(of: view)
        
        // Core sections should be present with preloaded data
        XCTAssertTrue(identifiers.contains("share.import.preview.section"))
        XCTAssertTrue(identifiers.contains("share.import.integrity.section"))
        XCTAssertTrue(identifiers.contains("share.import.impact.section"))
        XCTAssertTrue(identifiers.contains("share.import.integrity.status"))
        XCTAssertTrue(identifiers.contains("share.import.import.button"))
    }
}
