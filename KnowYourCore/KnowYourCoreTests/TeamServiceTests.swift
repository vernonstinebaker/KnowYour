import Testing
import SwiftData
@testable import KnowYourCore

struct TeamServiceTests {
    
    @Test func testInitialization() async throws {
        let container = try ModelContainer(for: Team.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let service = TeamService(container: container)
        
        // No default teams should exist on initialization
        #expect(service.teams.isEmpty)
    }
    
    @Test func testAddTeam() async throws {
        let container = try ModelContainer(for: Team.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let service = TeamService(container: container)
        
        let initialCount = service.teams.count
        
        let newTeam = Team(name: "Engineering", teamDescription: "Software development team")
        service.addTeam(newTeam)
        
        #expect(service.teams.count == initialCount + 1)
        #expect(service.teams.contains { $0.id == newTeam.id })
    }
    
    @Test func testUpdateTeam() async throws {
        let container = try ModelContainer(for: Team.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let service = TeamService(container: container)
        
        guard let team = service.teams.first else {
            Issue.record("No team found")
            return
        }
        
        let originalModified = team.modifiedDate
        team.name = "Updated Name"
        service.updateTeam(team)
        
        let updatedTeam = service.team(for: team.id)
        #expect(updatedTeam?.name == "Updated Name")
        #expect(updatedTeam?.modifiedDate > originalModified)
    }
    
    @Test func testDeleteTeam() async throws {
        let container = try ModelContainer(for: Team.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let service = TeamService(container: container)

        let newTeam = Team(name: "To Delete")
        service.addTeam(newTeam)

        let initialCount = service.teams.count

        service.deleteTeam(id: newTeam.id)

        #expect(service.teams.count == initialCount - 1)
        #expect(service.team(for: newTeam.id) == nil)
    }

    @Test func testSelectedTeamFallbackAfterDeletion() async throws {
        let container = try ModelContainer(for: Team.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let service = TeamService(container: container)

        let teamA = Team(name: "Team A")
        let teamB = Team(name: "Team B")
        service.addTeam(teamA)
        service.addTeam(teamB)

        // Select teamA explicitly
        service.selectTeam(id: teamA.id)
        #expect(service.selectedTeamId == teamA.id)

        // Delete selected team
        service.deleteTeam(id: teamA.id)

        // Expect selection to move to remaining team (teamB) or nil if none
        #expect(service.selectedTeamId == teamB.id)
    }
    
    @Test func testAddPersonToTeam() async throws {
        let container = try ModelContainer(for: Team.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let service = TeamService(container: container)
        
        guard let team = service.teams.first else {
            Issue.record("No team found")
            return
        }
        
        let personId = UUID()
        service.addPersonToTeam(personId: personId, teamId: team.id)
        
        let updatedTeam = service.team(for: team.id)
        #expect(updatedTeam?.memberIds.contains(personId) == true)
    }
    
    @Test func testRemovePersonFromTeam() async throws {
        let container = try ModelContainer(for: Team.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let service = TeamService(container: container)
        
        guard let team = service.teams.first else {
            Issue.record("No team found")
            return
        }
        
        let personId = UUID()
        service.addPersonToTeam(personId: personId, teamId: team.id)
        
        service.removePersonFromTeam(personId: personId, teamId: team.id)
        
        let updatedTeam = service.team(for: team.id)
        #expect(updatedTeam?.memberIds.contains(personId) == false)
    }
    
    @Test func testTeamsContainingPerson() async throws {
        let container = try ModelContainer(for: Team.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let service = TeamService(container: container)
        
        let newTeam = Team(name: "Design")
        service.addTeam(newTeam)
        
        let personId = UUID()
        service.addPersonToTeam(personId: personId, teamId: newTeam.id)
        
        let containing = service.teams(containing: personId)
        #expect(containing.count == 1)
        #expect(containing.first?.id == newTeam.id)
    }
}
