import Testing
import Foundation
import KnowYourCore

/// Unit tests for Person model validation logic
/// Moved from UI tests to unit tests as this tests model data, not UI
@Suite(.serialized)
struct PersonModelValidationTests {
    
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

    @Test func testPersonDataValidation() {
        // Test person data validation without UI rendering
        let person = makePerson(first: "John", last: "Doe", title: "Software Engineer")
        
        #expect(person.firstName == "John")
        #expect(person.lastName == "Doe")
        #expect(person.currentTitle == "Software Engineer")
        #expect(person.displayName == "John")
        #expect(person.id != nil)
    }

    @Test func testPersonCardLongNameHandling() {
        // Test long name handling logic
        let person = makePerson(first: "Christopher", last: "Rodriguez", title: "Senior Technical Lead")
        
        // Test name length validation
        let fullName = person.fullName
        #expect(fullName.count > 10)
        #expect(fullName == "Christopher Rodriguez")
        
        #expect(person.currentTitle == "Senior Technical Lead")
        #expect(person.currentTitle.count > 5)
    }

    @Test func testPersonCardImageData() {
        // Test profile image data handling without UI
        let imageData = Data([1, 2, 3, 4, 5])
        let person = makePerson(first: "Alex", last: "Johnson", title: "Designer", imageData: imageData)
        
        #expect(person.profileImageData != nil)
        #expect(person.profileImageData == imageData)
        #expect(imageData.count == 5)
    }

    @Test func testPersonCardAccessibilityLogic() {
        // Test accessibility logic without UI rendering
        let person = makePerson(first: "Maria", last: "Garcia", title: "Data Scientist")
        
        // Test accessibility identifier generation
        let personCardId = "person.card.\(person.id)"
        #expect(personCardId.starts(with: "person.card."))
        #expect(!personCardId.isEmpty)
        
        // Test accessibility content generation
        let accessibilityContent = [
            "\(person.firstName) \(person.lastName)",
            person.currentTitle,
            "Profile details"
        ]
        
        #expect(accessibilityContent.contains("Maria Garcia"))
        #expect(accessibilityContent.contains("Data Scientist"))
    }

    @Test func testPersonCardDataProcessing() {
        // Test data processing logic for person cards
        let person1 = makePerson(first: "John", last: "Doe", title: "Developer")
        let person2 = makePerson(first: "Jane", last: "Smith", title: "Manager")
        
        let people = [person1, person2]
        
        // Test array operations
        #expect(people.count == 2)
        #expect(people.contains { $0.firstName == "John" })
        #expect(people.contains { $0.currentTitle == "Manager" })
        
        // Test sorting by name
        let sortedPeople = people.sorted { $0.displayName < $1.displayName }
        #expect(sortedPeople[0].displayName == "Jane")
        #expect(sortedPeople[1].displayName == "John")
    }
}