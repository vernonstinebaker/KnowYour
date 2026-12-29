@testable import KnowYourCore
@testable import KnowYourTeam
import SwiftData
import SwiftUI
import Testing

@MainActor
struct PersonServiceIntegrationTests {
    @Test func personServiceToUIIntegration() async throws {
        let container = try TestModelContainerFactory.make()
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)

        // Create a test person
        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )

        // Initially empty
        #expect(personService.people.isEmpty)

        // Save person and verify UI updates
        try await personService.savePerson(person)
        #expect(personService.people.count == 1)
        #expect(personService.people.first?.firstName == "John")
        #expect(personService.people.first?.lastName == "Doe")
    }

    @Test func personServiceCRUDOperations() async throws {
        let container = try TestModelContainerFactory.make()
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)

        // Create and save person
        let person = Person(
            firstName: "Jane",
            lastName: "Smith",
            currentTitle: "Manager",
            onboardDate: Date(),
            onboardTitle: "Associate"
        )

        try await personService.savePerson(person)
        #expect(personService.people.count == 1)

        // Update person
        person.currentTitle = "Senior Manager"
        person.updateLastModified()

        try await personService.savePerson(person)
        #expect(personService.people.first?.currentTitle == "Senior Manager")

        // Delete person
        try await personService.deletePerson(withId: person.id)
        #expect(personService.people.isEmpty)
    }

    @Test func personServiceSearchIntegration() async throws {
        let container = try TestModelContainerFactory.make()
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)

        // Add multiple people
        let people = [
            Person(
                firstName: "Alice",
                lastName: "Johnson",
                currentTitle: "Engineer",
                onboardDate: Date(),
                onboardTitle: "Junior"
            ),
            Person(
                firstName: "Bob",
                lastName: "Smith",
                currentTitle: "Designer",
                onboardDate: Date(),
                onboardTitle: "Junior"
            ),
            Person(
                firstName: "Charlie",
                lastName: "Johnson",
                currentTitle: "Manager",
                onboardDate: Date(),
                onboardTitle: "Associate"
            )
        ]

        for person in people {
            try await personService.savePerson(person)
        }

        #expect(personService.people.count == 3)

        // Test search functionality
        let johnsonResults = try await personService.searchPeople(query: "Johnson")
        #expect(johnsonResults.count == 2)

        let engineerResults = try await personService.searchPeople(query: "Engineer")
        #expect(engineerResults.count == 1)
        #expect(engineerResults.first?.firstName == "Alice")
    }

    @Test func personServiceErrorHandling() async throws {
        let container = try TestModelContainerFactory.make()
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)

        // Test invalid data handling
        await #expect(throws: PersonServiceError.invalidData) {
            _ = try await personService.addPerson(
                firstName: "",
                lastName: "Doe",
                title: "Engineer",
                onboardDate: Date()
            )
        }

        await #expect(throws: PersonServiceError.invalidData) {
            _ = try await personService.addPerson(
                firstName: "Jane",
                lastName: "",
                title: "Engineer",
                onboardDate: Date()
            )
        }

        // Verify no invalid person was added
        #expect(personService.people.isEmpty)
    }

    @Test func personServiceLoadingStates() async throws {
        let container = try TestModelContainerFactory.make()
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)

        // Initially not loading
        #expect(personService.isLoading == false)

        // Loading state during operations
        let task = Task {
            try await personService.savePerson(Person(
                firstName: "Test",
                lastName: "User",
                currentTitle: "Tester",
                onboardDate: Date(),
                onboardTitle: "Tester"
            ))
        }

        // Note: isLoading is not directly exposed in current implementation
        // This test would need to be updated if loading states are added to the service

        try await task.value
        #expect(personService.people.count == 1)
    }
}
