import Foundation
@testable import KnowYourCore
import Testing

struct RelationshipTests {
    @Test func relationshipInitialization() {
        let relationship = Relationship(
            type: .spouse,
            name: "Jane Doe"
        )

        #expect(relationship.type == .spouse)
        #expect(relationship.name == "Jane Doe")
        #expect(relationship.birthday == nil)
        #expect(relationship.anniversary == nil)
    }

    @Test func relationshipWithBirthday() {
        let birthday = Date()
        let relationship = Relationship(
            type: .son,
            name: "Tommy Doe",
            birthday: birthday
        )

        #expect(relationship.birthday == birthday)
        #expect(relationship.anniversary == nil)
    }

    @Test func relationshipWithAnniversary() {
        let anniversary = Date()
        let relationship = Relationship(
            type: .spouse,
            name: "Sarah Smith",
            anniversary: anniversary
        )

        #expect(relationship.anniversary == anniversary)
        #expect(relationship.birthday == nil)
    }

    @Test func relationshipAge() throws {
        let calendar = Calendar.current
        let birthday = try #require(calendar.date(byAdding: .year, value: -25, to: Date()))

        let relationship = Relationship(
            type: .sibling,
            name: "Alex Doe",
            birthday: birthday
        )

        #expect(relationship.age == 25)
    }

    @Test func relationshipYearsTogether() throws {
        let calendar = Calendar.current
        let anniversary = try #require(calendar.date(byAdding: .year, value: -10, to: Date()))

        let relationship = Relationship(
            type: .spouse,
            name: "Partner Name",
            anniversary: anniversary
        )

        #expect(relationship.yearsTogether == 10)
    }

    @Test func relationshipDescription() {
        let relationship = Relationship(
            type: .daughter,
            name: "Emma"
        )

        #expect(relationship.description.contains("Daughter Emma"))
    }

    @Test func relationshipDescriptionWithAge() throws {
        let calendar = Calendar.current
        let birthday = try #require(calendar.date(byAdding: .year, value: -8, to: Date()))

        let relationship = Relationship(
            type: .son,
            name: "Tommy",
            birthday: birthday
        )

        let description = relationship.description
        #expect(description.contains("Son Tommy"))
        #expect(description.contains("(age 8)"))
    }

    @Test func relationshipDescriptionWithYearsTogether() throws {
        let calendar = Calendar.current
        let anniversary = try #require(calendar.date(byAdding: .year, value: -5, to: Date()))

        let relationship = Relationship(
            type: .spouse,
            name: "Partner",
            anniversary: anniversary
        )

        let description = relationship.description
        #expect(description.contains("Spouse Partner"))
        #expect(description.contains("5 years together"))
    }

    @Test func relationshipDisplayLabelHandlesCustomAndEmptyLabel() {
        let withCustom = Relationship(type: .other, name: "Sam", customLabel: "Mentor")
        #expect(withCustom.displayLabel == "Mentor")

        let withEmptyCustom = Relationship(type: .other, name: "Sam", customLabel: "")
        #expect(withEmptyCustom.displayLabel == "Other")

        let withNilCustom = Relationship(type: .partner, name: "Alex", customLabel: nil)
        #expect(withNilCustom.displayLabel == "Partner")
    }

    @Test func relationshipCodableRoundTrip() throws {
        let id = UUID()
        let birthday = Date(timeIntervalSince1970: 946_684_800)
        let anniversary = Date(timeIntervalSince1970: 1_577_836_800)
        let original = Relationship(
            id: id,
            type: .spouse,
            name: "Jordan Lee",
            customLabel: "Best Partner",
            birthday: birthday,
            anniversary: anniversary
        )

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Relationship.self, from: data)

        #expect(decoded.id == id)
        #expect(decoded.type == .spouse)
        #expect(decoded.name == "Jordan Lee")
        #expect(decoded.customLabel == "Best Partner")
        #expect(decoded.birthday == birthday)
        #expect(decoded.anniversary == anniversary)
        #expect(decoded.person == nil)
    }

    @Test func relationshipDecodingMinimalJSON() throws {
        let id = UUID()
        let json = Data("""
        {
            "id": "\(id.uuidString)",
            "type": "Son",
            "name": "Morgan"
        }
        """.utf8)

        let decoded = try JSONDecoder().decode(Relationship.self, from: json)
        #expect(decoded.id == id)
        #expect(decoded.type == .son)
        #expect(decoded.name == "Morgan")
        #expect(decoded.customLabel == nil)
        #expect(decoded.birthday == nil)
        #expect(decoded.anniversary == nil)
    }

    @Test func relationshipDecodingInvalidTypeThrows() {
        let json = Data("""
        {
            "id": "\(UUID().uuidString)",
            "type": "Coworker",
            "name": "Taylor"
        }
        """.utf8)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(Relationship.self, from: json)
        }
    }

    @Test func relationshipHashableConformance() {
        let sharedId = UUID()
        let first = Relationship(id: sharedId, type: .sibling, name: "Robin")
        let second = Relationship(id: UUID(), type: .parent, name: "Pat")
        var set = Set<Relationship>()
        set.insert(first)
        set.insert(second)
        set.insert(first)
        #expect(set.count == 2)
        #expect(set.contains(first))
        #expect(set.contains(second))
    }
}

struct RelationshipTypeTests {
    @Test func relationshipTypeDisplayNames() {
        #expect(RelationshipType.spouse.displayName == "Spouse")
        #expect(RelationshipType.partner.displayName == "Partner")
        #expect(RelationshipType.son.displayName == "Son")
        #expect(RelationshipType.daughter.displayName == "Daughter")
        #expect(RelationshipType.parent.displayName == "Parent")
        #expect(RelationshipType.sibling.displayName == "Sibling")
        #expect(RelationshipType.other.displayName == "Other")
    }

    @Test func relationshipTypeSupportsAnniversary() {
        #expect(RelationshipType.spouse.supportsAnniversary == true)
        #expect(RelationshipType.partner.supportsAnniversary == true)
        #expect(RelationshipType.son.supportsAnniversary == false)
        #expect(RelationshipType.daughter.supportsAnniversary == false)
        #expect(RelationshipType.parent.supportsAnniversary == false)
        #expect(RelationshipType.sibling.supportsAnniversary == false)
        #expect(RelationshipType.other.supportsAnniversary == false)
    }

    @Test func relationshipTypeCaseIterable() {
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
