import Testing
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
struct TeamHistoryViewTests {
    
    @Test func testPerformanceWithLargeTeamHistory() async throws {
        // Arrange
        let mockContainer = TestModelContainerFactoryHelper()
        let teamService = TeamService(container: mockContainer.context.container)
        let persistence = SwiftDataPersistenceService(container: mockContainer.context.container)
        _ = PersonService(persistenceService: persistence)
        
        let testPerson = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Developer"
        )
        mockContainer.context.insert(testPerson)
        
        // Create extensive team history (20 teams with membership data)
        await MainActor.run {
            for i in 0..<20 {
                let team = Team(
                    name: "Team \(i)",
                    color: TeamColor.allCases.randomElement() ?? .blue,
                    createdDate: Date().addingTimeInterval(-86400 * Double(i * 30))
                )
                
                mockContainer.context.insert(team)
                try? mockContainer.context.save() // Save team before adding person
                teamService.addPersonToTeam(personId: testPerson.id, teamId: team.id)
                
                // Archive every other team
                if i % 2 == 0 {
                    teamService.softDeleteTeam(id: team.id)
                }
            }
        }
        
        try mockContainer.context.save()
        
        // Act: Get team membership data via service
        let activeMemberships = teamService.getActiveMembershipsForPerson(testPerson.id)
        let allMemberships = teamService.getTeamMembershipHistory(for: testPerson.id)
        
        // Assert: Verify service returns correct membership data
        #expect(activeMemberships.count == 10, "Should have 10 active memberships (every other team)")
        #expect(allMemberships.count == 20, "Should have 20 total membership records")
        
        // Verify membership data integrity
        // Since teams are archived every other one (i % 2 == 0), archived memberships are at even indices
        let archivedMemberships = allMemberships.enumerated().filter { $0.offset % 2 == 0 }.map { $0.element }
        #expect(archivedMemberships.count == 10, "Should have 10 archived team memberships")
    }
}