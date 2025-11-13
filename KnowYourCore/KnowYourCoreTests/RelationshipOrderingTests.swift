import XCTest
@testable import KnowYourCore

final class RelationshipOrderingTests: XCTestCase {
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

    func testSpouseFirstBeforeOtherTypes() {
        let spouse = Relationship(type: .spouse, name: "Alex", anniversary: Date(timeIntervalSince1970: 1000))
        let child = Relationship(type: .son, name: "Bobby")
        let sibling = Relationship(type: .sibling, name: "Carol")
        let person = makePerson([child, sibling, spouse])
        let ordered = person.orderedRelationships
        XCTAssertEqual(ordered.first?.id, spouse.id)
    }

    func testMultipleSpousesEarlierAnniversaryFirst() {
        let early = Relationship(type: .spouse, name: "Early", anniversary: Date(timeIntervalSince1970: 1000))
        let late = Relationship(type: .spouse, name: "Late", anniversary: Date(timeIntervalSince1970: 5000))
        let person = makePerson([late, early])
        let ordered = person.orderedRelationships
        XCTAssertEqual(ordered.map { $0.id }, [early.id, late.id])
    }

    func testSpouseWithAnniversaryPrecedesSpouseWithout() {
        let withAnniversary = Relationship(type: .spouse, name: "With", anniversary: Date(timeIntervalSince1970: 1000))
        let without = Relationship(type: .spouse, name: "Without")
        let person = makePerson([without, withAnniversary])
        let ordered = person.orderedRelationships
        XCTAssertEqual(ordered.map { $0.id }, [withAnniversary.id, without.id])
    }

    func testChildrenOldestBirthdayFirst() {
        let oldest = Relationship(type: .daughter, name: "Oldest", birthday: Date(timeIntervalSince1970: 1000))
        let middle = Relationship(type: .son, name: "Middle", birthday: Date(timeIntervalSince1970: 5000))
        let youngest = Relationship(type: .daughter, name: "Youngest", birthday: Date(timeIntervalSince1970: 9000))
        let person = makePerson([youngest, oldest, middle])
        let ordered = person.orderedRelationships.filter { $0.type == .son || $0.type == .daughter }
        XCTAssertEqual(ordered.map { $0.id }, [oldest.id, middle.id, youngest.id])
    }

    func testChildrenWithBirthdaysComeBeforeChildrenWithout() {
        let withBirthday = Relationship(type: .son, name: "WithBirthday", birthday: Date(timeIntervalSince1970: 1000))
        let noBirthdayA = Relationship(type: .daughter, name: "NoBirthdayA")
        let noBirthdayB = Relationship(type: .son, name: "NoBirthdayB")
        let person = makePerson([noBirthdayA, withBirthday, noBirthdayB])
        let ordered = person.orderedRelationships.filter { $0.type == .son || $0.type == .daughter }
        XCTAssertEqual(ordered.first?.id, withBirthday.id)
        // Remaining without birthdays sorted by name ascending
        XCTAssertEqual(Set(ordered.suffix(2).map { $0.id }), Set([noBirthdayA.id, noBirthdayB.id]))
    }

    func testTypePrioritySequence() {
        // Create one of each (excluding spouse & child already tested)
        let partner = Relationship(type: .partner, name: "Partner")
        let parent = Relationship(type: .parent, name: "Parent")
        let sibling = Relationship(type: .sibling, name: "Sibling")
        let other = Relationship(type: .other, name: "Other")
        // Include a spouse and a child (son) to ensure relative ordering
        let spouse = Relationship(type: .spouse, name: "Spouse")
        let child = Relationship(type: .son, name: "Child")
        let person = makePerson([other, sibling, spouse, child, parent, partner])
        let ordered = person.orderedRelationships
        // Expected order by weight: spouse(0), son/daughter(1), partner(2), parent(3), sibling(4), other(5)
        XCTAssertEqual(ordered.map { $0.type }, [.spouse, .son, .partner, .parent, .sibling, .other])
    }

    func testTieBreakersByDisplayLabelThenName() {
        let relationshipa = Relationship(type: .other, name: "Zed", customLabel: "Alpha")
        let relationshipb = Relationship(type: .other, name: "Alpha", customLabel: "Beta")
        let relationshipc = Relationship(type: .other, name: "Beta", customLabel: "Beta")
        let person = makePerson([relationshipc, relationshipb, relationshipa])
        let ordered = person.orderedRelationships.filter { $0.type == .other }
        // displayLabel ascending: Alpha, Beta, Beta ; within Beta group name ascending Alpha before Beta
        XCTAssertEqual(ordered.map { $0.id }, [relationshipa.id, relationshipb.id, relationshipc.id])
    }
}
