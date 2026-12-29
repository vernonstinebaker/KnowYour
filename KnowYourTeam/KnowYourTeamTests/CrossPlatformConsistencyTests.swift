import Foundation
@testable import KnowYourCore
@testable import KnowYourTeam
import SwiftData
import SwiftUI
import Testing

@MainActor
struct CrossPlatformConsistencyTests {
    private func makeServices() throws -> (PersonService, TeamService, SettingsService) {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        return (personService, teamService, settingsService)
    }

    @Test func personViewInstantiation() async throws {
        let (personService, _, _) = try makeServices()
        let person = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        try await personService.savePerson(person)
        _ = PersonView(person: person, style: .card(), isSelected: false, onTap: {})
    }

    @Test func teamPillViewInstantiation() throws {
        let (_, teamService, _) = try makeServices()
        let team = TeamFactory.make(name: "Engineering", color: .blue)
        _ = teamService.addTeam(team)
        _ = TeamPillView(team: team, isSelected: false, onTap: {})
    }

    @Test func shareViewsSmoke() async throws {
        let (personService, teamService, settingsService) = try makeServices()
        let person = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        try await personService.savePerson(person)

        let team = TeamFactory.make(name: "Engineering", color: .blue)
        _ = teamService.addTeam(team)
        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        let export = try await exportService.buildExport(options: .init(scope: .all))
        let shareContent = try exportService.createShareContent(export: export)

        _ = ShareExportView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService,
            onDismiss: {}
        )
        #expect(shareContent.fileName.contains("KnowYourTeam"))
    }

    @Test func materialHelpersCompile() {
        let view = Rectangle()
        _ = view.backgroundMaterial()
        _ = view.cardMaterial()
    }

    @Test func designTokensNumericSanity() {
        #expect(DesignTokens.Spacing.xs == 4)
        #expect(DesignTokens.Spacing.s == 8)
        #expect(DesignTokens.Spacing.m == 12)
        #expect(DesignTokens.Spacing.l == 16)
        #expect(DesignTokens.CornerRadius.standard > DesignTokens.CornerRadius.small)
        #expect(DesignTokens.Opacity.strokeSecondary >= 0.0)
        #expect(DesignTokens.Opacity.strokeSecondary <= 1.0)
    }

    @Test func dynamicTypeAccess() {
        _ = DesignTokens.Typography.body
        _ = DesignTokens.Typography.headline
    }

    @Test func dataPersistenceConsistency() async throws {
        let (personService, teamService, _) = try makeServices()
        let person = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        try await personService.savePerson(person)

        let team = TeamFactory.make(name: "Engineering", color: .blue)
        _ = teamService.addTeam(team)
        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        #expect(personService.people.count == 1)
        #expect(teamService.teams.count == 1)

        let savedPerson = personService.people.first
        let savedTeam = try #require(teamService.teams.first)
        #expect(savedPerson?.firstName == "Alice")
        #expect(savedTeam.name == "Engineering")

        let teamMembers = teamService.getTeamMembers(teamId: savedTeam.id)
        #expect(teamMembers == [person.id])

        let membershipHistory = teamService.getTeamMembershipHistory(for: person.id)
        #expect(membershipHistory.count == 1)
        #expect(membershipHistory.first?.teamId == team.id)
        #expect(membershipHistory.first?.endDate == nil)
    }

    @Test func teamMembershipLifecycle() async throws {
        let (personService, teamService, _) = try makeServices()
        let person = PersonFactory.make(first: "Test", last: "User")
        try await personService.savePerson(person)

        let team = TeamFactory.make(name: "Test Team")
        _ = teamService.addTeam(team)

        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        #expect(teamService.getTeamMembers(teamId: team.id) == [person.id])

        try teamService.removePersonFromTeam(personId: person.id, teamId: team.id)
        #expect(teamService.getTeamMembers(teamId: team.id).isEmpty)

        let history = teamService.getTeamMembershipHistory(for: person.id)
        #expect(history.count == 1)
        #expect(history.first?.endDate != nil)
    }
}
