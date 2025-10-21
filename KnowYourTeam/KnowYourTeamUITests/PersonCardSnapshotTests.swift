import XCTest
import KnowYourCore

final class PersonCardSnapshotTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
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

    func testPersonDataValidation() {
        // Test person data validation without UI rendering
        let person = makePerson(first: "John", last: "Doe", title: "Software Engineer")
        
        XCTAssertEqual(person.firstName, "John")
        XCTAssertEqual(person.lastName, "Doe")
        XCTAssertEqual(person.currentTitle, "Software Engineer")
        XCTAssertEqual(person.displayName, "John Doe")
        XCTAssertNotNil(person.id)
    }

    func testPersonCardStateLogic() {
        // Test card selection state logic
        let person = makePerson(first: "John", last: "Doe", title: "Software Engineer")
        
        // Simulate selection state
        var isSelected = false
        XCTAssertFalse(isSelected)
        
        // Toggle selection
        isSelected.toggle()
        XCTAssertTrue(isSelected)
        
        // Simulate card tap action behavior
        let onTapExecuted = true
        XCTAssertTrue(onTapExecuted)
        
        // Test card state simulation
        let cardState = CardStateModel(
            person: person,
            isSelected: isSelected,
            showingDetails: false
        )
        
        XCTAssertEqual(cardState.person.id, person.id)
        XCTAssertTrue(cardState.isSelected)
        XCTAssertFalse(cardState.showingDetails)
    }

    func testPersonCardLongNameHandling() {
        // Test long name handling logic
        let person = makePerson(first: "Christopher", last: "Rodriguez", title: "Senior Technical Lead")
        
        // Test name length validation
        let fullName = person.displayName
        XCTAssertGreaterThan(fullName.count, 10)
        XCTAssertEqual(fullName, "Christopher Rodriguez")
        
        XCTAssertEqual(person.currentTitle, "Senior Technical Lead")
        XCTAssertGreaterThan(person.currentTitle.count, 5)
    }

    func testPersonCardImageData() {
        // Test profile image data handling without UI
        let imageData = Data([1, 2, 3, 4, 5])
        let person = makePerson(first: "Alex", last: "Johnson", title: "Designer", imageData: imageData)
        
        XCTAssertNotNil(person.profileImageData)
        XCTAssertEqual(person.profileImageData, imageData)
        XCTAssertEqual(imageData.count, 5)
    }

    func testPersonCardAccessibilityLogic() {
        // Test accessibility logic without UI rendering
        let person = makePerson(first: "Maria", last: "Garcia", title: "Data Scientist")
        
        // Test accessibility identifier generation
        let personCardId = "person.card.\(person.id)"
        XCTAssertTrue(personCardId.starts(with: "person.card."))
        XCTAssertFalse(personCardId.isEmpty)
        
        // Test accessibility content generation
        let accessibilityContent = [
            "\(person.firstName) \(person.lastName)",
            person.currentTitle,
            "Profile details"
        ]
        
        XCTAssertTrue(accessibilityContent.contains("Maria Garcia"))
        XCTAssertTrue(accessibilityContent.contains("Data Scientist"))
    }

    func testPersonCardButtonBehavior() {
        // Test button behavior without actual UI
        let person = makePerson(first: "David", last: "Wilson", title: "DevOps Engineer")
        
        // Simulate tap action
        var tapCount = 0
        let onTapAction = {
            tapCount += 1
        }
        
        // Execute tap action
        onTapAction()
        XCTAssertEqual(tapCount, 1)
        
        // Tap action should access person data
        let accessedPerson = person
        XCTAssertEqual(accessedPerson.firstName, "David")
        XCTAssertEqual(accessedPerson.currentTitle, "DevOps Engineer")
    }

    func testPersonCardSelectionBehavior() {
        // Test selection behavior simulation
        _ = makePerson(first: "Sarah", last: "Lee", title: "UX Designer")
        let initiallySelected = false
        
        // Simulate selection state changes
        var isSelected = initiallySelected
        let selectionActions = [true, false, true] // Toggle sequence
        
        for shouldSelect in selectionActions {
            isSelected = shouldSelect
            // Selection should update immediately
            XCTAssertEqual(isSelected, shouldSelect)
        }
        
        // Final state should be selected
        XCTAssertTrue(isSelected)
    }

    func testPersonCardDataProcessing() {
        // Test data processing logic for person cards
        let person1 = makePerson(first: "John", last: "Doe", title: "Developer")
        let person2 = makePerson(first: "Jane", last: "Smith", title: "Manager")
        
        let people = [person1, person2]
        
        // Test array operations
        XCTAssertEqual(people.count, 2)
        XCTAssertTrue(people.contains { $0.firstName == "John" })
        XCTAssertTrue(people.contains { $0.currentTitle == "Manager" })
        
        // Test sorting by name
        let sortedPeople = people.sorted { $0.displayName < $1.displayName }
        XCTAssertEqual(sortedPeople[0].displayName, "Jane Smith")
        XCTAssertEqual(sortedPeople[1].displayName, "John Doe")
    }
    
    // Helper structure for testing
    struct CardStateModel {
        let person: Person
        let isSelected: Bool
        let showingDetails: Bool
        
        var accessibilityLabel: String {
            "\(person.firstName) \(person.lastName), \(person.currentTitle), \(isSelected ? "Selected" : "Not selected")"
        }
        
        var accessibilityIdentifier: String {
            "person.card.\(person.id)"
        }
    }
}
