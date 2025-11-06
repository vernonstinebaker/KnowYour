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
let team = TeamFactory.make(name: "Design", color: .blue)
        teamService.addTeam(team)
        try! teamService.addPersonToTeam(personId: p1.id, teamId: team.id)
        try! teamService.addPersonToTeam(personId: p2.id, teamId: team.id)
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
        let team = TeamFactory.make(name: "Core", color: .purple)
        teamService.addTeam(team)
        try! teamService.addPersonToTeam(personId: p1.id, teamId: team.id)
        var export = try await exportService.buildExport(options: .init(scope: .team(team.id)))
        #expect(export.people.count == 1)
        #expect(export.people.first?.id == p1.id)
        // Add second member then re-export
        try teamService.addPersonToTeam(personId: p2.id, teamId: team.id)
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
        let t = TeamFactory.make(name: "PMO", color: .orange)
        teamService.addTeam(t)
        try! teamService.addPersonToTeam(personId: p.id, teamId: t.id)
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
        let team = TeamFactory.make(name: "Design", color: .blue)
        teamService.addTeam(team)
        try! teamService.addPersonToTeam(personId: p1.id, teamId: team.id)
        try! teamService.addPersonToTeam(personId: p2.id, teamId: team.id)
        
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
        let t = TeamFactory.make(name: "Leads", color: .pink)
        teamService.addTeam(t)
        try! teamService.addPersonToTeam(personId: p.id, teamId: t.id)
        
        // Ensure there are non-default settings to prove omission
        try await settingsService.updateNotificationSettings(NotificationSettings(enabledCategories: [.birthdays], quietHoursRanges: []))
        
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
    
    @Test func testTeamMembershipHistoryPreservation() async throws {
        let (personService, teamService, settings, exportService) = try await makeServices()
        
        // Create test data with historical membership information
        let person = PersonFactory.make(first: "John", last: "Doe")
        try await personService.savePerson(person)
        
        let team = TeamFactory.make(name: "Engineering Team")
        try await teamService.saveTeam(team)
        
        // Add person to team with a specific start date (1 year ago)
        let oneYearAgo = Calendar.current.date(byAdding: .year, value: -1, to: Date())!
        await MainActor.run {
            let membership = TeamMembership(
                personId: person.id,
                teamId: team.id,
                startDate: oneYearAgo,
                endDate: nil
            )
            teamService.context.insert(membership)
            try? teamService.context.save()
            
            // Also update team memberIds for compatibility
            try! teamService.addPersonToTeam(personId: person.id, teamId: team.id)
            try? teamService.context.save()
        }
        
        // Verify initial state
        let membershipHistory = teamService.getTeamMembershipHistory(for: person.id)
        #expect(membershipHistory.count == 1)
        #expect(membershipHistory.first?.startDate == oneYearAgo)
        
        // Export data
        let export = try await exportService.buildExport(options: .init(scope: .all))
        
        // Verify export contains team membership history
        #expect(export.teamMemberships.count == 1)
        #expect(export.teamMemberships.first?.personId == person.id)
        #expect(export.teamMemberships.first?.teamId == team.id)
        #expect(export.teamMemberships.first?.startDate == oneYearAgo)
        #expect(export.teamMemberships.first?.isActive == true)
        
        // Clear all data to simulate clean import
        try await personService.deletePerson(withId: person.id)
        teamService.deleteTeam(id: team.id)
        
        // Verify data is cleared
        #expect(personService.people.isEmpty)
        #expect(teamService.teams.isEmpty)
        #expect(teamService.getMembershipHistory().isEmpty)
        
        // Import data using merge strategy
        try await exportService.importAndApplyData(export, mergeStrategy: .merge)
        
        // Verify data is restored
        #expect(personService.people.count == 1)
        #expect(teamService.teams.count == 1)
        
        let restoredPerson = personService.people.first!
        let restoredTeam = teamService.teams.first!
        #expect(restoredPerson.firstName == "John")
        #expect(restoredTeam.name == "Engineering Team")
        
        // Verify team membership history is preserved
        let restoredHistory = teamService.getTeamMembershipHistory(for: restoredPerson.id)
        #expect(restoredHistory.count == 1)
        #expect(restoredHistory.first?.teamId == restoredTeam.id)
        #expect(restoredHistory.first?.startDate == oneYearAgo)
        #expect(restoredHistory.first?.isActive == true)
        
        // Verify current team membership is also working
        let currentTeams = teamService.getCurrentTeams(for: restoredPerson.id)
        #expect(currentTeams.count == 1)
        #expect(currentTeams.first?.id == restoredTeam.id)
    }
    
    @Test func testLegacyExportImportWithFallbackDates() async throws {
        let (personService, teamService, settings, exportService) = try await makeServices()
        
        // Create test data without team membership history (legacy style)
        let person = PersonFactoryHelper.createPerson(firstName: "Jane", lastName: "Smith")
        try await personService.savePerson(person)
        
        let team = TeamFactoryHelper.createTeam(name: "Design Team")
        try await teamService.saveTeam(team)
        
        // Add person to team the old way (only memberIds, no membership history)
        await MainActor.run {
            try! teamService.addPersonToTeam(personId: person.id, teamId: team.id)
            try? teamService.context.save()
        }
        
        // Create legacy export (without teamMemberships array)
        let legacyExport = TeamDataExport(
            people: [PersonDTO(model: person)],
            teams: [TeamDTO(model: team, memberIds: [person.id])],
            settings: AppSettingsDTO(model: settings.settings)
        )
        
        // Clear all data
        try await personService.deletePerson(withId: person.id)
        teamService.deleteTeam(id: team.id)
        
        // Import legacy data
        try await exportService.importAndApplyData(legacyExport, mergeStrategy: .replace)
        
        // Verify data is restored with fallback dates
        #expect(personService.people.count == 1)
        #expect(teamService.teams.count == 1)
        
        let restoredPerson = personService.people.first!
        let restoredTeam = teamService.teams.first!
        
        // Verify fallback membership record was created
        let membershipHistory = teamService.getTeamMembershipHistory(for: restoredPerson.id)
        #expect(membershipHistory.count == 1)
        #expect(membershipHistory.first?.teamId == restoredTeam.id)
        #expect(membershipHistory.first?.isActive == true)
        
        // Verify fallback start date (should be distant past)
        let fallbackDate = Date.distantPast
        let start = try #require(membershipHistory.first?.startDate)
        #expect(start.timeIntervalSince(fallbackDate) < 1.0) // Within 1 second
    }
}
