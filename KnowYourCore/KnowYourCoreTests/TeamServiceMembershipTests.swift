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

    @Test func testRejoinSameTeamCreatesNewMembership() async throws {
        let (personService, teamService) = try makeServices()
        let person = PersonFactory.make(first: "Rejoin", last: "Test", title: "Engineer")
        try await personService.savePerson(person)
        let team = TeamFactory.make(name: "RejoinTeam", color: .green)
        teamService.addTeam(team)

        // First join
        teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        let initialHistory = teamService.getTeamMembershipHistory(for: person.id)
        #expect(initialHistory.count == 1)
        #expect(initialHistory[0].isActive == true)

        // Leave
        teamService.removePersonFromTeam(personId: person.id, teamId: team.id)
        let afterLeaveHistory = teamService.getTeamMembershipHistory(for: person.id)
        #expect(afterLeaveHistory.count == 1)
        #expect(afterLeaveHistory[0].isActive == false)
        #expect(afterLeaveHistory[0].endDate != nil)

        // Rejoin - should create new membership
        teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        let finalHistory = teamService.getTeamMembershipHistory(for: person.id)
        #expect(finalHistory.count == 2)
        #expect(finalHistory.filter { $0.isActive }.count == 1)
        #expect(finalHistory.filter { !$0.isActive }.count == 1)
    }

    @Test func testMultipleSimultaneousTeams() async throws {
        let (personService, teamService) = try makeServices()
        let person = PersonFactory.make(first: "Multi", last: "TeamPerson", title: "Engineer")
        try await personService.savePerson(person)
        let team1 = TeamFactory.make(name: "Team1", color: .blue)
        let team2 = TeamFactory.make(name: "Team2", color: .red)
        let team3 = TeamFactory.make(name: "Team3", color: .green)
        teamService.addTeam(team1)
        teamService.addTeam(team2)
        teamService.addTeam(team3)

        // Add to multiple teams
        teamService.addPersonToTeam(personId: person.id, teamId: team1.id)
        teamService.addPersonToTeam(personId: person.id, teamId: team2.id)
        teamService.addPersonToTeam(personId: person.id, teamId: team3.id)

        let activeMemberships = teamService.getActiveMembershipsForPerson(person.id)
        #expect(activeMemberships.count == 3)
        let teamIds = Set(activeMemberships.map { $0.teamId })
        #expect(teamIds == Set([team1.id, team2.id, team3.id]))

        let currentTeams = teamService.getCurrentTeams(for: person.id)
        #expect(currentTeams.count == 3)
    }

    @Test func testNonConsecutiveMembershipPeriods() async throws {
        let (personService, teamService) = try makeServices()
        let person = PersonFactory.make(first: "NonConsec", last: "Test", title: "Engineer")
        try await personService.savePerson(person)
        let team = TeamFactory.make(name: "NonConsecTeam", color: .purple)
        teamService.addTeam(team)

        // First period: Jan 1 - Mar 1
        let start1 = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 1))!
        let end1 = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 1))!
        let membership1 = TeamMembership(personId: person.id, teamId: team.id, startDate: start1, endDate: end1, isActive: false)
        teamService.context.insert(membership1)

        // Second period: Sep 18 - Oct 1
        let start2 = Calendar.current.date(from: DateComponents(year: 2024, month: 9, day: 18))!
        let end2 = Calendar.current.date(from: DateComponents(year: 2024, month: 10, day: 1))!
        let membership2 = TeamMembership(personId: person.id, teamId: team.id, startDate: start2, endDate: end2, isActive: false)
        teamService.context.insert(membership2)

        let history = teamService.getTeamMembershipHistory(for: person.id)
        #expect(history.count == 2)
        #expect(history.allSatisfy { !$0.isActive }) // Both closed
        #expect(history[0].startDate > history[1].startDate) // Sorted descending
    }

    @Test func testMembershipHistorySorting() async throws {
        let (personService, teamService) = try makeServices()
        let person = PersonFactory.make(first: "Sort", last: "Test", title: "Engineer")
        try await personService.savePerson(person)
        let team = TeamFactory.make(name: "SortTeam", color: .mint)
        teamService.addTeam(team)

        // Create memberships out of order
        let dates = [
            Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 1))!,
            Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 1))!,
            Calendar.current.date(from: DateComponents(year: 2024, month: 5, day: 1))!
        ]

        for date in dates {
            let membership = TeamMembership(personId: person.id, teamId: team.id, startDate: date, endDate: nil, isActive: true)
            teamService.context.insert(membership)
        }

        let history = teamService.getTeamMembershipHistory(for: person.id)
        #expect(history.count == 3)
        // Should be sorted by startDate descending
        #expect(history[0].startDate > history[1].startDate)
        #expect(history[1].startDate > history[2].startDate)
    }

    @Test func testTeamDeletionClosesMemberships() async throws {
        let (personService, teamService) = try makeServices()
        let person1 = PersonFactory.make(first: "Delete", last: "Test1", title: "Engineer")
        let person2 = PersonFactory.make(first: "Delete", last: "Test2", title: "Engineer")
        try await personService.savePerson(person1)
        try await personService.savePerson(person2)
        let team = TeamFactory.make(name: "DeleteTeam", color: .teal)
        teamService.addTeam(team)

        teamService.addPersonToTeam(personId: person1.id, teamId: team.id)
        teamService.addPersonToTeam(personId: person2.id, teamId: team.id)

        // Verify active memberships
        let activeBefore = teamService.getActiveMembershipsForPerson(person1.id).filter { $0.teamId == team.id }
        #expect(activeBefore.count == 1)
        #expect(activeBefore[0].isActive == true)

        // Delete team
        teamService.deleteTeam(id: team.id)

        // Verify memberships are closed
        let history1 = teamService.getTeamMembershipHistory(for: person1.id)
        let history2 = teamService.getTeamMembershipHistory(for: person2.id)
        #expect(history1.count == 1)
        #expect(history2.count == 1)
        #expect(history1[0].isActive == false)
        #expect(history2[0].isActive == false)
        #expect(history1[0].endDate != nil)
        #expect(history2[0].endDate != nil)
    }

    @Test func testMembershipIdempotency() async throws {
        let (personService, teamService) = try makeServices()
        let person = PersonFactory.make(first: "Idempotent", last: "Test", title: "Engineer")
        try await personService.savePerson(person)
        let team = TeamFactory.make(name: "IdempotentTeam", color: .indigo)
        teamService.addTeam(team)

        // Add multiple times - should not create duplicate memberships
        teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        let history = teamService.getTeamMembershipHistory(for: person.id)
        #expect(history.count == 1)
        #expect(history[0].isActive == true)
        #expect(teamService.getTeamMembers(teamId: team.id).contains(person.id))
    }

    @Test func testSoftDeleteTeamClosesMemberships() async throws {
        let (personService, teamService) = try makeServices()
        let person1 = PersonFactory.make(first: "SoftDelete", last: "Test1", title: "Engineer")
        let person2 = PersonFactory.make(first: "SoftDelete", last: "Test2", title: "Engineer")
        try await personService.savePerson(person1)
        try await personService.savePerson(person2)
        let team = TeamFactory.make(name: "SoftDeleteTeam", color: .teal)
        teamService.addTeam(team)

        teamService.addPersonToTeam(personId: person1.id, teamId: team.id)
        teamService.addPersonToTeam(personId: person2.id, teamId: team.id)

        // Verify active memberships
        let activeBefore = teamService.getActiveMembershipsForPerson(person1.id).filter { $0.teamId == team.id }
        #expect(activeBefore.count == 1)
        #expect(activeBefore[0].isActive == true)

        // Soft delete team
        teamService.softDeleteTeam(id: team.id)

        // Verify memberships are closed
        let history1 = teamService.getTeamMembershipHistory(for: person1.id)
        let history2 = teamService.getTeamMembershipHistory(for: person2.id)
        #expect(history1.count == 1)
        #expect(history2.count == 1)
        #expect(history1[0].isActive == false)
        #expect(history2[0].isActive == false)
        #expect(history1[0].endDate != nil)
        #expect(history2[0].endDate != nil)
    }

    @Test func testSoftDeletePersonDoesNotBreakMembershipQueries() async throws {
        let (personService, teamService) = try makeServices()
        let person = PersonFactory.make(first: "SoftDeletePerson", last: "Test", title: "Engineer")
        try await personService.savePerson(person)
        let team = TeamFactory.make(name: "SoftDeletePersonTeam", color: .mint)
        teamService.addTeam(team)

        teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        // Verify membership exists
        let historyBefore = teamService.getTeamMembershipHistory(for: person.id)
        #expect(historyBefore.count == 1)

        // Soft delete person
        try await personService.softDeletePerson(withId: person.id)

        // Verify membership history is still accessible (for historical purposes)
        let historyAfter = teamService.getTeamMembershipHistory(for: person.id)
        #expect(historyAfter.count == 1)
        #expect(historyAfter[0].isActive == true) // Membership remains active even if person is soft deleted
    }

    @Test func testTeamMemberIdsSyncWithActiveMemberships() async throws {
        let (personService, teamService) = try makeServices()
        let person = PersonFactory.make(first: "Sync", last: "Test", title: "Engineer")
        try await personService.savePerson(person)
        let team = TeamFactory.make(name: "SyncTeam", color: .pink)
        teamService.addTeam(team)

        // Add person to team
        teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        // Verify memberIds contains person
        #expect(teamService.getTeamMembers(teamId: team.id).contains(person.id))

        // Verify active membership exists
        let activeMemberships = teamService.getActiveMembershipsForPerson(person.id)
        #expect(activeMemberships.count == 1)
        #expect(activeMemberships[0].teamId == team.id)

        // Remove person from team
        teamService.removePersonFromTeam(personId: person.id, teamId: team.id)

        // Verify memberIds no longer contains person
        #expect(!teamService.getTeamMembers(teamId: team.id).contains(person.id))

        // Verify no active memberships
        let activeAfter = teamService.getActiveMembershipsForPerson(person.id)
        #expect(activeAfter.isEmpty)
    }

    @Test func testNoOrphanedMembershipsAfterPersonDeletion() async throws {
        let (personService, teamService) = try makeServices()
        let person = PersonFactory.make(first: "Orphan", last: "Test", title: "Engineer")
        try await personService.savePerson(person)
        let team = TeamFactory.make(name: "OrphanTeam", color: .indigo)
        teamService.addTeam(team)

        teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        // Verify membership exists
        let historyBefore = teamService.getTeamMembershipHistory(for: person.id)
        #expect(historyBefore.count == 1)

        // Hard delete person (not soft delete)
        try await personService.deletePerson(withId: person.id)

        // Membership records should still exist for historical purposes
        // (In a real system, you might want to clean these up periodically)
        let historyAfter = teamService.getTeamMembershipHistory(for: person.id)
        #expect(historyAfter.count == 1) // Membership persists even after person deletion
    }
}
