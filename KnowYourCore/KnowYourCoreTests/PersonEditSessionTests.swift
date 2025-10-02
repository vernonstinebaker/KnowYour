import Testing
@testable import KnowYourCore
import Foundation

@MainActor struct PersonEditSessionTests {
    @Test func testInitializationCopiesPerson() async throws {
        let person = Person(firstName: "Jane", lastName: "Doe", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
        let session = PersonEditSession(person: person)
        #expect(session.firstName == person.firstName)
        #expect(session.lastName == person.lastName)
        #expect(session.currentTitle == person.currentTitle)
        #expect(session.onboardTitle == person.onboardTitle)
    }

    @Test func testValidationEmptyFields() async throws {
        var person = Person(firstName: "A", lastName: "B", currentTitle: "C", onboardDate: Date(), onboardTitle: "C")
        var session = PersonEditSession(person: person)
        session.firstName = "  \n "
        session.lastName = "\t"
        session.currentTitle = ""
        let issues = session.validate()
        #expect(issues.contains(.emptyFirstName))
        #expect(issues.contains(.emptyLastName))
        #expect(issues.contains(.emptyCurrentTitle))
    }

    @Test func testDirtyDetection() async throws {
        let person = Person(firstName: "Jane", lastName: "Doe", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
        var session = PersonEditSession(person: person)
        #expect(session.isDirty(comparedTo: person) == false)
        session.firstName = "Janet"
        #expect(session.isDirty(comparedTo: person) == true)
    }

    @Test func testServiceAppliesSessionAndTitleHistory() async throws {
        let persistence = InMemoryPersistenceService()
        let service = PersonService(persistenceService: persistence)
        let person = Person(firstName: "Chris", lastName: "Lee", currentTitle: "Developer", onboardDate: Date(), onboardTitle: "Developer")
        try await service.savePerson(person)
        var session = PersonEditSession(person: person)
        session.currentTitle = "Senior Developer"
        session.firstName = "Christopher"
        try await service.updatePerson(from: session)
        let updated = try await service.getPerson(withId: person.id)!
        #expect(updated.firstName == "Christopher")
        #expect(updated.currentTitle == "Senior Developer")
        #expect(updated.titleHistory.count == 1)
        #expect(updated.titleHistory.first?.title == "Developer")
    }
}
