import Foundation
@testable import KnowYourCore
import SwiftData
import Testing

@MainActor
struct DataExportServiceTests {
    /// Helper to build service graph with empty state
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

    @Test func fullExportEmptyState() async throws {
        let (personService, teamService, _, exportService) = try makeServices()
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

    @Test func fullExportWithPeopleAndTeams() async throws {
        let (personService, teamService, _, exportService) = try makeServices()
        // Create people
        let p1 = PersonFactory.make(first: "Alice", last: "Zephyr", title: "Engineer")
        let p2 = PersonFactory.make(first: "Bob", last: "Yellow", title: "Designer")
        try await personService.savePerson(p1)
        try await personService.savePerson(p2)

        let team = TeamFactory.make(name: "Design", color: .blue)
        _ = teamService.addTeam(team)
        try teamService.addPersonToTeam(personId: p1.id, teamId: team.id)

        // Ensure there are non-default settings to prove omission
        let (_, _, settingsService, _) = try makeServices()
        try await settingsService.updateNotificationSettings(NotificationSettings(
            enabledCategories: [.birthdays],
            quietHoursRanges: []
        ))

        let include = try await exportService.buildExport(options: .init(scope: .all, includeSettings: true))
        let exclude = try await exportService.buildExport(options: .init(scope: .all, includeSettings: false))

        #expect(include.settings != nil)
        #expect(exclude.settings == nil)
        #expect(include.people.count == exclude.people.count)
        #expect(include.teams.count == exclude.teams.count)
        #expect(include.peopleCount == exclude.peopleCount)
        #expect(include.teamsCount == exclude.teamsCount)
        #expect(include.checksum == exclude
            .checksum) // Checksum only considers people, teams, and memberships, not settings
        #expect(include.validateIntegrity())
        #expect(exclude.validateIntegrity())
    }

    @Test func teamMembershipHistoryPreservation() async throws {
        let (personService, teamService, _, exportService) = try makeServices()

        // Create test data with historical membership information
        let person = PersonFactory.make(first: "John", last: "Doe")
        try await personService.savePerson(person)

        let team = TeamFactory.make(name: "Engineering Team")
        try await teamService.saveTeam(team)

        // Add person to team with a specific start date (1 year ago)
        let oneYearAgo = try #require(Calendar.current.date(byAdding: .year, value: -1, to: Date()))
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
            do {
                try teamService.addPersonToTeam(personId: person.id, teamId: team.id)
            } catch {
                Issue.record("addPersonToTeam unexpectedly threw: \(error)")
            }
            try? teamService.context.save()
        }

        // Verify initial state
        let membershipHistory = teamService.getTeamMembershipHistory(for: person.id)
        #expect(membershipHistory.count == 1)
        #expect(membershipHistory.first?.startDate == oneYearAgo)

        // Export data
        let export = try await exportService.buildExport(options: .init(scope: .all))

        // Verify export contains team membership history
        #expect(export.teamMemberships.count == 1) // Current membership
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

        let restoredPerson = try #require(personService.people.first)
        let restoredTeam = try #require(teamService.teams.first)
        #expect(restoredPerson.firstName == "John")
        #expect(restoredTeam.name == "Engineering Team")

        // Verify team membership history is preserved
        let restoredHistory = teamService.getTeamMembershipHistory(for: restoredPerson.id)
        #expect(restoredHistory.count == 1) // Current membership
        #expect(restoredHistory.first?.teamId == restoredTeam.id)
        #expect(restoredHistory.first?.startDate == oneYearAgo)
        #expect(restoredHistory.first?.isActive == true)

        // Verify current team membership is also working
        let currentTeams = teamService.getCurrentTeams(for: restoredPerson.id)
        #expect(currentTeams.count == 1)
        #expect(currentTeams.first?.id == restoredTeam.id)
    }

    @Test func legacyExportImportWithFallbackDates() async throws {
        let (personService, teamService, settingsService, exportService) = try makeServices()

        // Create test data without team membership history (legacy style)
        let person = PersonFactoryHelper.createPerson(firstName: "Jane", lastName: "Smith")
        try await personService.savePerson(person)

        let team = TeamFactoryHelper.createTeam(name: "Design Team")
        try await teamService.saveTeam(team)

        // Add person to team the old way (only memberIds, no membership history)
        await MainActor.run {
            do {
                try teamService.addPersonToTeam(personId: person.id, teamId: team.id)
            } catch {
                Issue.record("addPersonToTeam unexpectedly threw: \(error)")
            }
            try? teamService.context.save()
        }

        // Create export with membership history
        let membership = TeamMembershipDTO(personId: person.id, teamId: team.id)
        let legacyExport = TeamDataExport(
            people: [PersonDTO(model: person)],
            teams: [TeamDTO(model: team)],
            teamMemberships: [membership],
            settings: AppSettingsDTO(model: settingsService.settings)
        )

        // Clear all data
        try await personService.deletePerson(withId: person.id)
        teamService.deleteTeam(id: team.id)

        // Import legacy data
        try await exportService.importAndApplyData(legacyExport, mergeStrategy: .replace)

        // Verify data is restored with fallback dates
        #expect(personService.people.count == 1)
        #expect(teamService.teams.count == 1)

        let restoredPerson = try #require(personService.people.first)
        let restoredTeam = try #require(teamService.teams.first)

        // Verify fallback membership record was created
        let membershipHistory = teamService.getTeamMembershipHistory(for: restoredPerson.id)
        #expect(membershipHistory.count == 1)
        #expect(membershipHistory.first?.teamId == restoredTeam.id)
        #expect(membershipHistory.first?.isActive == true)
    }
}
