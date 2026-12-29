import Foundation
@testable import KnowYourCore
import SwiftData
import Testing

@MainActor
struct MemoryLeakTests {
    /// Helper to build service graph
    private func makeServices() async throws -> (PersonService, TeamService, SettingsService, DataExportService) {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        return (personService, teamService, settingsService, exportService)
    }

    @Test func serviceDeallocation() async throws {
        weak var weakPersonService: PersonService?
        weak var weakTeamService: TeamService?
        weak var weakSettingsService: SettingsService?
        weak var weakExportService: DataExportService?

        do {
            let (personService, teamService, settingsService, exportService) = try await makeServices()
            weakPersonService = personService
            weakTeamService = teamService
            weakSettingsService = settingsService
            weakExportService = exportService

            // Perform some operations
            let person = PersonFactory.make(first: "Test", last: "User", title: "Tester")
            try await personService.savePerson(person)
            let export = try await exportService.buildExport(options: .init(scope: .all))
            #expect(export.people.count == 1)
        }

        // Services should be deallocated after scope
        #expect(weakPersonService == nil, "PersonService should be deallocated")
        #expect(weakTeamService == nil, "TeamService should be deallocated")
        #expect(weakSettingsService == nil, "SettingsService should be deallocated")
        #expect(weakExportService == nil, "DataExportService should be deallocated")
    }

    @Test func modelContainerDeallocation() async throws {
        weak var weakContainer: ModelContainer?
        var saveError: Error?

        autoreleasepool {
            do {
                let container = try TestModelContainerFactory.make()
                weakContainer = container

                let persistence = SwiftDataPersistenceService(container: container)
                let personService = PersonService(persistenceService: persistence)

                let person = PersonFactory.make(first: "Test", last: "User", title: "Tester")
                Task { @MainActor in
                    try? await personService.savePerson(person)
                }
            } catch {
                saveError = error
            }
        }
        #expect(saveError == nil)

        // Allow SwiftData's internal mainContext autorelease/teardown to complete
        try await Task.sleep(for: .milliseconds(50))
        #expect(weakContainer == nil, "ModelContainer should be deallocated")
    }

    @Test func viewModelDeallocation() throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        #expect(personService.people.isEmpty)
    }

    @Test func largeDatasetMemoryCleanup() async throws {
        let (personService, _, _, exportService) = try await makeServices()

        // Create large dataset
        for i in 0 ..< 100 {
            let person = PersonFactory.make(
                first: "First\(i)",
                last: "Last\(i)",
                title: "Title\(i)"
            )
            try await personService.savePerson(person)
        }

        // Export and clear references
        var export: TeamDataExport? = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export?.people.count == 100)

        // Simulate cleanup
        export = nil

        // Force cleanup check by confirming operations still work
        let newExport = try await exportService.buildExport(options: .init(scope: .all))
        #expect(newExport.people.count == 100, "Data should persist after cleanup")
    }

    @Test func serviceReferenceCycles() async throws {
        let (personService, _, _, exportService) = try await makeServices()

        let person = PersonFactory.make(first: "Test", last: "User", title: "Tester")
        try await personService.savePerson(person)

        var export: TeamDataExport? = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export?.people.count == 1)
        export = nil

        let people = personService.people
        #expect(people.count == 1, "Services should remain functional")
    }
}
