import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@MainActor
struct TeamServiceTests {
    
    @Test func testInitialization() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        // No default teams should exist on initialization
        #expect(service.teams.isEmpty)
    }
    
    @Test func testAddTeam() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        let initialCount = service.teams.count
        
        let newTeam = Team(name: "Engineering", teamDescription: "Software development team")
        _ = await service.addTeam(newTeam)
        
        #expect(service.teams.count == initialCount + 1)
        #expect(service.teams.contains { $0.id == newTeam.id })
    }
    
    @Test func testUpdateTeam() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        let team: Team
        if let existing = service.teams.first { team = existing } else {
            let created = Team(name: "Initial Team")
            _ = await service.addTeam(created)
            team = created
        }
        
        let originalModified = team.modifiedDate
        team.name = "Updated Name"
        service.updateTeam(team)
        
        let updatedTeam = try #require(service.team(for: team.id))
        #expect(updatedTeam.name == "Updated Name")
        #expect(updatedTeam.modifiedDate > originalModified)
    }
    
    @Test func testDeleteTeam() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let newTeam = Team(name: "To Delete")
        _ = await service.addTeam(newTeam)

        let initialCount = service.teams.count

        service.deleteTeam(id: newTeam.id)

        #expect(service.teams.count == initialCount - 1)
        #expect(service.team(for: newTeam.id) == nil)
    }

    @Test func testSelectedTeamFallbackAfterDeletion() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)

        let teamA = Team(name: "Team A")
        let teamB = Team(name: "Team B")
        _ = await service.addTeam(teamA)
        _ = await service.addTeam(teamB)

        // Select teamA explicitly
        service.selectTeam(id: teamA.id)
        #expect(service.selectedTeamId == teamA.id)

        // Delete selected team
        service.deleteTeam(id: teamA.id)

        // Expect selection to move to remaining team (teamB) or nil if none
        #expect(service.selectedTeamId == teamB.id)
    }
    
    @Test func testAddPersonToTeam() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        let team: Team
        if let existing = service.teams.first { team = existing } else {
            let created = Team(name: "Initial Team")
            _ = await service.addTeam(created)
            team = created
        let person = Person(firstName: "John", lastName: "Doe", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
                let personId = person.id
                let modelContext = container.mainContext
                modelContext.insert(person)
                try await service.addPersonToTeam(personId: personId, teamId: team.id)
                
                let updatedTeam = service.team(for: team.id)
                #expect(service.getTeamMembers(teamId: team.id).contains(personId) == true)
            }
    }
    
    @Test func testRemovePersonFromTeam() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        let team: Team
        if let existing = service.teams.first { team = existing } else {
            let created = Team(name: "Initial Team")
            _ = await service.addTeam(created)
            team = created
        }
        let person = Person(firstName: "John", lastName: "Doe", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
        let personId = person.id
        let modelContext = container.mainContext
        modelContext.insert(person)
        try service.addPersonToTeam(personId: personId, teamId: team.id)
        
        try service.removePersonFromTeam(personId: personId, teamId: team.id)
        
        let updatedTeam = service.team(for: team.id)
        #expect(service.getTeamMembers(teamId: team.id).contains(personId) == false)
    }
    
    @Test func testTeamsContainingPerson() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        let newTeam = Team(name: "Design")
        _ = await service.addTeam(newTeam)
        
        let person = Person(firstName: "John", lastName: "Doe", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
        let personId = person.id
        let modelContext = container.mainContext
        modelContext.insert(person)
        try service.addPersonToTeam(personId: personId, teamId: newTeam.id)
        
        let containing = service.teams(containing: personId)
        #expect(containing.count == 1)
        #expect(containing.first?.id == newTeam.id)
    }
    
    @Test func testEditTeamNameUpdate() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        let originalTeam = Team(name: "Original Name", teamDescription: "Original Description", color: .blue)
        _ = await service.addTeam(originalTeam)
        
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
    
    @Test func testEditTeamDescriptionClearance() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        let teamWithDescription = Team(name: "Test Team", teamDescription: "Original Description", color: .blue)
        _ = await service.addTeam(teamWithDescription)
        
        // Clear the description as EditTeamView would when description is empty
        teamWithDescription.teamDescription = nil
        service.updateTeam(teamWithDescription)
        
        let updatedTeam = service.team(for: teamWithDescription.id)
        #expect(updatedTeam?.teamDescription == nil)
    }
    
    @Test func testEditTeamColorChange() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        let team = Team(name: "Color Test Team", color: .blue)
        _ = await service.addTeam(team)
        
        // Test all color options like EditTeamView allows
        let allColors: [TeamColor] = [.red, .orange, .yellow, .green, .teal, .blue, .indigo, .purple, .pink, .mint]
        
        for color in allColors {
            team.color = color
            service.updateTeam(team)
            
            let updatedTeam = service.team(for: team.id)
            #expect(updatedTeam?.color == color)
        }
    }
    
    @Test func testEditTeamNameValidation() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        let team = Team(name: "Valid Name", color: .blue)
        _ = await service.addTeam(team)
        
        // Test whitespace trimming behavior like EditTeamView
        team.name = "  Trimmed Name  "
        service.updateTeam(team)
        
        // Note: The actual trimming happens in EditTeamView.saveChanges(), 
        // but we're testing that the service properly handles the trimmed value
        let updatedTeam = service.team(for: team.id)
        #expect(updatedTeam?.name == "  Trimmed Name  ") // Service saves exactly what it receives
    }
    
    @Test func testEditTeamPersistenceAfterReload() async throws {
        let container = try TestModelContainerFactory.make()
        let service = TeamService(container: container)
        
        let team = Team(name: "Persistence Test", teamDescription: "Original", color: .blue)
        _ = await service.addTeam(team)
        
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
}
