import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct ShareExportViewSnapshotTests {
    @Test @MainActor
    func testShareExportViewInitialSnapshot() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Seed minimal data
        try await personService.savePerson(Person(firstName: "A", lastName: "User", currentTitle: "Dev", onboardDate: Date(), onboardTitle: "Dev"))
        try await teamService.saveTeam(Team(name: "Alpha", color: .blue))

        let view = ShareExportView()
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)

        // Compute snapshot hash
        let hash = SnapshotHelper.hash(view)
        // Basic smoke assertion: non-empty hash
        #expect(!hash.isEmpty)
        
        // Also produce plain snapshot text for anchor checks
        let text = SnapshotHelper.snapshot(view)
        // Verify presence of key accessibility identifiers
        #expect(text.contains("share.export.scope.picker"))
        #expect(text.contains("share.export.settings.includeSettings"))
        #expect(text.contains("share.export.settings.prettyPrint"))
        #expect(text.contains("share.export.integrity.section") || text.contains("No export built"))
        #expect(text.contains("share.export.share.button"))
    }
}
