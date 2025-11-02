import Testing
import KnowYourCore

/// Unit tests for Team model validation logic
/// Moved from UI tests to unit tests as this tests model data, not UI
@MainActor
@Suite(.serialized)
struct TeamModelValidationTests {
    
    private var sampleTeam: Team {
        Team(name: "Engineering", color: .blue, memberIds: Set())
    }
    
    private var sampleTeamGreen: Team {
        Team(name: "Design", color: .green, memberIds: Set())
    }
    
    private var sampleTeamRed: Team {
        Team(name: "Marketing", color: .red, memberIds: Set())
    }

    @Test func testTeamDataValidation() {
        // Test team data structure validation
        let team = sampleTeam
        
        #expect(team.name == "Engineering")
        #expect(team.color == .blue)
        #expect(team.memberIds.isEmpty)
        #expect(team.id != nil)
    }
    
    @Test func testTeamColorHandling() {
        // Test different team colors without UI rendering
        let blueTeam = sampleTeam
        let greenTeam = sampleTeamGreen
        let redTeam = sampleTeamRed
        
        #expect(blueTeam.color == .blue)
        #expect(greenTeam.color == .green)
        #expect(redTeam.color == .red)
        
        #expect(blueTeam.name == "Engineering")
        #expect(greenTeam.name == "Design")
        #expect(redTeam.name == "Marketing")
    }
    
    @Test func testTeamNameHandling() {
        // Test team name validation and processing
        let normalTeam = sampleTeam
        let longNameTeam = Team(name: "Really Long Team Name That Should Truncate", color: .purple, memberIds: Set())
        
        #expect(normalTeam.name == "Engineering")
        #expect(longNameTeam.name == "Really Long Team Name That Should Truncate")
        #expect(!longNameTeam.name.isEmpty)
    }
}