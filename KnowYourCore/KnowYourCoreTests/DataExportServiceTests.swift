import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@MainActor
struct DataExportServiceTests {
    // Helper to build service graph with empty state
    private func makeServices() async throws -> (PersonService, TeamService, SettingsService, DataExportService) {
        let container = try await TestModelContainerFactory.make()
        let persistence = await SwiftDataPersistenceService(container: container)
        let personService = await PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = await SettingsService(persistenceService: persistence)
        let exportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
        return (personService, teamService, settingsService, exportService)
    }

    @Test func testFullExportEmptyState() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()
        #expect(personService.people.isEmpty)
        #expect(teamService.teams.isEmpty)
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.people.isEmpty)
        #expect(export.teams.isEmpty)
        #expect(export.settings != nil)
        let json = try exportService.exportAsJSON(export, prettyPrinted: true)
        ExportVerifier.assertSortedKeys(jsonData: json)
        _ = try ExportVerifier.roundTrip(export)
    }

    @Test func testFullExportWithPeopleAndTeams() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()
        // Create people
        let p1 = PersonFactory.make(first: "Alice", last: "Zephyr", title: "Engineer")
        let p2 = PersonFactory.make(first: "Bob", last: "Yellow", title: "Designer")
        try await personService.savePerson(p1)
        try await personService.savePerson(p2)
        // Create team with members
        let team = TeamFactory.make(name: "Design", color: .blue, members: [p1.id, p2.id])
        teamService.addTeam(team)
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.people.count == 2)
        #expect(export.teams.count == 1)
        let exportedTeam = try #require(export.teams.first)
        #expect(exportedTeam.memberIds.contains(p1.id) && exportedTeam.memberIds.contains(p2.id))
        let json = try exportService.exportAsJSON(export)
        ExportVerifier.assertSortedKeys(jsonData: json)
    }

    @Test func testTeamExportSuccess() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()
        let p1 = PersonFactory.make(first: "Alice", last: "Zephyr", title: "Engineer")
        let p2 = PersonFactory.make(first: "Bob", last: "Yellow", title: "Designer")
        try await personService.savePerson(p1)
        try await personService.savePerson(p2)
        let team = TeamFactory.make(name: "Core", color: .purple, members: [p1.id])
        teamService.addTeam(team)
        var export = try await exportService.buildExport(options: .init(scope: .team(team.id)))
        #expect(export.people.count == 1)
        #expect(export.people.first?.id == p1.id)
        // Add second member then re-export
        teamService.addPersonToTeam(personId: p2.id, teamId: team.id)
        export = try await exportService.buildExport(options: .init(scope: .team(team.id)))
        #expect(export.people.count == 2)
        let json = try exportService.exportAsJSON(export)
        ExportVerifier.assertSortedKeys(jsonData: json)
    }

    @Test func testTeamExportTeamNotFoundYieldsEmptyExport() async throws {
        let (_, _, _, exportService) = try await makeServices()
        let export = try await exportService.buildExport(options: .init(scope: .team(UUID())))
        #expect(export.people.isEmpty)
        #expect(export.teams.isEmpty)
    }

    @Test func testShareContentFileNameFormat() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()
        try await personService.savePerson(PersonFactory.make(first: "Alice", last: "Zephyr", title: "Engineer"))
        let team = TeamFactory.make(name: "Ops", color: .green)
        teamService.addTeam(team)
        let export = try await exportService.buildExport(options: .init(scope: .all))
        let content = try exportService.createShareContent(export: export)
        #expect(content.fileName.hasPrefix("KnowYourTeam-Export-"))
        #expect(content.fileName.hasSuffix(".json"))
        #expect(content.text.contains("people"))
        #expect(content.text.contains("teams"))
        #expect(content.fileURL != nil) // Default path should create a temp file
        let inMemoryContent = try exportService.createShareContent(export: export, useTemporaryFile: false)
        #expect(inMemoryContent.fileURL == nil) // In-memory variant deliberately omits temp file
    }

    @Test func testExportAsJSONPrettyPrintedVsCompactSemantics() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()
        // Seed a little data for deterministic non-empty JSON
        let p = PersonFactory.make(first: "Eve", last: "Quartz", title: "PM")
        try await personService.savePerson(p)
        let t = TeamFactory.make(name: "PMO", color: .orange, members: [p.id])
        teamService.addTeam(t)
        let export = try await exportService.buildExport(options: .init(scope: .all))

        let pretty = try exportService.exportAsJSON(export, prettyPrinted: true)
        let compact = try exportService.exportAsJSON(export, prettyPrinted: false)
        // Pretty should contain newlines/indentation, compact should not contain newlines
        let prettyString = String(data: pretty, encoding: .utf8) ?? ""
        let compactString = String(data: compact, encoding: .utf8) ?? ""
        #expect(prettyString.contains("\n"))
        #expect(!compactString.contains("\n"))
        // Semantics must match after decoding
        let decodedPretty = try await exportService.importFromJSON(pretty)
        let decodedCompact = try await exportService.importFromJSON(compact)
        #expect(decodedPretty.peopleCount == decodedCompact.peopleCount)
        #expect(decodedPretty.teamsCount == decodedCompact.teamsCount)
        #expect(decodedPretty.checksum == decodedCompact.checksum)
        #expect(decodedPretty.validateIntegrity() && decodedCompact.validateIntegrity())
    }

    @Test func testExportOffMainThread() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()
        
        // Create some data
        let p1 = PersonFactory.make(first: "Alice", last: "Zephyr", title: "Engineer")
        let p2 = PersonFactory.make(first: "Bob", last: "Yellow", title: "Designer")
        try await personService.savePerson(p1)
        try await personService.savePerson(p2)
        let team = TeamFactory.make(name: "Design", color: .blue, members: [p1.id, p2.id])
        teamService.addTeam(team)
        
        // Run export on background thread
        let export = try await Task.detached {
            try await exportService.buildExport(options: .init(scope: .all))
        }.value
        
        #expect(export.people.count == 2)
        #expect(export.teams.count == 1)
    }
    
    @Test func testExportExcludeSettingsOmitsSettingsButKeepsIntegrity() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServices()
        // Seed a bit of data
        let p = PersonFactory.make(first: "Ivy", last: "Neon", title: "Lead")
        try await personService.savePerson(p)
        let t = TeamFactory.make(name: "Leads", color: .pink, members: [p.id])
        teamService.addTeam(t)
        
        // Ensure there are non-default settings to prove omission
        try await settingsService.updateNotificationSettings(NotificationSettings(enabledCategories: [.birthdays], quietHours: QuietHours(ranges: [])))
        
        let include = try await exportService.buildExport(options: .init(scope: .all, includeSettings: true))
        let exclude = try await exportService.buildExport(options: .init(scope: .all, includeSettings: false))
        
        #expect(include.settings != nil)
        #expect(exclude.settings == nil)
        #expect(include.people.count == exclude.people.count)
        #expect(include.teams.count == exclude.teams.count)
        #expect(include.peopleCount == exclude.peopleCount)
        #expect(include.teamsCount == exclude.teamsCount)
        #expect(include.checksum != exclude.checksum) // Settings affect checksum when included
        #expect(include.validateIntegrity())
        #expect(exclude.validateIntegrity())
    }
}