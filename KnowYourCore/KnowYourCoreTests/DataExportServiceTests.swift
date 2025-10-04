import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@MainActor
struct DataExportServiceTests {
    // Helper to build service graph with empty state
    private func makeServices() throws -> (PersonService, TeamService, SettingsService, DataExportService) {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        // TeamService uses its own container (for Team) already provided in make(); reuse the same container for simplicity
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let exportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
        return (personService, teamService, settingsService, exportService)
    }

    @Test func testFullExportEmptyState() async throws {
        let (personService, teamService, settingsService, exportService) = try makeServices()
        #expect(personService.people.isEmpty)
        #expect(teamService.teams.isEmpty)
        let export = try await exportService.createFullExport()
        #expect(export.people.isEmpty)
        #expect(export.teams.isEmpty)
        #expect(export.settings != nil)
        let json = try exportService.exportAsJSON(export, prettyPrinted: true)
        ExportVerifier.assertSortedKeys(jsonData: json)
        _ = try ExportVerifier.roundTrip(export)
    }

    @Test func testFullExportWithPeopleAndTeams() async throws {
        let (personService, teamService, _, exportService) = try makeServices()
        // Create people
        let p1 = PersonFactory.make(first: "Alice", last: "Zephyr", title: "Engineer")
        let p2 = PersonFactory.make(first: "Bob", last: "Yellow", title: "Designer")
        try await personService.savePerson(p1)
        try await personService.savePerson(p2)
        // Create team with members
        let team = TeamFactory.make(name: "Design", color: .blue, members: [p1.id, p2.id])
        teamService.addTeam(team)
        let export = try await exportService.createFullExport()
        #expect(export.people.count == 2)
        #expect(export.teams.count == 1)
        let exportedTeam = try #require(export.teams.first)
        #expect(exportedTeam.memberIds.contains(p1.id) && exportedTeam.memberIds.contains(p2.id))
        let json = try exportService.exportAsJSON(export)
        ExportVerifier.assertSortedKeys(jsonData: json)
    }

    @Test func testTeamExportSuccess() async throws {
        let (personService, teamService, _, exportService) = try makeServices()
        let p1 = PersonFactory.make(first: "Alice", last: "Zephyr", title: "Engineer")
        let p2 = PersonFactory.make(first: "Bob", last: "Yellow", title: "Designer")
        try await personService.savePerson(p1)
        try await personService.savePerson(p2)
        let team = TeamFactory.make(name: "Core", color: .purple, members: [p1.id])
        teamService.addTeam(team)
        var export = try exportService.createTeamExport(teamId: team.id)
        #expect(export.people.count == 1)
        #expect(export.people.first?.id == p1.id)
        // Add second member then re-export
        teamService.addPersonToTeam(personId: p2.id, teamId: team.id)
        export = try exportService.createTeamExport(teamId: team.id)
        #expect(export.people.count == 2)
        let json = try exportService.exportAsJSON(export)
        ExportVerifier.assertSortedKeys(jsonData: json)
    }

    @Test func testTeamExportTeamNotFound() async throws {
        let (_, _, _, exportService) = try makeServices()
        await #expect(throws: DataExportError.teamNotFound) {
            _ = try exportService.createTeamExport(teamId: UUID())
        }
    }

    @Test func testShareContentFileNameFormat() async throws {
        let (personService, teamService, _, exportService) = try makeServices()
        try await personService.savePerson(PersonFactory.make(first: "Alice", last: "Zephyr", title: "Engineer"))
        let team = TeamFactory.make(name: "Ops", color: .green)
        teamService.addTeam(team)
        let export = try await exportService.createFullExport()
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
        let (personService, teamService, _, exportService) = try makeServices()
        // Seed a little data for deterministic non-empty JSON
        let p = PersonFactory.make(first: "Eve", last: "Quartz", title: "PM")
        try await personService.savePerson(p)
        let t = TeamFactory.make(name: "PMO", color: .orange, members: [p.id])
        teamService.addTeam(t)
        let export = try await exportService.createFullExport()

        let pretty = try exportService.exportAsJSON(export, prettyPrinted: true)
        let compact = try exportService.exportAsJSON(export, prettyPrinted: false)
        // Pretty should contain newlines/indentation, compact should not contain newlines
        let prettyString = String(data: pretty, encoding: .utf8) ?? ""
        let compactString = String(data: compact, encoding: .utf8) ?? ""
        #expect(prettyString.contains("\n"))
        #expect(!compactString.contains("\n"))
        // Semantics must match after decoding
        let decodedPretty = try exportService.importFromJSON(pretty)
        let decodedCompact = try exportService.importFromJSON(compact)
        #expect(decodedPretty.peopleCount == decodedCompact.peopleCount)
        #expect(decodedPretty.teamsCount == decodedCompact.teamsCount)
        #expect(decodedPretty.checksum == decodedCompact.checksum)
        #expect(decodedPretty.validateIntegrity() && decodedCompact.validateIntegrity())
    }

    @Test func testCreateShareContentPrettyPrintedSemanticsPreserved() async throws {
        let (personService, teamService, _, exportService) = try makeServices()
        let p1 = PersonFactory.make(first: "Ian", last: "Rose", title: "QA")
        let p2 = PersonFactory.make(first: "Joan", last: "Pink", title: "SRE")
        try await personService.savePerson(p1)
        try await personService.savePerson(p2)
        let team = TeamFactory.make(name: "Eng", color: .blue, members: [p1.id, p2.id])
        teamService.addTeam(team)
        let export = try await exportService.createFullExport()

        let prettyContent = try exportService.createShareContent(export: export, useTemporaryFile: false, prettyPrinted: true)
        let compactContent = try exportService.createShareContent(export: export, useTemporaryFile: false, prettyPrinted: false)
        #expect(prettyContent.fileURL == nil)
        #expect(compactContent.fileURL == nil)
        // Decode both and compare integrity fields
        let decodedPretty = try exportService.importFromJSON(prettyContent.jsonData)
        let decodedCompact = try exportService.importFromJSON(compactContent.jsonData)
        #expect(decodedPretty.peopleCount == decodedCompact.peopleCount)
        #expect(decodedPretty.teamsCount == decodedCompact.teamsCount)
        #expect(decodedPretty.checksum == decodedCompact.checksum)
        #expect(decodedPretty.validateIntegrity() && decodedCompact.validateIntegrity())
    }
}
