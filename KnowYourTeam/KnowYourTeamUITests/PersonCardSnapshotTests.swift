import XCTest
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class PersonCardSnapshotTests: XCTestCase {
    private func makePerson(first: String, last: String, title: String, imageData: Data? = nil) -> Person {
        Person(
            firstName: first,
            lastName: last,
            currentTitle: title,
            onboardDate: Date(timeIntervalSince1970: 0),
            onboardTitle: title,
            profileImageData: imageData
        )
    }

    func testPersonCardUnselectedSnapshot() {
        let person = makePerson(first: "John", last: "Doe", title: "Software Engineer")
        let card = PersonCard(person: person, isSelected: false, onTap: {})

        let labels = AccessibilityProbe.labels(of: card)
        XCTAssertTrue(labels.contains { $0.contains("John Doe") })
        XCTAssertTrue(labels.contains { $0.contains("Software Engineer") })
        let identifiers = AccessibilityProbe.identifiers(of: card)
        XCTAssertTrue(identifiers.contains("person.card.\(person.id)"))
    }

    func testPersonCardSelectedSnapshot() {
        let person = makePerson(first: "Jane", last: "Smith", title: "Product Manager")
        let card = PersonCard(person: person, isSelected: true, onTap: {})

        let labels = AccessibilityProbe.labels(of: card)
        XCTAssertTrue(labels.contains { $0.contains("Jane Smith") })
        XCTAssertTrue(labels.contains { $0.contains("Product Manager") })
        let identifiers = AccessibilityProbe.identifiers(of: card)
        XCTAssertTrue(identifiers.contains("person.card.\(person.id)"))
    }

    func testPersonCardWithLongNameSnapshot() {
        let person = makePerson(first: "Christopher", last: "Rodriguez", title: "Senior Technical Lead")
        let card = PersonCard(person: person, isSelected: false, onTap: {})

        let labels = AccessibilityProbe.labels(of: card)
        XCTAssertTrue(labels.contains { $0.contains("Christopher Rodriguez") })
        XCTAssertTrue(labels.contains { $0.contains("Senior Technical Lead") })
    }

    func testPersonCardWithProfileImageSnapshot() {
        let imageData = Data([1, 2, 3, 4, 5])
        let person = makePerson(first: "Alex", last: "Johnson", title: "Designer", imageData: imageData)
        let card = PersonCard(person: person, isSelected: false, onTap: {})

        let labels = AccessibilityProbe.labels(of: card)
        XCTAssertTrue(labels.contains { $0.contains("Alex Johnson") })
        XCTAssertTrue(labels.contains { $0.contains("Designer") })
    }

    func testPersonCardAccessibility() {
        let person = makePerson(first: "Maria", last: "Garcia", title: "Data Scientist")
        let card = PersonCard(person: person, isSelected: true, onTap: {})

        let labels = AccessibilityProbe.labels(of: card)
        XCTAssertTrue(labels.contains { $0.contains("Maria Garcia") })
        XCTAssertTrue(labels.contains { $0.contains("Data Scientist") })
        let hints = AccessibilityProbe.hints(of: card)
        XCTAssertTrue(hints.contains("Double tap to view profile details"))
    }

    func testPersonCardButtonStyleSnapshot() {
        let person = makePerson(first: "David", last: "Wilson", title: "DevOps Engineer")
        let card = PersonCard(person: person, isSelected: false, onTap: {})
            .buttonStyle(PersonCardButtonStyle())

        let identifiers = AccessibilityProbe.identifiers(of: card)
        XCTAssertTrue(identifiers.contains("person.card.\(person.id)"))
    }
}
