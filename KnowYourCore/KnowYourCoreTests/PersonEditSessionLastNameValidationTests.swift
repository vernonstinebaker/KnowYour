import Foundation
@testable import KnowYourCore
import Testing

struct PersonEditSessionLastNameValidationTests {
    @Test @MainActor func saveBlockedOnlyWhenLastNameEmpty() {
        let original = Person(
            firstName: "First",
            lastName: "Original",
            currentTitle: "Title",
            onboardDate: Date(),
            onboardTitle: "Title"
        )
        var session = PersonEditSession(person: original)
        // Clear last name -> validation error expected
        session.lastName = "   "
        #expect(session.validate().contains(.emptyLastName))
        // Other fields may be empty without error
        session.firstName = ""
        session.currentTitle = ""
        // Ensure only emptyLastName remains
        let issues = session.validate()
        #expect(issues.count == 1)
        #expect(issues.first == .emptyLastName)
        // Provide last name again -> no issues
        session.lastName = "Updated"
        #expect(session.validate().isEmpty)
    }
}
