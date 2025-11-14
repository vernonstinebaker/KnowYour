import XCTest
@testable import KnowYourCore
import SwiftData

class TeamServiceMembershipTests: XCTestCase {

    var container: ModelContainer!
    var teamService: TeamService!

    @MainActor
    override func setUpWithError() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(
            for: Team.self,
            Person.self,
            TeamMembership.self,
            configurations: config
        )
        teamService = TeamService(container: container)
    }

    @MainActor
    func testRemovePersonFromTeam_ClosesMembership() throws {
        // 1. Create a person and a team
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

        // 2. Add the person to the team
        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        // 3. Verify that an active membership exists
        var history = teamService.getTeamMembershipHistory(for: person.id)
        XCTAssertEqual(history.count, 1)
        XCTAssertTrue(history[0].isActive)
        XCTAssertNil(history[0].endDate)

        // 4. Remove the person from the team
        try teamService.removePersonFromTeam(personId: person.id, teamId: team.id)

        // 5. Verify that the membership is now inactive
        history = teamService.getTeamMembershipHistory(for: person.id)
        XCTAssertEqual(history.count, 1)
        XCTAssertFalse(history[0].isActive)
        XCTAssertNotNil(history[0].endDate)
    }
}
