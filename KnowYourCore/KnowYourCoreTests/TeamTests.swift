import Testing
import Foundation
@testable import KnowYourCore

struct TeamTests {
    
    // MARK: - Team Model Tests
    
    @Test func testTeamInitialization() async throws {
        let team = Team(name: "Engineering")
        
        #expect(team.name == "Engineering")
        
        #expect(team.createdDate <= Date())
        #expect(team.modifiedDate >= team.createdDate)
    }
    
    
    
    @Test func testTeamEquality() async throws {
        let team1 = Team(name: "Engineering")
        let team2 = Team(name: "Engineering")
        
        // Teams with same name should not be equal (different IDs)
        #expect(team1 != team2)
        #expect(team1.id != team2.id)
        
        // Same team should be equal to itself
        #expect(team1 == team1)
    }
    
    @Test func testTeamHashable() async throws {
        let team = Team(name: "Engineering")
        let set: Set<Team> = [team]
        
        #expect(set.contains(team))
        #expect(set.count == 1)
    }
    
    @Test func testTeamDTORoundTrip() async throws {
        let originalTeam = Team(name: "Engineering")
        let dto = TeamDTO(model: originalTeam, memberIds: [])
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(dto)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(TeamDTO.self, from: data)
        #expect(decoded.name == originalTeam.name)
        
        let rebuilt = decoded.toModel()
        #expect(rebuilt.name == originalTeam.name)
    }
    
    @Test func testTeamDisplayName() async throws {
        let team = Team(name: "Engineering Team")
        #expect(team.name == "Engineering Team")
        let emptyNameTeam = Team(name: "")
        #expect(emptyNameTeam.name == "")
    }
    
    
    
    @Test func testTeamValidation() async throws {
        // Test valid team
        let validTeam = Team(name: "Engineering")
        #expect(validTeam.name.trimmingCharacters(in: .whitespacesAndNewlines) == "Engineering")
        
        // Test team with whitespace-only name
        let whitespaceTeam = Team(name: "   ")
        #expect(whitespaceTeam.name == "   ") // Model stores as-is, validation happens in service layer
        
        // Test team with very long name
        let longName = String(repeating: "A", count: 1000)
        let longNameTeam = Team(name: longName)
        #expect(longNameTeam.name.count == 1000)
    }
    
    @Test func testTeamDateUpdates() async throws {
        let team = Team(name: "Engineering")
        let originalCreatedDate = team.createdDate
        let originalModifiedDate = team.modifiedDate
        
        #expect(originalModifiedDate >= originalCreatedDate)
        #expect(abs(originalCreatedDate.timeIntervalSinceNow) < 1.0)
    }
}