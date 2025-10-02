import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@MainActor
struct TeamServiceMembershipTests {
    private func makeServices() throws -> (PersonService, TeamService) {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        return (personService, teamService)
    }

    @Test func testAssignMembersToTeam() async throws {
        let (personService, teamService) = try makeServices()
        let people = PersonFactory.many(count: 5)
        for p in people { try await personService.savePerson(p) }
        let team = TeamFactory.make(name: "Core", color: .orange)
        teamService.addTeam(team)
        teamService.assignMembersToTeam(personIds: people.map { $0.id }, teamId: team.id)
        let members = teamService.getTeamMembers(teamId: team.id)
        #expect(Set(members) == Set(people.map { $0.id }))
    }

    @Test func testAddAndRemoveSingleMember() async throws {
        let (personService, teamService) = try makeServices()
        let person = PersonFactory.make(first: "Solo", last: "Member", title: "Engineer")
        try await personService.savePerson(person)
        let team = TeamFactory.make(name: "Ops", color: .green)
        teamService.addTeam(team)
        teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        #expect(teamService.getTeamMembers(teamId: team.id).contains(person.id))
        teamService.removePersonFromTeam(personId: person.id, teamId: team.id)
        #expect(!teamService.getTeamMembers(teamId: team.id).contains(person.id))
    }

    @Test func testMemberAppearsInTeamsContaining() async throws {
        let (personService, teamService) = try makeServices()
        let person = PersonFactory.make(first: "Multi", last: "Team", title: "Engineer")
        try await personService.savePerson(person)
        let team1 = TeamFactory.make(name: "Alpha", color: .blue)
        let team2 = TeamFactory.make(name: "Beta", color: .purple)
        teamService.addTeam(team1)
        teamService.addTeam(team2)
        teamService.addPersonToTeam(personId: person.id, teamId: team1.id)
        teamService.addPersonToTeam(personId: person.id, teamId: team2.id)
        let containing = teamService.teams(containing: person.id)
        #expect(containing.count == 2)
        #expect(Set(containing.map { $0.id }) == Set([team1.id, team2.id]))
    }

    @Test func testSelectedTeamFallbackOnDelete() async throws {
        let (_, teamService) = try makeServices()
        let team1 = TeamFactory.make(name: "One", color: .blue)
        let team2 = TeamFactory.make(name: "Two", color: .red)
        teamService.addTeam(team1)
        teamService.addTeam(team2)
        #expect(teamService.selectedTeamId != nil)
        let initiallySelected = teamService.selectedTeamId
        // Delete currently selected team
        if let selected = initiallySelected { teamService.deleteTeam(id: selected) }
        // After deletion, selection should move to remaining team (if any)
        if teamService.teams.count == 1 { #expect(teamService.selectedTeamId == teamService.teams.first?.id) }
    }
}
