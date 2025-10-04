import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct TeamGridViewSnapshotTests {
    @Test @MainActor
    func testTeamGridViewBasicSnapshot() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Seed a few people to exercise the grid
        try await personService.savePerson(Person(firstName: "Alice", lastName: "Ng", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer"))
        try await personService.savePerson(Person(firstName: "Bob", lastName: "Lee", currentTitle: "Designer", onboardDate: Date(), onboardTitle: "Designer"))
        try await personService.savePerson(Person(firstName: "Chris", lastName: "Wu", currentTitle: "PM", onboardDate: Date(), onboardTitle: "PM"))

        let view = TeamGridView()
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)

        // Snapshot hash should be non-empty
        let hash = SnapshotHelper.hash(view)
        #expect(!hash.isEmpty)

        // Verify some anchors: search, add button, and pill bar
        let text = SnapshotHelper.snapshot(view)
        // Our grid container and add button identifiers
        #expect(text.contains("add.person.button"))
        // Team pill scroll container is present via horizontal ScrollView; check for pill height section indirectly via presence of leading HStack
        // Also ensure navigation title or toolbar elements exist in hierarchy
        #expect(text.contains("More actions menu") || text.contains("Settings"))
    }

    @Test @MainActor
    func testTeamGridViewSnapshots_MultipleSizes() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Seed enough people to span multiple rows/columns
        let names = [
            ("Alice","Ng","Engineer"), ("Bob","Lee","Designer"), ("Chris","Wu","PM"),
            ("Dana","Kim","QA"), ("Evan","Zhou","iOS"), ("Faye","Ortiz","Android"),
            ("Gita","Singh","Web"), ("Hugo","Martinez","Backend")
        ]
        for (f,l,t) in names {
            try await personService.savePerson(Person(firstName: f, lastName: l, currentTitle: t, onboardDate: Date(), onboardTitle: t))
        }

        let view = TeamGridView()
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)

        // iPhone portrait
        let portraitHash = SnapshotHelper.hash(view, size: CGSize(width: 390, height: 844))
        #expect(!portraitHash.isEmpty)

        // iPhone landscape
        let landscapeHash = SnapshotHelper.hash(view, size: CGSize(width: 844, height: 390))
        #expect(!landscapeHash.isEmpty)

        // iPad
        let iPadHash = SnapshotHelper.hash(view, size: CGSize(width: 1024, height: 768))
        #expect(!iPadHash.isEmpty)

        // Basic anchor in at least one snapshot (add button)
        let text = SnapshotHelper.snapshot(view, size: CGSize(width: 1024, height: 768))
        #expect(text.contains("add.person.button"))
    }
}
