import Testing
import Foundation
@testable import KnowYourCore

struct TeamTests {
    
    // MARK: - Team Model Tests
    
    @Test func testTeamInitialization() async throws {
        let team = Team(name: "Engineering")
        
        #expect(team.name == "Engineering")
        #expect(team.memberIds.isEmpty)
        #expect(team.createdDate <= Date())
        #expect(team.modifiedDate == team.createdDate)
    }
    
    @Test func testTeamWithMembers() async throws {
        let person1 = PersonFactory.make(first: "John", last: "Doe", title: "Engineer")
        let person2 = PersonFactory.make(first: "Jane", last: "Smith", title: "Senior Engineer")
        let team = Team(name: "Engineering", memberIds: [person1.id, person2.id])
        
        #expect(team.name == "Engineering")
        #expect(team.memberIds.count == 2)
        #expect(team.memberIds.contains(person1.id))
        #expect(team.memberIds.contains(person2.id))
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
        let person = PersonFactory.make(first: "John", last: "Doe", title: "Engineer")
        let originalTeam = Team(name: "Engineering", memberIds: [person.id])
        let dto = TeamDTO(model: originalTeam, memberIds: Array(originalTeam.memberIds))
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(dto)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(TeamDTO.self, from: data)
        #expect(decoded.name == originalTeam.name)
        #expect(decoded.memberIds.count == 1)
        #expect(decoded.memberIds.first == person.id)
        let rebuilt = decoded.toModel()
        #expect(rebuilt.name == originalTeam.name)
    }
    
    @Test func testTeamDisplayName() async throws {
        let team = Team(name: "Engineering Team")
        #expect(team.name == "Engineering Team")
        let emptyNameTeam = Team(name: "")
        #expect(emptyNameTeam.name == "")
    }
    
    @Test func testTeamMemberCount() async throws {
        let emptyTeam = Team(name: "Empty Team")
        #expect(emptyTeam.memberCount == 0)
        
        let person1 = PersonFactory.make(first: "John", last: "Doe", title: "Engineer")
        let person2 = PersonFactory.make(first: "Jane", last: "Smith", title: "Senior Engineer")
        let teamWithMembers = Team(name: "Engineering", memberIds: [person1.id, person2.id])
        #expect(teamWithMembers.memberCount == 2)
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
        
        #expect(originalCreatedDate == originalModifiedDate)
        #expect(abs(originalCreatedDate.timeIntervalSinceNow) < 1.0)
    }
}