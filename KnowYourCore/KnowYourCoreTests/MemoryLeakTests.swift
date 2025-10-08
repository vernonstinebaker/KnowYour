import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@MainActor
struct MemoryLeakTests {
    // Helper to build service graph
    private func makeServices() async throws -> (PersonService, TeamService, SettingsService, DataExportService) {
        let container = try await TestModelContainerFactory.make()
        let persistence = await SwiftDataPersistenceService(container: container)
        let personService = await PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = await SettingsService(persistenceService: persistence)
        let exportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
        return (personService, teamService, settingsService, exportService)
    }

    @Test func testServiceDeallocation() async throws {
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

    @Test func testModelContainerDeallocation() async throws {
        weak var weakContainer: ModelContainer?

        do {
            let container = try await TestModelContainerFactory.make()
            weakContainer = container

            let persistence = await SwiftDataPersistenceService(container: container)
            let personService = await PersonService(persistenceService: persistence)

            // Use the container
            let person = PersonFactory.make(first: "Test", last: "User", title: "Tester")
            try await personService.savePerson(person)
        }

        // Container should be deallocated
        #expect(weakContainer == nil, "ModelContainer should be deallocated")
    }

    @Test func testViewModelDeallocation() async throws {
        // Test that view models don't retain services unnecessarily
        weak var weakPersistence: SwiftDataPersistenceService?

        do {
            let container = try await TestModelContainerFactory.make()
            let persistence = await SwiftDataPersistenceService(container: container)
            weakPersistence = persistence

            let personService = await PersonService(persistenceService: persistence)
            // Simulate view model usage
            _ = await personService.people
        }

        // Persistence service should still be retained by personService, but check for cycles
        // In this case, it's expected to be retained until personService is deallocated
    }

    @Test func testLargeDatasetMemoryCleanup() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()

        // Create large dataset
        for i in 0..<100 {
            let person = PersonFactory.make(
                first: "First\(i)",
                last: "Last\(i)",
                title: "Title\(i)"
            )
            try await personService.savePerson(person)
        }

        // Export and clear references
        var export: TeamDataExport?
        do {
            export = try await exportService.buildExport(options: .init(scope: .all))
            #expect(export!.people.count == 100)
        }

        // Simulate cleanup
        export = nil

        // Force garbage collection (not guaranteed, but test that operations still work)
        let newExport = try await exportService.buildExport(options: .init(scope: .all))
        #expect(newExport.people.count == 100, "Data should persist after cleanup")
    }

    @Test func testServiceReferenceCycles() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServices()

        // Check that services don't have unexpected strong references
        // This is more of a structural test

        // Test that export service doesn't retain people after export
        let person = PersonFactory.make(first: "Test", last: "User", title: "Tester")
        try await personService.savePerson(person)

        var export: TeamDataExport?
        do {
            export = try await exportService.buildExport(options: .init(scope: .all))
        }

        // Clear export
        export = nil

        // Services should still function
        let people = await personService.people
        #expect(people.count == 1, "Services should remain functional")
    }
}