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

        let view = ShareExportView(personService: personService, teamService: teamService, settingsService: settingsService, onDismiss: {})

        // Compute snapshot hash
        let hash = SnapshotHelper.hash(view)
        // Basic smoke assertion: non-empty hash
        #expect(!hash.isEmpty)
        
        // Also produce plain snapshot text for anchor checks
        let text = SnapshotHelper.snapshot(view)
        // Verify presence of key accessibility identifiers
        #expect(text.contains("share.export.scope.pills"))
        #expect(text.contains("share.export.settings.includeSettings"))
        #expect(text.contains("share.export.integrity.section") || text.contains("No export built"))
        #expect(text.contains("share.export.share.button"))
    }

    @Test @MainActor
    func testShareExportViewWithPrebuiltExportSnapshot() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Seed deterministic sample data
        let team = Team(name: "Alpha", color: .blue)
        try await teamService.saveTeam(team)
        let p1 = Person(firstName: "Ada", lastName: "Lovelace", currentTitle: "Engineer", onboardDate: Date(timeIntervalSince1970: 0), onboardTitle: "Engineer")
        let p2 = Person(firstName: "Grace", lastName: "Hopper", currentTitle: "Captain", onboardDate: Date(timeIntervalSince1970: 1), onboardTitle: "Captain")
        try await personService.savePerson(p1)
        try await personService.savePerson(p2)

        // Build export synchronously for test
        let export = try await DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
            .buildExport(options: .init(scope: .all, includeSettings: true, prettyPrint: false))

        // Inject prebuilt export so integrity section renders immediately
        let view = ShareExportView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService,
            onDismiss: {},
            initialScope: .all,
            preloadedExport: export
        )

        let text = SnapshotHelper.snapshot(view)
        #expect(text.contains("share.export.integrity.people"))
        #expect(text.contains("share.export.integrity.teams"))
        // checksum display removed from UI
    }
}
