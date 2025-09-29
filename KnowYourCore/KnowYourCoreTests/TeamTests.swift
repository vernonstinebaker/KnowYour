import Testing
import Foundation
@testable import KnowYourCore

struct TeamTests {
    
    // MARK: - Team Model Tests
    
    @Test func testTeamInitialization() async throws {
        let team = Team(name: "Engineering")
        
        #expect(team.name == "Engineering")
        #expect(team.members.isEmpty)
        #expect(team.createdDate != nil)
        #expect(team.updatedDate == team.createdDate)
    }
    
    @Test func testTeamWithMembers() async throws {
        let person1 = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )
        
        let person2 = Person(
            firstName: "Jane",
            lastName: "Smith",
            currentTitle: "Senior Engineer", 
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        
        let team = Team(name: "Engineering", members: [person1, person2])
        
        #expect(team.name == "Engineering")
        #expect(team.members.count == 2)
        #expect(team.members.contains(where: { $0.firstName == "John" }))
        #expect(team.members.contains(where: { $0.firstName == "Jane" }))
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
    
    @Test func testTeamCodable() async throws {
        let person = Person(
            firstName: "John",
            lastName: "Doe", 
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )
        
        let originalTeam = Team(name: "Engineering", members: [person])
        
        // Encode
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(originalTeam)
        
        // Decode
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decodedTeam = try decoder.decode(Team.self, from: data)
        
        #expect(decodedTeam.name == originalTeam.name)
        #expect(decodedTeam.members.count == originalTeam.members.count)
        #expect(decodedTeam.members.first?.firstName == "John")
        #expect(decodedTeam.createdDate == originalTeam.createdDate)
        #expect(decodedTeam.updatedDate == originalTeam.updatedDate)
        
        // Note: ID should not be encoded/decoded per the CodingKeys exclusion
        #expect(decodedTeam.id != originalTeam.id)
    }
    
    @Test func testTeamDisplayName() async throws {
        let team = Team(name: "Engineering Team")
        #expect(team.displayName == "Engineering Team")
        
        let emptyNameTeam = Team(name: "")
        #expect(emptyNameTeam.displayName == "")
    }
    
    @Test func testTeamMemberCount() async throws {
        let emptyTeam = Team(name: "Empty Team")
        #expect(emptyTeam.memberCount == 0)
        
        let person1 = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )
        
        let person2 = Person(
            firstName: "Jane", 
            lastName: "Smith",
            currentTitle: "Senior Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        
        let teamWithMembers = Team(name: "Engineering", members: [person1, person2])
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
        let originalUpdatedDate = team.updatedDate
        
        #expect(originalCreatedDate == originalUpdatedDate)
        
        // In a real scenario, updatedDate would be modified when team is updated
        // This tests that the dates are properly initialized
        #expect(abs(originalCreatedDate.timeIntervalSinceNow) < 1.0) // Created within last second
    }
}