import XCTest
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class ImportFlowViewTests: XCTestCase {
    func testShareImportViewBasicIdentifiers() throws {
        // Set up environment objects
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

        // Should show import UI with strategy selection
        XCTAssertTrue(identifiers.contains("share.import.strategy.section"))
        XCTAssertTrue(identifiers.contains("share.import.preview.section"))
    }
}
