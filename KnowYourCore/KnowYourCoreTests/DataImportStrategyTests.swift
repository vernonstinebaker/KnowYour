import Foundation
@testable import KnowYourCore
import SwiftData
import Testing

@MainActor
struct DataImportStrategyTests {
    private func makeServices() throws -> (PersonService, TeamService, SettingsService, DataExportService) {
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

    @Test func importReplaceOverwritesData() async throws {
        let (personService, teamService, _, exportService) = try makeServices()
        // Seed original
        let original = PersonFactory.make(first: "Original", last: "User", title: "Eng")
        try await personService.savePerson(original)
        let teamA = TeamFactory.make(name: "Alpha")
        teamService.addTeam(teamA)

        // Build new export containing different person & team
        let newPerson = PersonFactory.make(first: "New", last: "Person", title: "Designer")
        let newTeam = TeamFactory.make(name: "Beta")
        let export = TeamDataExport(
            people: [PersonDTO(model: newPerson)],
            teams: [TeamDTO(model: newTeam)],
            settings: nil
        )

        try await exportService.importAndApplyData(export, mergeStrategy: .replace)
        // After replace, expect only new person & team present (original removed)
        #expect(personService.people.contains { $0.firstName == "New" })
        #expect(!personService.people.contains { $0.firstName == "Original" })
        #expect(teamService.teams.contains { $0.name == "Beta" })
        #expect(!teamService.teams.contains { $0.name == "Alpha" })
    }

    @Test func importMergePreservesExistingAndAddsNew() async throws {
        let (personService, teamService, _, exportService) = try makeServices()
        // Seed existing
        let existing = PersonFactory.make(first: "Existing", last: "User", title: "Eng")
        try await personService.savePerson(existing)
        let teamA = TeamFactory.make(name: "Alpha")
        teamService.addTeam(teamA)

        // Export containing new + existing (with updated title) + new team
        var updatedExisting = existing
        updatedExisting.currentTitle = "Senior Eng"
        let newPerson = PersonFactory.make(first: "New", last: "Joiner", title: "Designer")
        let newTeam = TeamFactory.make(name: "Beta")
        let export = TeamDataExport(
            people: [PersonDTO(model: updatedExisting), PersonDTO(model: newPerson)],
            teams: [TeamDTO(model: newTeam)],
            settings: nil
        )
        try await exportService.importAndApplyData(export, mergeStrategy: .merge)

        // Existing retained & updated
        #expect(personService.people.contains { $0.id == existing.id && $0.currentTitle == "Senior Eng" })
        // New added
        #expect(personService.people.contains { $0.firstName == "New" })
        // Original team + new team present
        #expect(teamService.teams.contains { $0.name == "Alpha" })
        #expect(teamService.teams.contains { $0.name == "Beta" })
    }
}
