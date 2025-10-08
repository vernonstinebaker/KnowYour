import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@MainActor
struct ShareFlowIntegrationTests {
    // Helper to build service graph with seeded data
    private func makeServicesWithData() async throws -> (PersonService, TeamService, SettingsService, DataExportService) {
        let container = try await TestModelContainerFactory.make()
        let persistence = await SwiftDataPersistenceService(container: container)
        let personService = await PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = await SettingsService(persistenceService: persistence)
        let exportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)

        // Seed with test data
        let p1 = PersonFactory.make(first: "Alice", last: "Zephyr", title: "Engineer")
        let p2 = PersonFactory.make(first: "Bob", last: "Yellow", title: "Designer")
        let p3 = PersonFactory.make(first: "Charlie", last: "Xray", title: "Manager")
        try await personService.savePerson(p1)
        try await personService.savePerson(p2)
        try await personService.savePerson(p3)

        let team1 = TeamFactory.make(name: "Engineering", color: .blue, members: [p1.id, p2.id])
        let team2 = TeamFactory.make(name: "Leadership", color: .green, members: [p3.id])
        teamService.addTeam(team1)
        teamService.addTeam(team2)

        return (personService, teamService, settingsService, exportService)
    }

    @Test func testFullExportImportRoundTripMerge() async throws {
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
        let shareContent = try exportService.createShareContent(export: export)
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

    @Test func testFullExportImportRoundTripReplace() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithData()

        // Initial state
        #expect(personService.people.count == 3)
        #expect(teamService.teams.count == 2)

        // Export full data
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.people.count == 3)
        #expect(export.teams.count == 2)

        // Create share content and get JSON
        let shareContent = try exportService.createShareContent(export: export)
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

    @Test func testTeamExportImportRoundTrip() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithData()

        let engineeringTeam = try #require(teamService.teams.first { $0.name == "Engineering" })

        // Export team data
        let teamExport = try await exportService.buildExport(options: .init(scope: .team(engineeringTeam.id)))
        #expect(teamExport.people.count == 2) // Alice and Bob
        #expect(teamExport.teams.count == 1) // Engineering team
        #expect(teamExport.validateIntegrity())

        // Create share content and get JSON
        let shareContent = try exportService.createShareContent(export: teamExport)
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

    @Test func testShareContentIntegrityValidation() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithData()

        let export = try await exportService.buildExport(options: .init(scope: .all))
        let shareContent = try exportService.createShareContent(export: export)

        // Verify share content has expected integrity data
        #expect(shareContent.text.contains("3 people"))
        #expect(shareContent.text.contains("2 teams"))
        #expect(shareContent.fileName.hasPrefix("KnowYourTeam-Export-"))
        #expect(shareContent.fileName.hasSuffix(".json"))
        #expect(shareContent.fileURL != nil) // Temp file created

        // Verify JSON can be parsed back
        let jsonData = try exportService.exportAsJSON(export)
        let parsedExport = try await exportService.importFromJSON(jsonData)
        #expect(parsedExport.validateIntegrity())
        #expect(parsedExport.checksum == export.checksum)
    }

    @Test func testCrossPlatformJSONCompatibility() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithData()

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

    @Test func testImportWithSettingsIncluded() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServicesWithData()

        // Modify settings
        var settings = await settingsService.settings
        settings.notificationSettings.isEnabled = true
        await settingsService.saveSettings()

        // Export with settings
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.settings != nil)

        let jsonData = try exportService.exportAsJSON(export)
        let importedExport = try await exportService.importFromJSON(jsonData)

        // Import with replace to test settings restoration
        try await exportService.importAndApplyData(importedExport, mergeStrategy: .replace)

        let restoredSettings = await settingsService.settings
        #expect(restoredSettings.notificationSettings.isEnabled == true)
    }
}