import Foundation
@testable import KnowYourCore
import SwiftData
import Testing

@MainActor
struct TeamServiceTests {
    @Test func initialization() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        // No default teams should exist on initialization
        #expect(service.teams.isEmpty)
    }

    @Test func testAddTeam() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let initialCount = service.teams.count

        let newTeam = Team(name: "Engineering", teamDescription: "Software development team")
        _ = service.addTeam(newTeam)

        #expect(service.teams.count == initialCount + 1)
        #expect(service.teams.contains { $0.id == newTeam.id })
    }

    @Test func testUpdateTeam() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let team: Team
        if let existing = service.teams.first {
            team = existing
        } else {
            let created = Team(name: "Initial Team")
            _ = service.addTeam(created)
            team = created
        }

        let originalModified = team.modifiedDate
        team.name = "Updated Name"
        service.updateTeam(team)

        let updatedTeam = try #require(service.team(for: team.id))
        #expect(updatedTeam.name == "Updated Name")
        #expect(updatedTeam.modifiedDate > originalModified)
    }

    @Test func testDeleteTeam() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let newTeam = Team(name: "To Delete")
        _ = service.addTeam(newTeam)

        let initialCount = service.teams.count

        service.deleteTeam(id: newTeam.id)

        #expect(service.teams.count == initialCount - 1)
        #expect(service.team(for: newTeam.id) == nil)
    }

    @Test func selectedTeamFallbackAfterDeletion() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let teamA = Team(name: "Team A")
        let teamB = Team(name: "Team B")
        _ = service.addTeam(teamA)
        _ = service.addTeam(teamB)

        // Select teamA explicitly
        service.selectTeam(id: teamA.id)
        #expect(service.selectedTeamId == teamA.id)

        // Delete selected team
        service.deleteTeam(id: teamA.id)

        // Expect selection to move to remaining team (teamB) or nil if none
        #expect(service.selectedTeamId == teamB.id)
    }

    @Test func testAddPersonToTeam() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let team: Team
        if let existing = service.teams.first {
            team = existing
        } else {
            let created = Team(name: "Initial Team")
            _ = service.addTeam(created)
            team = created
        }

        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )

        let personId = person.id
        let modelContext = container.mainContext
        modelContext.insert(person)

        try service.addPersonToTeam(personId: personId, teamId: team.id)

        let members = service.getTeamMembers(teamId: team.id)
        #expect(members.contains(personId) == true)
    }

    @Test func testRemovePersonFromTeam() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let team: Team
        if let existing = service.teams.first {
            team = existing
        } else {
            let created = Team(name: "Initial Team")
            _ = service.addTeam(created)
            team = created
        }

        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )

        let personId = person.id
        let modelContext = container.mainContext
        modelContext.insert(person)

        try service.addPersonToTeam(personId: personId, teamId: team.id)
        try service.removePersonFromTeam(personId: personId, teamId: team.id)

        let members = service.getTeamMembers(teamId: team.id)
        #expect(members.contains(personId) == false)
    }

    @Test func teamsContainingPerson() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let newTeam = Team(name: "Design")
        _ = service.addTeam(newTeam)

        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )

        let personId = person.id
        let modelContext = container.mainContext
        modelContext.insert(person)

        try service.addPersonToTeam(personId: personId, teamId: newTeam.id)

        let containing = service.teams(containing: personId)
        #expect(containing.count == 1)
        #expect(containing.first?.id == newTeam.id)
    }

    @Test func editTeamNameUpdate() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let originalTeam = Team(name: "Original Name", teamDescription: "Original Description", color: .blue)
        _ = service.addTeam(originalTeam)

        let originalModifiedDate = originalTeam.modifiedDate

        // Update team properties as the EditTeamView would
        originalTeam.name = "Updated Name"
        originalTeam.teamDescription = "Updated Description"
        originalTeam.color = .green
        service.updateTeam(originalTeam)

        // Verify changes were persisted
        let updatedTeam = try #require(service.team(for: originalTeam.id))
        #expect(updatedTeam.name == "Updated Name")
        #expect(updatedTeam.teamDescription == "Updated Description")
        #expect(updatedTeam.color == .green)
        #expect(updatedTeam.modifiedDate > originalModifiedDate)
    }

    @Test func editTeamDescriptionClearance() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let teamWithDescription = Team(name: "Test Team", teamDescription: "Original Description", color: .blue)
        _ = service.addTeam(teamWithDescription)

        // Clear the description as EditTeamView would when description is empty
        teamWithDescription.teamDescription = nil
        service.updateTeam(teamWithDescription)

        let updatedTeam = service.team(for: teamWithDescription.id)
        #expect(updatedTeam?.teamDescription == nil)
    }

    @Test func editTeamColorChange() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let team = Team(name: "Color Test Team", color: .blue)
        _ = service.addTeam(team)

        // Test all color options like EditTeamView allows
        let allColors: [TeamColor] = [.red, .orange, .yellow, .green, .teal, .blue, .indigo, .purple, .pink, .mint]

        for color in allColors {
            team.color = color
            service.updateTeam(team)

            let updatedTeam = service.team(for: team.id)
            #expect(updatedTeam?.color == color)
        }
    }

    @Test func editTeamNameValidation() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let team = Team(name: "Valid Name", color: .blue)
        _ = service.addTeam(team)

        // Test whitespace trimming behavior like EditTeamView
        team.name = "  Trimmed Name  "
        service.updateTeam(team)

        // Service saves exactly what it receives
        let updatedTeam = service.team(for: team.id)
        #expect(updatedTeam?.name == "  Trimmed Name  ")
    }

    @Test func editTeamPersistenceAfterReload() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let team = Team(name: "Persistence Test", teamDescription: "Original", color: .blue)
        _ = service.addTeam(team)

        // Update team
        team.name = "Persistence Updated"
        team.teamDescription = "Updated Description"
        team.color = .red
        service.updateTeam(team)

        // Create new service instance to test persistence
        let newService = TeamService(container: container)
        let reloadedTeam = newService.team(for: team.id)

        #expect(reloadedTeam?.name == "Persistence Updated")
        #expect(reloadedTeam?.teamDescription == "Updated Description")
        #expect(reloadedTeam?.color == .red)
    }

    @Test func softDeleteTeamAndArchivedTeams() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let alpha = Team(name: "Alpha", color: .blue)
        let beta = Team(name: "Beta", color: .green)
        _ = service.addTeam(alpha)
        _ = service.addTeam(beta)

        service.selectTeam(id: alpha.id)
        service.softDeleteTeam(id: alpha.id)

        #expect(service.teams.count == 1)
        #expect(service.teams.first?.id == beta.id)
        #expect(service.selectedTeamId == nil)

        let archived = service.getArchivedTeams()
        #expect(archived.count == 1)
        #expect(archived.first?.id == alpha.id)
        #expect(archived.first?.isDeleted == true)
        #expect(archived.first?.deletedDate != nil)
    }

    @Test func teamForArchivedTeamStillReturnsTeam() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let team = Team(name: "Legacy", color: .orange)
        _ = service.addTeam(team)
        service.softDeleteTeam(id: team.id)

        let found = service.team(for: team.id)
        #expect(found?.id == team.id)
        #expect(found?.isDeleted == true)
    }

    @Test func restoreTeamReopensMembershipAndMakesActive() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let team = Team(name: "Platform", color: .purple)
        _ = service.addTeam(team)

        let person = Person(
            firstName: "Sam",
            lastName: "Rivera",
            currentTitle: "Staff Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        container.mainContext.insert(person)
        try service.addPersonToTeam(personId: person.id, teamId: team.id)

        service.softDeleteTeam(id: team.id)
        #expect(service.getTeamMembers(teamId: team.id).isEmpty)

        service.restoreTeam(id: team.id)
        #expect(service.getArchivedTeams().isEmpty)
        #expect(service.teams.contains { $0.id == team.id })
        #expect(service.getTeamMembers(teamId: team.id) == [person.id])
    }

    @Test func selectedTeamComputedProperty() throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        #expect(service.selectedTeam == nil)
        let team = Team(name: "Design", color: .mint)
        _ = service.addTeam(team)
        #expect(service.selectedTeam?.id == team.id)

        service.selectTeam(id: nil)
        #expect(service.selectedTeam == nil)
    }
}
