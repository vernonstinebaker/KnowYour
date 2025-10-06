import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct PersonCardSnapshotTests {
    // Minimal helper to construct Person without external PersonFactory
    @MainActor private func makePerson(first: String, last: String, title: String, imageData: Data? = nil) -> Person {
        Person(
            firstName: first,
            lastName: last,
            currentTitle: title,
            onboardDate: Date(timeIntervalSince1970: 0),
            onboardTitle: title,
            profileImageData: imageData
        )
    }
    @Test @MainActor
    func testPersonCardUnselectedSnapshot() async throws {
        let person = makePerson(first: "John", last: "Doe", title: "Software Engineer")

        let card = PersonCard(person: person, isSelected: false, onTap: {})

        let hash = SnapshotHelper.hash(card)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(card)
        #expect(text.contains("John Doe"))
        #expect(text.contains("Software Engineer"))
        #expect(text.contains("person.card.\(person.id)"))
    }

    @Test @MainActor
    func testPersonCardSelectedSnapshot() async throws {
        let person = makePerson(first: "Jane", last: "Smith", title: "Product Manager")

        let card = PersonCard(person: person, isSelected: true, onTap: {})

        let hash = SnapshotHelper.hash(card)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(card)
        #expect(text.contains("Jane Smith"))
        #expect(text.contains("Product Manager"))
        #expect(text.contains("person.card.\(person.id)"))
    }

    @Test @MainActor
    func testPersonCardWithLongNameSnapshot() async throws {
        let person = makePerson(first: "Christopher", last: "Rodriguez", title: "Senior Technical Lead")

        let card = PersonCard(person: person, isSelected: false, onTap: {})

        let hash = SnapshotHelper.hash(card)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(card)
        #expect(text.contains("Christopher Rodriguez"))
        #expect(text.contains("Senior Technical Lead"))
    }

    @Test @MainActor
    func testPersonCardWithProfileImageSnapshot() async throws {
        let imageData = Data([1, 2, 3, 4, 5]) // Mock image data
        let person = makePerson(first: "Alex", last: "Johnson", title: "Designer", imageData: imageData)

        let card = PersonCard(person: person, isSelected: false, onTap: {})

        let hash = SnapshotHelper.hash(card)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(card)
        #expect(text.contains("Alex Johnson"))
        #expect(text.contains("Designer"))
    }

    @Test @MainActor
    func testPersonCardAccessibility() async throws {
        let person = makePerson(first: "Maria", last: "Garcia", title: "Data Scientist")

        let card = PersonCard(person: person, isSelected: true, onTap: {})

        let text = SnapshotHelper.snapshot(card)
        #expect(text.contains("Maria Garcia"))
        #expect(text.contains("Data Scientist"))
        #expect(text.contains("Double tap to view profile details"))
    }

    @Test @MainActor
    func testPersonCardButtonStyleSnapshot() async throws {
        let person = makePerson(first: "David", last: "Wilson", title: "DevOps Engineer")

        let card = PersonCard(person: person, isSelected: false, onTap: {})
            .buttonStyle(PersonCardButtonStyle())

        let hash = SnapshotHelper.hash(card)
        #expect(!hash.isEmpty)
    }
}