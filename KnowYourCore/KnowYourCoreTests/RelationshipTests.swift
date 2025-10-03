import Testing
import Foundation
@testable import KnowYourCore

struct RelationshipTests {
    
    @Test func testRelationshipInitialization() async throws {
        let relationship = Relationship(
            type: .spouse,
            name: "Jane Doe"
        )
        
        #expect(relationship.type == .spouse)
        #expect(relationship.name == "Jane Doe")
        #expect(relationship.birthday == nil)
        #expect(relationship.anniversary == nil)
    }
    
    @Test func testRelationshipWithBirthday() async throws {
        let birthday = Date()
        let relationship = Relationship(
            type: .son,
            name: "Tommy Doe",
            birthday: birthday
        )
        
        #expect(relationship.birthday == birthday)
        #expect(relationship.anniversary == nil)
    }
    
    @Test func testRelationshipWithAnniversary() async throws {
        let anniversary = Date()
        let relationship = Relationship(
            type: .spouse,
            name: "Sarah Smith",
            anniversary: anniversary
        )
        
        #expect(relationship.anniversary == anniversary)
        #expect(relationship.birthday == nil)
    }
    
    @Test func testRelationshipAge() async throws {
        let calendar = Calendar.current
        let birthday = calendar.date(byAdding: .year, value: -25, to: Date())!
        
        let relationship = Relationship(
            type: .sibling,
            name: "Alex Doe",
            birthday: birthday
        )
        
        #expect(relationship.age == 25)
    }
    
    @Test func testRelationshipYearsTogether() async throws {
        let calendar = Calendar.current
        let anniversary = calendar.date(byAdding: .year, value: -10, to: Date())!
        
        let relationship = Relationship(
            type: .spouse,
            name: "Partner Name",
            anniversary: anniversary
        )
        
        #expect(relationship.yearsTogether == 10)
    }
    
    @Test func testRelationshipDescription() async throws {
        let relationship = Relationship(
            type: .daughter,
            name: "Emma"
        )
        
        #expect(relationship.description.contains("Daughter Emma"))
    }
    
    @Test func testRelationshipDescriptionWithAge() async throws {
        let calendar = Calendar.current
        let birthday = calendar.date(byAdding: .year, value: -8, to: Date())!
        
        let relationship = Relationship(
            type: .son,
            name: "Tommy",
            birthday: birthday
        )
        
        let description = relationship.description
        #expect(description.contains("Son Tommy"))
        #expect(description.contains("(age 8)"))
    }
    
    @Test func testRelationshipDescriptionWithYearsTogether() async throws {
        let calendar = Calendar.current
        let anniversary = calendar.date(byAdding: .year, value: -5, to: Date())!
        
        let relationship = Relationship(
            type: .spouse,
            name: "Partner",
            anniversary: anniversary
        )
        
        let description = relationship.description
        #expect(description.contains("Spouse Partner"))
        #expect(description.contains("5 years together"))
    }
}

struct RelationshipTypeTests {
    
    @Test func testRelationshipTypeDisplayNames() async throws {
        #expect(RelationshipType.spouse.displayName == "Spouse")
        #expect(RelationshipType.partner.displayName == "Partner")
        #expect(RelationshipType.son.displayName == "Son")
        #expect(RelationshipType.daughter.displayName == "Daughter")
        #expect(RelationshipType.parent.displayName == "Parent")
        #expect(RelationshipType.sibling.displayName == "Sibling")
        #expect(RelationshipType.other.displayName == "Other")
    }
    
    @Test func testRelationshipTypeSupportsAnniversary() async throws {
        #expect(RelationshipType.spouse.supportsAnniversary == true)
        #expect(RelationshipType.partner.supportsAnniversary == true)
        #expect(RelationshipType.son.supportsAnniversary == false)
        #expect(RelationshipType.daughter.supportsAnniversary == false)
        #expect(RelationshipType.parent.supportsAnniversary == false)
        #expect(RelationshipType.sibling.supportsAnniversary == false)
        #expect(RelationshipType.other.supportsAnniversary == false)
    }
    
    @Test func testRelationshipTypeCaseIterable() async throws {
        let allCases = RelationshipType.allCases
        #expect(allCases.count == 7)
        #expect(allCases.contains(.spouse))
        #expect(allCases.contains(.partner))
        #expect(allCases.contains(.son))
        #expect(allCases.contains(.daughter))
        #expect(allCases.contains(.parent))
        #expect(allCases.contains(.sibling))
        #expect(allCases.contains(.other))
    }
}