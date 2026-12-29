import Foundation
@testable import KnowYourCore
import Testing

struct RelationshipOrderingTests {
    private func makePerson(_ relationships: [Relationship]) -> Person {
        Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Engineer",
            onboardDate: Date(timeIntervalSince1970: 0),
            onboardTitle: "Engineer",
            relationships: relationships
        )
    }

    @Test func spouseFirstBeforeOtherTypes() {
        let spouse = Relationship(type: .spouse, name: "Alex", anniversary: Date(timeIntervalSince1970: 1000))
        let child = Relationship(type: .son, name: "Bobby")
        let sibling = Relationship(type: .sibling, name: "Carol")
        let person = makePerson([child, sibling, spouse])
        let ordered = person.orderedRelationships
        #expect(ordered.first?.id == spouse.id)
    }

    @Test func multipleSpousesEarlierAnniversaryFirst() {
        let early = Relationship(type: .spouse, name: "Early", anniversary: Date(timeIntervalSince1970: 1000))
        let late = Relationship(type: .spouse, name: "Late", anniversary: Date(timeIntervalSince1970: 5000))
        let person = makePerson([late, early])
        let ordered = person.orderedRelationships
        #expect(ordered.map(\.id) == [early.id, late.id])
    }

    @Test func spouseWithAnniversaryPrecedesSpouseWithout() {
        let withAnniversary = Relationship(type: .spouse, name: "With", anniversary: Date(timeIntervalSince1970: 1000))
        let without = Relationship(type: .spouse, name: "Without")
        let person = makePerson([without, withAnniversary])
        let ordered = person.orderedRelationships
        #expect(ordered.map(\.id) == [withAnniversary.id, without.id])
    }

    @Test func childrenOldestBirthdayFirst() {
        let oldest = Relationship(type: .daughter, name: "Oldest", birthday: Date(timeIntervalSince1970: 1000))
        let middle = Relationship(type: .son, name: "Middle", birthday: Date(timeIntervalSince1970: 5000))
        let youngest = Relationship(type: .daughter, name: "Youngest", birthday: Date(timeIntervalSince1970: 9000))
        let person = makePerson([youngest, oldest, middle])
        let ordered = person.orderedRelationships.filter { $0.type == .son || $0.type == .daughter }
        #expect(ordered.map(\.id) == [oldest.id, middle.id, youngest.id])
    }

    @Test func childrenWithBirthdaysComeBeforeChildrenWithout() {
        let withBirthday = Relationship(type: .son, name: "WithBirthday", birthday: Date(timeIntervalSince1970: 1000))
        let noBirthdayA = Relationship(type: .daughter, name: "NoBirthdayA")
        let noBirthdayB = Relationship(type: .son, name: "NoBirthdayB")
        let person = makePerson([noBirthdayA, withBirthday, noBirthdayB])
        let ordered = person.orderedRelationships.filter { $0.type == .son || $0.type == .daughter }
        #expect(ordered.first?.id == withBirthday.id)
        #expect(Set(ordered.suffix(2).map(\.id)) == Set([noBirthdayA.id, noBirthdayB.id]))
    }

    @Test func typePrioritySequence() {
        let partner = Relationship(type: .partner, name: "Partner")
        let parent = Relationship(type: .parent, name: "Parent")
        let sibling = Relationship(type: .sibling, name: "Sibling")
        let other = Relationship(type: .other, name: "Other")
        let spouse = Relationship(type: .spouse, name: "Spouse")
        let child = Relationship(type: .son, name: "Child")
        let person = makePerson([other, sibling, spouse, child, parent, partner])
        let ordered = person.orderedRelationships
        #expect(ordered.map(\.type) == [.spouse, .son, .partner, .parent, .sibling, .other])
    }

    @Test func tieBreakersByDisplayLabelThenName() {
        let relationshipA = Relationship(type: .other, name: "Zed", customLabel: "Alpha")
        let relationshipB = Relationship(type: .other, name: "Alpha", customLabel: "Beta")
        let relationshipC = Relationship(type: .other, name: "Beta", customLabel: "Beta")
        let person = makePerson([relationshipC, relationshipB, relationshipA])
        let ordered = person.orderedRelationships.filter { $0.type == .other }
        #expect(ordered.map(\.id) == [relationshipA.id, relationshipB.id, relationshipC.id])
    }
}
