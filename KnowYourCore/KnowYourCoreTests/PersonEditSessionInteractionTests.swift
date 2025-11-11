import Testing
import Foundation
@testable import KnowYourCore

struct PersonEditSessionInteractionTests {
    @Test @MainActor func testValidationBlocksSaveWhenLastNameEmpty() async throws {
        let original = Person(
            firstName: "Jane",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        var session = await PersonEditSession(person: original)
        
        // Clear last name
        session.lastName = ""
        let issues = await session.validate()
        #expect(issues.contains(.emptyLastName))
        #expect(!issues.isEmpty)
        
        // Whitespace-only also fails
        session.lastName = "   "
        #expect(!session.validate().isEmpty)
    }
    
    @Test @MainActor func testDirtyDetectionWithNoChanges() async throws {
        let original = Person(
            firstName: "Jane",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        let session = await PersonEditSession(person: original)
        
        // No changes -> not dirty
        #expect(!session.isDirty(comparedTo: original))
    }
    
    @Test @MainActor func testDirtyDetectionWithChanges() async throws {
        let original = Person(
            firstName: "Jane",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        var session = await PersonEditSession(person: original)
        
        // Change first name
        session.firstName = "Janet"
        #expect(session.isDirty(comparedTo: original))
    }
    
    @Test @MainActor func testTrimmingWhitespace() async throws {
        let original = Person(
            firstName: "Jane",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        var session = await PersonEditSession(person: original)
        
        // Add whitespace
        session.firstName = "  Jane  "
        session.lastName = "  Doe  "
        
        let trimmed = await session.trimmed()
        #expect(trimmed.firstName == "Jane")
        #expect(trimmed.lastName == "Doe")
    }
    
    @Test @MainActor func testValidationPassesWithValidData() async throws {
        let original = Person(
            firstName: "Jane",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        var session = await PersonEditSession(person: original)
        
        // Modify fields with valid data
        session.firstName = "Janet"
        session.currentTitle = "Senior Engineer"
        
        #expect(session.validate().isEmpty)
    }
}
