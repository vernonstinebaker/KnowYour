import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct TeamManagementSheetSnapshotTests {
    @Test @MainActor
    func testInlineActionsAppearForEachTeamRow() async throws {
        let container = try TestModelContainerFactory.make()
        let teamService = TeamService(container: container)
        let personService = PersonService(persistenceService: InMemoryPersistenceService())

        // Seed teams
        let team1 = Team(name: "Engineering", color: .blue)
        team1.teamDescription = "Software development and technical teams"
        teamService.addTeam(team1)
        
        let team2 = Team(name: "Marketing", color: .orange)
        team2.teamDescription = "Brand marketing and growth teams"
        teamService.addTeam(team2)

        let view = TeamManagementSheet()
            .environmentObject(teamService)
            .environmentObject(personService)

        let text = SnapshotHelper.snapshot(view)
        // Verify identifiers for inline actions exist
        #expect(text.contains("team.row.edit.\(team1.id)"))
        #expect(text.contains("team.row.delete.\(team1.id)"))
        #expect(text.contains("team.row.edit.\(team2.id)"))
        #expect(text.contains("team.row.delete.\(team2.id)"))
    }
}
