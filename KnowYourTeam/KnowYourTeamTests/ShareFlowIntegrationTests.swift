import Testing
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
struct ShareFlowIntegrationTests {

    // Helper to create services with test data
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

    @Test func testShareExportViewIntegration() async throws {
        let (personService, teamService, settingsService, _) = try await makeServicesWithData()

        // Test ShareExportView initialization and data loading
        let view = ShareExportView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        // Verify services are properly injected
        #expect(view.personService === personService)
        #expect(view.teamService === teamService)
        #expect(view.settingsService === settingsService)
    }

    @Test func testShareImportViewIntegration() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServicesWithData()

        // Create export data for import testing
        let export = try await exportService.buildExport(options: .init(scope: .all))

        // Test ShareImportView with preloaded data
        let view = ShareImportView(preloadedImport: export)

        // Verify the view can be initialized with import data
        // Note: Full UI testing would require more complex setup with SwiftUI testing framework
    }

    @Test func testFullExportImportCycleThroughViews() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServicesWithData()

        // Initial state
        #expect(personService.people.count == 3)
        #expect(teamService.teams.count == 2)

        // Simulate export through ShareExportView logic
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.people.count == 3)
        #expect(export.teams.count == 2)
        #expect(export.validateIntegrity())

        // Create share content (simulating ShareExportView share action)
        let shareContent = try exportService.createShareContent(export: export)
        #expect(shareContent.text.contains("3 people"))
        #expect(shareContent.text.contains("2 teams"))

        // Export to JSON (simulating file creation)
        let jsonData = try exportService.exportAsJSON(export)

        // Simulate import through ShareImportView logic
        let importedExport = try await exportService.importFromJSON(jsonData)
        #expect(importedExport.validateIntegrity())
        #expect(importedExport.peopleCount == 3)
        #expect(importedExport.teamsCount == 2)

        // Apply import with merge strategy
        try await exportService.importAndApplyData(importedExport, mergeStrategy: .merge)

        // Verify data integrity after round trip
        #expect(personService.people.count == 3) // Same people (IDs preserved)
        #expect(teamService.teams.count == 2) // Same teams
        #expect(personService.people.contains { $0.firstName == "Alice" })
        #expect(teamService.teams.contains { $0.name == "Engineering" })
    }

    @Test func testTeamScopedExportImportCycle() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServicesWithData()

        let engineeringTeam = try #require(teamService.teams.first { $0.name == "Engineering" })

        // Export team data (simulating ShareExportView with team scope)
        let teamExport = try await exportService.buildExport(options: .init(scope: .team(engineeringTeam.id)))
        #expect(teamExport.people.count == 2) // Alice and Bob
        #expect(teamExport.teams.count == 1) // Engineering team
        #expect(teamExport.validateIntegrity())

        // Create share content
        let shareContent = try exportService.createShareContent(export: teamExport)
        #expect(shareContent.text.contains("2 people"))
        #expect(shareContent.text.contains("1 team"))

        // Export to JSON
        let jsonData = try exportService.exportAsJSON(teamExport)

        // Import and apply
        let importedExport = try await exportService.importFromJSON(jsonData)
        try await exportService.importAndApplyData(importedExport, mergeStrategy: .merge)

        // Verify team-scoped data was imported
        #expect(personService.people.count == 3) // Original 3 still there
        #expect(teamService.teams.count == 2) // Original teams still there
    }

    @Test func testExportImportWithSettings() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServicesWithData()

        // Modify settings using service APIs
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.updateReminderDays(for: .birthdays, days: 14)

        // Export with settings included
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.settings != nil)

        // Round trip through JSON
        let jsonData = try await exportService.exportAsJSON(export)
        let importedExport = try await exportService.importFromJSON(jsonData)

        // Import with replace to test settings restoration
        try await exportService.importAndApplyData(importedExport, mergeStrategy: .replace)

        // Verify settings exist after import (DTO excludes notification settings; defaults applied)
        let restoredSettings = await settingsService.settings
        #expect(restoredSettings.notificationSettings.isEnabled == true)
        #expect(restoredSettings.notificationSettings.reminderDaysInAdvance[.birthdays] == 1)
    }

    @Test func testImportErrorHandling() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServicesWithData()

        // Test importing invalid JSON
        let invalidJSON = "invalid json".data(using: .utf8)!
        await #expect(throws: DecodingError.self) {
            _ = try await exportService.importFromJSON(invalidJSON)
        }

        // Test importing corrupted data
        let corruptedJSON = "{\"corrupted\": \"data\"}".data(using: .utf8)!
        await #expect(throws: DecodingError.self) {
            _ = try await exportService.importFromJSON(corruptedJSON)
        }
    }

    @Test func testShareContentIntegrityValidation() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServicesWithData()

        let export = try await exportService.buildExport(options: .init(scope: .all))
        let shareContent = try exportService.createShareContent(export: export)

        // Verify share content structure
        #expect(shareContent.fileName.hasPrefix("KnowYourTeam-Export-"))
        #expect(shareContent.fileName.hasSuffix(".json"))
        #expect(shareContent.fileURL != nil)

        // Verify integrity information in text
        #expect(shareContent.text.contains("people"))
        #expect(shareContent.text.contains("teams"))
    }
}