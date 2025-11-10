import Testing
import SwiftUI
import SwiftData
@testable import KnowYourCore
@testable import KnowYourTeam

@MainActor
struct AddPersonToTeamSelectionTests {
    @Test
    func testAddPersonFromSelectedTeamAssignsMembership() async throws {
        // Arrange services
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let teamService = TeamService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let settingsService = SettingsService(persistenceService: persistence)
        let router = Router()

        // Seed a team and select it
        let team = Team(name: "Engineering")
        teamService.addTeam(team)
        teamService.selectTeam(id: team.id)

        // Act: simulate AddPerson sheet opened with selected team
        router.showAddPerson(for: teamService.selectedTeamId)
        guard case .addPerson(let teamId)? = router.presentedSheet else {
            Issue.record("Expected addPerson sheet with team context")
            return
        }
        #expect(teamId == team.id)

        // Simulate AddPersonView save callback
        let created = try await personService.addPerson(
            firstName: "Jane",
            lastName: "Doe",
            title: "Engineer",
            onboardDate: Date()
        )

        // Mirror ContentView's onSave behavior
        if let teamId {
            try? teamService.addPersonToTeam(personId: created.id, teamId: teamId)
            teamService.selectTeam(id: teamId)
        }

        // Assert membership created
        let members = teamService.getTeamMembers(teamId: team.id)
        #expect(members.contains(created.id))
    }

    @Test
    func testAddPersonWithNoSelectedTeamDoesNotAssignMembership() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let teamService = TeamService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let router = Router()

        // No team selected
        #expect(teamService.selectedTeamId == nil)

        // Open AddPerson without team
        router.showAddPerson(for: nil)
        guard case .addPerson(let teamId)? = router.presentedSheet else {
            Issue.record("Expected addPerson sheet without team context")
            return
        }
        #expect(teamId == nil)

        let created = try await personService.addPerson(
            firstName: "Alex",
            lastName: "Smith",
            title: "Designer",
            onboardDate: Date()
        )

        if let teamId {
            try? teamService.addPersonToTeam(personId: created.id, teamId: teamId)
        }

        // Assert no memberships exist
        for team in teamService.teams {
            #expect(teamService.getTeamMembers(teamId: team.id).contains(created.id) == false)
        }
    }
}