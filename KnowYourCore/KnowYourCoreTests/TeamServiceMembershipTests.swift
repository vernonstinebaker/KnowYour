import Foundation
@testable import KnowYourCore
import SwiftData
import Testing

@MainActor
struct TeamServiceMembershipTests {
    private let container: ModelContainer
    private let teamService: TeamService

    init() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(
            for: Team.self,
            Person.self,
            TeamMembership.self,
            configurations: config
        )
        teamService = TeamService(container: container)
    }

    @Test func removePersonFromTeamClosesMembership() throws {
        let person = Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Tester",
            onboardDate: Date(),
            onboardTitle: "Tester"
        )
        let team = Team(name: "Test Team")

        container.mainContext.insert(person)
        container.mainContext.insert(team)

        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        var history = teamService.getTeamMembershipHistory(for: person.id)
        #expect(history.count == 1)
        #expect(history[0].isActive)
        #expect(history[0].endDate == nil)

        try teamService.removePersonFromTeam(personId: person.id, teamId: team.id)

        history = teamService.getTeamMembershipHistory(for: person.id)
        #expect(history.count == 1)
        #expect(!history[0].isActive)
        #expect(history[0].endDate != nil)
    }
}
