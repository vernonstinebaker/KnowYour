import Testing
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
struct ServiceIntegrationTests {
    
    // MARK: - PersonService + TeamService Integration
    
    @Test func testPersonServiceTeamServiceMembershipIntegration() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        
        // Create test people
        let alice = PersonFactory.make(first: "Alice", last: "Engineer", title: "Senior Engineer")
        let bob = PersonFactory.make(first: "Bob", last: "Designer", title: "UX Designer")
        let charlie = PersonFactory.make(first: "Charlie", last: "Manager", title: "Engineering Manager")
        
        try await personService.savePerson(alice)
        try await personService.savePerson(bob)
        try await personService.savePerson(charlie)
        
        #expect(personService.people.count == 3)
        
        // Create teams
        let engineeringTeam = TeamFactory.make(name: "Engineering", color: .blue)
        let designTeam = TeamFactory.make(name: "Design", color: .green)
        
        teamService.addTeam(engineeringTeam)
        teamService.addTeam(designTeam)
        
        #expect(teamService.teams.count == 2)
        
        // Test adding people to teams
        try teamService.addPersonToTeam(personId: alice.id, teamId: engineeringTeam.id)
        try teamService.addPersonToTeam(personId: charlie.id, teamId: engineeringTeam.id)
        try teamService.addPersonToTeam(personId: bob.id, teamId: designTeam.id)
        
        // Verify team membership
        let updatedEngineering = teamService.team(for: engineeringTeam.id)
        let updatedDesign = teamService.team(for: designTeam.id)
        
        let engineeringMembers = teamService.getTeamMembers(teamId: engineeringTeam.id)
        let designMembers = teamService.getTeamMembers(teamId: designTeam.id)
        
        #expect(engineeringMembers.count == 2)
        #expect(engineeringMembers.contains(alice.id) == true)
        #expect(engineeringMembers.contains(charlie.id) == true)
        
        #expect(designMembers.count == 1)
        #expect(designMembers.contains(bob.id) == true)
        
        // Test removing person from team
        try teamService.removePersonFromTeam(personId: alice.id, teamId: engineeringTeam.id)
        
        let finalEngineering = teamService.team(for: engineeringTeam.id)
        let finalEngineeringMembers = teamService.getTeamMembers(teamId: engineeringTeam.id)
        #expect(finalEngineeringMembers.count == 1)
        #expect(finalEngineeringMembers.contains(charlie.id) == true)
        #expect(finalEngineeringMembers.contains(alice.id) == false)
        
        // Test person deletion affects team membership
        try await personService.deletePerson(withId: charlie.id)
        
        #expect(personService.people.count == 2)
        // Note: Team membership cleanup on person deletion would need to be tested
        // if that functionality is implemented in the services
    }
    
    @Test func testMultipleTeamMembership() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        
        // Create person
        let alice = PersonFactory.make(first: "Alice", last: "Johnson", title: "Full Stack Engineer")
        try await personService.savePerson(alice)
        
        // Create multiple teams
        let frontendTeam = TeamFactory.make(name: "Frontend", color: .blue)
        let backendTeam = TeamFactory.make(name: "Backend", color: .red)
        let devopsTeam = TeamFactory.make(name: "DevOps", color: .orange)
        
        teamService.addTeam(frontendTeam)
        teamService.addTeam(backendTeam)
        teamService.addTeam(devopsTeam)
        
        // Add person to multiple teams
        try teamService.addPersonToTeam(personId: alice.id, teamId: frontendTeam.id)
        try teamService.addPersonToTeam(personId: alice.id, teamId: backendTeam.id)
        try teamService.addPersonToTeam(personId: alice.id, teamId: devopsTeam.id)
        
        // Verify person is in all teams
        let frontendMembers = teamService.getTeamMembers(teamId: frontendTeam.id)
        let backendMembers = teamService.getTeamMembers(teamId: backendTeam.id)
        let devopsMembers = teamService.getTeamMembers(teamId: devopsTeam.id)
        
        #expect(frontendMembers.contains(alice.id) == true)
        #expect(backendMembers.contains(alice.id) == true)
        #expect(devopsMembers.contains(alice.id) == true)
        
        // Test removing from one team doesn't affect others
        try teamService.removePersonFromTeam(personId: alice.id, teamId: backendTeam.id)
        
        let updatedFrontendMembers = teamService.getTeamMembers(teamId: frontendTeam.id)
        let updatedBackendMembers = teamService.getTeamMembers(teamId: backendTeam.id)
        let updatedDevopsMembers = teamService.getTeamMembers(teamId: devopsTeam.id)
        
        #expect(updatedFrontendMembers.contains(alice.id) == true)
        #expect(updatedBackendMembers.contains(alice.id) == false)
        #expect(updatedDevopsMembers.contains(alice.id) == true)
    }
    
    // MARK: - Service + DataExportService Integration
    
    @Test func testPersonTeamDataExportServiceIntegration() async throws {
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
        
        // Create integrated test data
        let people = [
            PersonFactory.make(first: "Alice", last: "Anderson", title: "Senior Engineer"),
            PersonFactory.make(first: "Bob", last: "Brown", title: "Product Manager"),
            PersonFactory.make(first: "Carol", last: "Chen", title: "Designer")
        ]
        
        for person in people {
            try await personService.savePerson(person)
        }
        
        let teams = [
            TeamFactory.make(name: "Engineering", color: .blue),
            TeamFactory.make(name: "Design", color: .green)
        ]
        
        for team in teams {
            teamService.addTeam(team)
        }

        // Create membership records
        try teamService.addPersonToTeam(personId: people[0].id, teamId: teams[0].id)
        try teamService.addPersonToTeam(personId: people[1].id, teamId: teams[0].id)
        try teamService.addPersonToTeam(personId: people[2].id, teamId: teams[1].id)
        
        // Test full data export
        let fullExport = try await exportService.buildExport(options: .init(scope: .all))
        
        #expect(fullExport.people.count == 3)
        #expect(fullExport.teams.count == 2)
        #expect(fullExport.validateIntegrity())
        
        // Verify people are exported correctly
        let exportedAlice = fullExport.people.first { $0.firstName == "Alice" }
        #expect(exportedAlice != nil)
        #expect(exportedAlice?.lastName == "Anderson")
        #expect(exportedAlice?.currentTitle == "Senior Engineer")
        
        // Verify teams are exported correctly
        let exportedEngineering = fullExport.teams.first { $0.name == "Engineering" }
        #expect(exportedEngineering != nil)
        #expect(exportedEngineering?.colorName == "blue")
        #expect(exportedEngineering?.memberIds.count == 2)
        
        // Test team-scoped export
        let engineeringTeam = teams[0]
        let teamExport = try await exportService.buildExport(options: .init(scope: .team(engineeringTeam.id)))
        
        #expect(teamExport.people.count == 2) // Alice and Bob
        #expect(teamExport.teams.count == 1) // Engineering team only
        #expect(teamExport.validateIntegrity())
        
        // Test round-trip integrity
        let jsonData = try exportService.exportAsJSON(fullExport)
        let importedExport = try await exportService.importFromJSON(jsonData)
        
        #expect(importedExport.people.count == fullExport.people.count)
        #expect(importedExport.teams.count == fullExport.teams.count)
        #expect(importedExport.validateIntegrity())
    }
    
    // MARK: - Concurrent Operations Integration
    
    @Test func testConcurrentServiceOperations() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        
        // Create multiple teams concurrently (return IDs to avoid non-Sendable models)
        let createdTeamIDs = try await withThrowingTaskGroup(of: UUID.self) { group in
            for index in 1...5 {
                group.addTask { () async -> UUID in
                    return await MainActor.run {
                        let team = TeamFactory.make(name: "Team \(index)", color: .blue)
                        teamService.addTeam(team)
                        return team.id
                    }
                }
            }
            var ids: [UUID] = []
            for try await id in group {
                ids.append(id)
            }
            return ids
        }
        
        #expect(createdTeamIDs.count == 5)
        #expect(teamService.teams.count == 5)
        
        // Create multiple people concurrently (return IDs to avoid non-Sendable models)
        let createdPeopleIDs = try await withThrowingTaskGroup(of: UUID.self) { group in
            for index in 1...10 {
                group.addTask {
                    let person = PersonFactory.make(first: "Person", last: "\(index)", title: "Role \(index)")
                    try await personService.savePerson(person)
                    return person.id
                }
            }
            var ids: [UUID] = []
            for try await id in group {
                ids.append(id)
            }
            return ids
        }
        
        #expect(createdPeopleIDs.count == 10)
        #expect(personService.people.count == 10)
        
        // Test concurrent team membership operations
        _ = try await withThrowingTaskGroup(of: Void.self) { group in
            for (personId, teamId) in zip(createdPeopleIDs.prefix(5), createdTeamIDs) {
                group.addTask {
                    try await MainActor.run {
                        try teamService.addPersonToTeam(personId: personId, teamId: teamId)
                    }
                }
            }
            for try await _ in group {
                // Complete all membership operations
            }
        }
        
        // Verify all memberships were created
        for (index, teamId) in createdTeamIDs.enumerated() {
            let teamMembers = teamService.getTeamMembers(teamId: teamId)
            #expect(teamMembers.count == 1)
            #expect(teamMembers.contains(createdPeopleIDs[index]) == true)
        }
    }
    
    // MARK: - Error Handling Integration
    
    @Test func testServiceErrorHandlingIntegration() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        
        // Test adding person to non-existent team should throw error
        let person = PersonFactory.make(first: "Alice", last: "Test", title: "Engineer")
        try await personService.savePerson(person)
        
        let nonExistentTeamId = UUID()
        
        // Adding to non-existent team should throw TeamServiceError.teamNotFound
        do {
            try teamService.addPersonToTeam(personId: person.id, teamId: nonExistentTeamId)
            Issue.record("Expected TeamServiceError.teamNotFound but no error was thrown")
        } catch let error as TeamServiceError {
            #expect(error == .teamNotFound(nonExistentTeamId))
        } catch {
            Issue.record("Expected TeamServiceError but got: \(error)")
        }
        
        // Verify person wasn't added to any team
        let allTeams = teamService.teams
        for team in allTeams {
            let teamMembers = teamService.getTeamMembers(teamId: team.id)
            #expect(teamMembers.contains(person.id) == false)
        }
        
        // Test removing person from non-existent team should throw error
        do {
            try teamService.removePersonFromTeam(personId: person.id, teamId: nonExistentTeamId)
            Issue.record("Expected TeamServiceError.teamNotFound but no error was thrown")
        } catch let error as TeamServiceError {
            #expect(error == .teamNotFound(nonExistentTeamId))
        } catch {
            Issue.record("Expected TeamServiceError but got: \(error)")
        }
        
        // Should not crash and no state should change
        #expect(personService.people.count == 1)
        #expect(teamService.teams.count == 0)
    }
    
    // MARK: - State Synchronization Integration
    
    @Test func testServiceStateSynchronization() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        
        // Create person and team
        let person = PersonFactory.make(first: "Alice", last: "Johnson", title: "Engineer")
        try await personService.savePerson(person)
        
        let team = TeamFactory.make(name: "Engineering", color: .blue)
        teamService.addTeam(team)
        
        // Initial state
        #expect(personService.people.count == 1)
        #expect(teamService.teams.count == 1)
        let initialTeamMembers = teamService.getTeamMembers(teamId: team.id)
        #expect(initialTeamMembers.isEmpty == true)
        
        // Add person to team
        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        
        // Verify state is synchronized
        let updatedTeam = teamService.team(for: team.id)
        let updatedTeamMembers = teamService.getTeamMembers(teamId: team.id)
        #expect(updatedTeamMembers.count == 1)
        #expect(updatedTeamMembers.contains(person.id) == true)
        
        // Update person
        person.currentTitle = "Senior Engineer"
        person.updateLastModified()
        try await personService.savePerson(person)
        
        // Verify person update doesn't affect team membership
        let stillUpdatedTeam = teamService.team(for: team.id)
        let stillUpdatedTeamMembers = teamService.getTeamMembers(teamId: team.id)
        #expect(stillUpdatedTeamMembers.count == 1)
        #expect(stillUpdatedTeamMembers.contains(person.id) == true)
        
        // Verify person was actually updated
        let updatedPerson = personService.people.first { $0.id == person.id }
        #expect(updatedPerson?.currentTitle == "Senior Engineer")
    }
}