@testable import KnowYourCore
@testable import KnowYourTeam
import SwiftData
import SwiftUI
import Testing

@MainActor
struct TeamServiceIntegrationTests {
    @Test func teamServiceInitialization() throws {
        let container = try TestModelContainerFactory.make()
        let teamService = TeamService(container: container)

        // Initially empty
        #expect(teamService.teams.isEmpty)
        #expect(teamService.selectedTeamId == nil)
        #expect(teamService.selectedTeam == nil)
    }

    @Test func teamServiceCreateAndRetrieve() throws {
        let container = try TestModelContainerFactory.make()
        let teamService = TeamService(container: container)

        // Create a team
        let team = Team(
            name: "Engineering",
            teamDescription: "Software development team",
            color: .blue
        )

        _ = teamService.addTeam(team)

        // Verify team was added
        #expect(teamService.teams.count == 1)
        #expect(teamService.teams.first?.name == "Engineering")
        #expect(teamService.teams.first?.color == .blue)
        #expect(teamService.teams.first?.teamDescription == "Software development team")

        // Verify first team is auto-selected
        #expect(teamService.selectedTeamId == team.id)
        #expect(teamService.selectedTeam?.name == "Engineering")
    }

    @Test func teamServiceUpdateTeam() throws {
        let container = try TestModelContainerFactory.make()
        let teamService = TeamService(container: container)

        let team = Team(name: "Design", color: .green)
        _ = teamService.addTeam(team)

        // Update team
        team.name = "UX Design"
        team.color = .purple
        team.teamDescription = "User experience design team"

        teamService.updateTeam(team)

        // Verify update
        #expect(teamService.teams.count == 1)
        #expect(teamService.teams.first?.name == "UX Design")
        #expect(teamService.teams.first?.color == .purple)
        #expect(teamService.teams.first?.teamDescription == "User experience design team")
    }

    @Test func teamServiceDeleteTeam() throws {
        let container = try TestModelContainerFactory.make()
        let teamService = TeamService(container: container)

        let team1 = Team(name: "Engineering", color: .blue)
        let team2 = Team(name: "Design", color: .green)

        _ = teamService.addTeam(team1)
        _ = teamService.addTeam(team2)

        #expect(teamService.teams.count == 2)
        #expect(teamService.selectedTeamId == team1.id) // First team selected

        // Delete first team
        teamService.deleteTeam(id: team1.id)

        #expect(teamService.teams.count == 1)
        #expect(teamService.teams.first?.name == "Design")
        #expect(teamService.selectedTeamId == team2.id) // Selection moved to remaining team
    }

    @Test func teamServiceMemberManagement() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)

        // Create team and people
        let team = Team(name: "Engineering", color: .blue)
        _ = teamService.addTeam(team)

        let person1 = Person(
            firstName: "Alice",
            lastName: "Smith",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior"
        )
        let person2 = Person(
            firstName: "Bob",
            lastName: "Johnson",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Senior"
        )

        try await personService.savePerson(person1)
        try await personService.savePerson(person2)

        // Add people to team
        try teamService.addPersonToTeam(personId: person1.id, teamId: team.id)
        try teamService.addPersonToTeam(personId: person2.id, teamId: team.id)

        // Verify members
        #expect(try teamService.getTeamMembers(teamId: #require(teamService.teams.first?.id)).count == 2)
        #expect(try teamService.getTeamMembers(teamId: #require(teamService.teams.first?.id))
            .contains(person1.id) == true)
        #expect(try teamService.getTeamMembers(teamId: #require(teamService.teams.first?.id))
            .contains(person2.id) == true)

        // Remove person from team
        try teamService.removePersonFromTeam(personId: person1.id, teamId: team.id)

        #expect(try teamService.getTeamMembers(teamId: #require(teamService.teams.first?.id)).count == 1)
        #expect(try teamService.getTeamMembers(teamId: #require(teamService.teams.first?.id))
            .contains(person1.id) == false)
        #expect(try teamService.getTeamMembers(teamId: #require(teamService.teams.first?.id))
            .contains(person2.id) == true)
    }

    @Test func teamServiceSelectionManagement() throws {
        let container = try TestModelContainerFactory.make()
        let teamService = TeamService(container: container)

        let team1 = Team(name: "Engineering", color: .blue)
        let team2 = Team(name: "Design", color: .green)

        _ = teamService.addTeam(team1)
        _ = teamService.addTeam(team2)

        // Initially first team selected
        #expect(teamService.selectedTeamId == team1.id)

        // Select different team
        teamService.selectTeam(id: team2.id)
        #expect(teamService.selectedTeamId == team2.id)
        #expect(teamService.selectedTeam?.name == "Design")

        // Deselect team
        teamService.selectTeam(id: nil)
        #expect(teamService.selectedTeamId == nil)
        #expect(teamService.selectedTeam == nil)
    }

    @Test func teamServiceMultipleTeams() throws {
        let container = try TestModelContainerFactory.make()
        let teamService = TeamService(container: container)

        let teams = [
            Team(name: "Engineering", color: .blue),
            Team(name: "Design", color: .green),
            Team(name: "Product", color: .red)
        ]

        for team in teams {
            _ = teamService.addTeam(team)
        }

        #expect(teamService.teams.count == 3)

        // Verify all teams are present
        let teamNames = teamService.teams.map(\.name).sorted()
        #expect(teamNames == ["Design", "Engineering", "Product"])
    }

    @Test func teamServiceMembershipHistoryTracking() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)

        // Create team and person
        let team = Team(name: "Engineering", color: .blue)
        _ = teamService.addTeam(team)

        let person = Person(
            firstName: "Alice",
            lastName: "Smith",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior"
        )
        try await personService.savePerson(person)

        // Add person to team
        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        // Verify membership was created and change was tracked
        let initialChangeTime = teamService.membershipLastChanged
        try await Task.sleep(for: .milliseconds(10)) // Small delay to ensure different timestamp

        // Remove person from team
        try teamService.removePersonFromTeam(personId: person.id, teamId: team.id)

        // Verify membership change was tracked
        #expect(teamService.membershipLastChanged > initialChangeTime)

        // Verify membership history shows the archived record
        let history = teamService.getEnrichedTeamHistory(for: person.id)
        #expect(history.count == 1)
        #expect(history.first?.membership.isActive == false)
        #expect(history.first?.membership.endDate != nil)
        #expect(history.first?.team?.id == team.id)
    }

    @Test func teamServiceSoftDeleteAndRestore() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)

        // Create team and person
        let team = Team(name: "Engineering", color: .blue)
        _ = teamService.addTeam(team)

        let person = Person(
            firstName: "Alice",
            lastName: "Smith",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior"
        )
        try await personService.savePerson(person)

        // Add person to team
        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        // Verify person is a member
        #expect(teamService.getTeamMembers(teamId: team.id).contains(person.id))

        // Soft delete the team
        teamService.softDeleteTeam(id: team.id)

        // Verify team is archived
        #expect(teamService.teams.isEmpty) // Active teams should be empty
        #expect(teamService.getArchivedTeams().count == 1)
        #expect(teamService.getArchivedTeams().first?.id == team.id)

        // Verify membership was closed
        let membershipsAfterDelete = teamService.getActiveMembershipsForPerson(person.id)
        #expect(membershipsAfterDelete.isEmpty) // No active memberships

        let historyAfterDelete = teamService.getEnrichedTeamHistory(for: person.id)
        #expect(historyAfterDelete.count == 1)
        #expect(historyAfterDelete.first?.membership.isActive == false)
        #expect(historyAfterDelete.first?.membership.endDate != nil)

        // Restore the team
        teamService.restoreTeam(id: team.id)

        // Verify team is restored
        #expect(teamService.teams.count == 1)
        #expect(teamService.teams.first?.id == team.id)
        #expect(teamService.getArchivedTeams().isEmpty)

        // Verify membership was reopened
        let membershipsAfterRestore = teamService.getActiveMembershipsForPerson(person.id)
        #expect(membershipsAfterRestore.count == 1)
        #expect(membershipsAfterRestore.first?.teamId == team.id)
        #expect(membershipsAfterRestore.first?.isActive == true)
        #expect(membershipsAfterRestore.first?.endDate == nil)

        // Verify person is still a member
        #expect(teamService.getTeamMembers(teamId: team.id).contains(person.id))
    }
}
