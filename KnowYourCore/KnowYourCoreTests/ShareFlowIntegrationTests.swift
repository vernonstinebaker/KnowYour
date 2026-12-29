import Foundation
@testable import KnowYourCore
import SwiftData
import Testing

@MainActor
struct ShareFlowIntegrationTests {
    /// Helper to build service graph with seeded data
    private func makeServicesWithData() async throws
        -> (PersonService, TeamService, SettingsService, DataExportService)
    {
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

        // Seed with test data
        let person1 = PersonFactory.make(first: "Alice", last: "Zephyr", title: "Engineer")
        let person2 = PersonFactory.make(first: "Bob", last: "Yellow", title: "Designer")
        let person3 = PersonFactory.make(first: "Charlie", last: "Xray", title: "Manager")
        try await personService.savePerson(person1)
        try await personService.savePerson(person2)
        try await personService.savePerson(person3)

        let team1 = TeamFactory.make(name: "Engineering", color: .blue)
        let team2 = TeamFactory.make(name: "Leadership", color: .green)
        _ = teamService.addTeam(team1)
        _ = teamService.addTeam(team2)

        try teamService.addPersonToTeam(personId: person1.id, teamId: team1.id)
        try teamService.addPersonToTeam(personId: person2.id, teamId: team1.id)
        try teamService.addPersonToTeam(personId: person3.id, teamId: team2.id)

        return (personService, teamService, settingsService, exportService)
    }

    @Test func fullExportImportRoundTripMerge() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithData()

        // Initial state
        #expect(personService.people.count == 3)
        #expect(teamService.teams.count == 2)

        // Export full data
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.people.count == 3)
        #expect(export.teams.count == 2)
        #expect(export.validateIntegrity())

        // Create share content and get JSON
        _ = try exportService.createShareContent(export: export)
        let jsonData = try exportService.exportAsJSON(export)

        // Simulate import from JSON (merge strategy)
        let importedExport = try await exportService.importFromJSON(jsonData)
        #expect(importedExport.validateIntegrity())
        #expect(importedExport.peopleCount == 3)
        #expect(importedExport.teamsCount == 2)

        try await exportService.importAndApplyData(importedExport, mergeStrategy: .merge)

        // After merge, data should be duplicated (since IDs are preserved)
        #expect(personService.people.count == 3) // Same people, no duplicates
        #expect(teamService.teams.count == 2) // Same teams
    }

    @Test func fullExportImportRoundTripReplace() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithData()

        // Initial state
        #expect(personService.people.count == 3)
        #expect(teamService.teams.count == 2)

        // Export full data
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.people.count == 3)
        #expect(export.teams.count == 2)

        // Create share content and get JSON
        _ = try exportService.createShareContent(export: export)
        let jsonData = try exportService.exportAsJSON(export)

        // Simulate import from JSON (replace strategy)
        let importedExport = try await exportService.importFromJSON(jsonData)
        #expect(importedExport.validateIntegrity())

        try await exportService.importAndApplyData(importedExport, mergeStrategy: .replace)

        // After replace, data should be identical
        #expect(personService.people.count == 3)
        #expect(teamService.teams.count == 2)
        #expect(personService.people.contains { $0.firstName == "Alice" })
        #expect(teamService.teams.contains { $0.name == "Engineering" })
    }

    @Test func teamExportImportRoundTrip() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithData()

        let engineeringTeam = try #require(teamService.teams.first { $0.name == "Engineering" })

        // Export team data
        let teamExport = try await exportService.buildExport(options: .init(scope: .team(engineeringTeam.id)))
        #expect(teamExport.people.count == 2) // Alice and Bob
        #expect(teamExport.teams.count == 1) // Engineering team
        #expect(teamExport.validateIntegrity())

        // Create share content and get JSON
        _ = try exportService.createShareContent(export: teamExport)
        let jsonData = try exportService.exportAsJSON(teamExport)

        // Simulate import from JSON (merge strategy)
        let importedExport = try await exportService.importFromJSON(jsonData)
        #expect(importedExport.validateIntegrity())
        #expect(importedExport.peopleCount == 2)
        #expect(importedExport.teamsCount == 1)

        try await exportService.importAndApplyData(importedExport, mergeStrategy: .merge)

        // After merge, should have original 3 people + 2 more (duplicates handled)
        #expect(personService.people.count == 3) // IDs preserved, no duplicates
        #expect(teamService.teams.count == 2) // Original teams still there
    }

    @Test func shareContentIntegrityValidation() async throws {
        let (_, _, _, exportService) = try await makeServicesWithData()

        let export = try await exportService.buildExport(options: .init(scope: .all))
        let shareContent = try exportService.createShareContent(export: export)

        // Verify share content has expected integrity data
        #expect(shareContent.text.contains("3 people"))
        #expect(shareContent.text.contains("2 teams"))
        #expect(shareContent.fileName.hasPrefix("KnowYourTeam-Export-"))
        #expect(shareContent.fileName.hasSuffix(".json"))
        // Note: fileURL may be nil if temp file creation fails, but integrity data should still be valid

        // Verify JSON can be parsed back
        let jsonData = try exportService.exportAsJSON(export)
        let parsedExport = try await exportService.importFromJSON(jsonData)
        #expect(parsedExport.validateIntegrity())
        #expect(parsedExport.checksum == export.checksum)
    }

    @Test func crossPlatformJSONCompatibility() async throws {
        let (_, _, _, exportService) = try await makeServicesWithData()

        let export = try await exportService.buildExport(options: .init(scope: .all))

        // Test both pretty printed and compact JSON
        let prettyJSON = try exportService.exportAsJSON(export, prettyPrinted: true)
        let compactJSON = try exportService.exportAsJSON(export, prettyPrinted: false)

        // Both should import successfully and produce identical results
        let prettyImport = try await exportService.importFromJSON(prettyJSON)
        let compactImport = try await exportService.importFromJSON(compactJSON)

        #expect(prettyImport.validateIntegrity())
        #expect(compactImport.validateIntegrity())
        #expect(prettyImport.checksum == compactImport.checksum)
        #expect(prettyImport.peopleCount == compactImport.peopleCount)
        #expect(prettyImport.teamsCount == compactImport.teamsCount)
    }

    @Test func importWithSettingsIncluded() async throws {
        let (_, _, settingsService, exportService) = try await makeServicesWithData()

        // Modify settings
        let settings = settingsService.settings
        settings.notificationSettings.isEnabled = true
        try await settingsService.saveSettings()

        // Export with settings
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.settings != nil)

        let jsonData = try exportService.exportAsJSON(export)
        let importedExport = try await exportService.importFromJSON(jsonData)

        // Import with replace to test settings restoration
        try await exportService.importAndApplyData(importedExport, mergeStrategy: .replace)

        let restoredSettings = settingsService.settings
        #expect(restoredSettings.notificationSettings.isEnabled == true)
    }
}
