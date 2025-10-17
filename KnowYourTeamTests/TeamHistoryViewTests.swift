import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
struct TeamHistoryViewTests {
    
    @Test func testPerformanceWithLargeTeamHistory() async throws {
        // Arrange
        let mockContainer = TestModelContainerFactoryHelper()
        let teamService = TeamService(modelContext: mockContainer.context)
        let personService = PersonService(modelContext: mockContainer.context)
        
        let testPerson = PersonFactoryHelper.createPerson(firstName: "John", lastName: "Doe")
        mockContainer.context.insert(testPerson)
        
        // Create extensive team history (20 teams with membership data)
        for i in 0..<20 {
            let team = Team(
                name: "Team \(i)",
                colorHex: "#\(String(format: "%06X", Int.random(in: 0...0xFFFFFF)))",
                createdDate: Date().addingTimeInterval(-86400 * Double(i * 30))
            )
            
            // Alternate between current and archived
            if i % 2 == 0 {
                team.isDeleted = true
                team.deletedDate = Date().addingTimeInterval(-86400 * Double(i * 15))
            }
            
            mockContainer.context.insert(team)
            teamService.addPersonToTeam(personId: testPerson.id, teamId: team.id)
        }
        
        try mockContainer.context.save()
        
        // Act: Get team membership data via service
        let activeMemberships = teamService.getActiveMembershipsForPerson(testPerson)
        let allMemberships = teamService.getTeamMembershipHistory(for: testPerson)
        
        // Assert: Verify service returns correct membership data
        #expect(activeMemberships.count == 10, "Should have 10 active memberships (every other team)")
        #expect(allMemberships.count == 20, "Should have 20 total membership records")
        
        // Verify membership data integrity
        let archivedMemberships = allMemberships.filter { membership in
            if let team = teamService.teams.first(where: { $0.id == membership.teamId }) {
                return team.isDeleted
            }
            return false
        }
        #expect(archivedMemberships.count == 10, "Should have 10 archived team memberships")
    }
}