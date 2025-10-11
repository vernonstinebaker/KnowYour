import XCTest
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class ImportFlowViewTests: XCTestCase {
    func testImportFlowInitialIdentifiers_NoInstructionsOrButton() throws {
        // Set up environment objects
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        let view = ImportFlowView()
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)

        let identifiers = AccessibilityProbe.identifiers(of: view)

        XCTAssertTrue(identifiers.contains("import.flow.container"))
        XCTAssertFalse(identifiers.contains("import.flow.instructions"))
        XCTAssertFalse(identifiers.contains("import.flow.choose.button"))
    }
}
