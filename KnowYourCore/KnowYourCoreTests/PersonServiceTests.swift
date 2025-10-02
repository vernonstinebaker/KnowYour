import Testing
import Foundation
import SwiftData
@testable import KnowYourCore

@MainActor
struct PersonServiceTests {
    
    @Test func testPersonServiceInitialization() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        
        #expect(personService.people.isEmpty)
        #expect(personService.isLoading == false)
        #expect(personService.error == nil)
    }
    
    @Test func testSaveAndRetrievePerson() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        
        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )
        
        try await personService.savePerson(person)
        let retrievedPeople = try await personService.getAllPeople()
        
        #expect(retrievedPeople.count == 1)
        #expect(retrievedPeople.first?.firstName == "John")
        #expect(retrievedPeople.first?.lastName == "Doe")
        #expect(retrievedPeople.first?.currentTitle == "Engineer")
    }
    
    @Test func testGetPersonById() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        
        let person = Person(
            firstName: "Jane",
            lastName: "Smith",
            currentTitle: "Manager",
            onboardDate: Date(),
            onboardTitle: "Associate"
        )
        
        try await personService.savePerson(person)
        let retrievedPerson = try await personService.getPerson(withId: person.id)
        
        #expect(retrievedPerson != nil)
        #expect(retrievedPerson?.id == person.id)
        #expect(retrievedPerson?.firstName == "Jane")
        #expect(retrievedPerson?.lastName == "Smith")
    }
    
    @Test func testGetNonExistentPerson() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        
        let nonExistentId = UUID()
        let retrievedPerson = try await personService.getPerson(withId: nonExistentId)
        
        #expect(retrievedPerson == nil)
    }
    
    @Test func testDeletePerson() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        
        let person = Person(
            firstName: "Bob",
            lastName: "Johnson",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Junior Developer"
        )
        
        try await personService.savePerson(person)
        var allPeople = try await personService.getAllPeople()
        #expect(allPeople.count == 1)
        
        try await personService.deletePerson(withId: person.id)
        allPeople = try await personService.getAllPeople()
        #expect(allPeople.isEmpty)
    }
    
    @Test func testSearchPeople() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        
        let person1 = Person(
            firstName: "Alice",
            lastName: "Johnson",
            currentTitle: "Software Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )
        
        let person2 = Person(
            firstName: "Bob",
            lastName: "Smith",
            currentTitle: "Product Manager",
            onboardDate: Date(),
            onboardTitle: "Associate PM"
        )
        
        let person3 = Person(
            firstName: "Charlie",
            lastName: "Johnson",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Junior Designer"
        )
        
        try await personService.savePerson(person1)
        try await personService.savePerson(person2)
        try await personService.savePerson(person3)
        
        // Search by first name
        let aliceResults = try await personService.searchPeople(query: "Alice")
        #expect(aliceResults.count == 1)
        #expect(aliceResults.first?.firstName == "Alice")
        
        // Search by last name
        let johnsonResults = try await personService.searchPeople(query: "Johnson")
        #expect(johnsonResults.count == 2)
        #expect(johnsonResults.contains { $0.firstName == "Alice" })
        #expect(johnsonResults.contains { $0.firstName == "Charlie" })
        
        // Search by title
        let engineerResults = try await personService.searchPeople(query: "Engineer")
        #expect(engineerResults.count == 1)
        #expect(engineerResults.first?.firstName == "Alice")
        
        // Search with no results
        let noResults = try await personService.searchPeople(query: "NonExistent")
        #expect(noResults.isEmpty)
    }
    
    @Test func testUpdatePerson() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        
        var person = Person(
            firstName: "David",
            lastName: "Wilson",
            currentTitle: "Junior Developer",
            onboardDate: Date(),
            onboardTitle: "Junior Developer"
        )
        
        try await personService.savePerson(person)
        
        // Update the person
        person.currentTitle = "Senior Developer"
        person.updateLastModified()
        
        try await personService.savePerson(person)
        
        let retrievedPerson = try await personService.getPerson(withId: person.id)
        #expect(retrievedPerson?.currentTitle == "Senior Developer")
    }
    
    @Test func testMultiplePeople() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        
        let people = [
            Person(firstName: "Person1", lastName: "Last1", currentTitle: "Title1", onboardDate: Date(), onboardTitle: "Initial1"),
            Person(firstName: "Person2", lastName: "Last2", currentTitle: "Title2", onboardDate: Date(), onboardTitle: "Initial2"),
            Person(firstName: "Person3", lastName: "Last3", currentTitle: "Title3", onboardDate: Date(), onboardTitle: "Initial3")
        ]
        
        for person in people {
            try await personService.savePerson(person)
        }
        let allPeople = try await personService.getAllPeople()
        #expect(allPeople.count == 3)
        let firstNames = allPeople.map { $0.firstName }.sorted()
        #expect(firstNames == ["Person1", "Person2", "Person3"])
    }
    
    @Test func testAddPersonValidationFailure() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)

        // Empty first name
        await #expect(throws: PersonServiceError.invalidData) {
            _ = try await personService.addPerson(firstName: "   ", lastName: "Doe", title: "Engineer", onboardDate: Date())
        }
    }
    
    @Test func testAddPersonValidationEmptyLastName() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        await #expect(throws: PersonServiceError.invalidData) {
            _ = try await personService.addPerson(firstName: "Jane", lastName: "   ", title: "Engineer", onboardDate: Date())
        }
    }
    
    @Test func testAddPersonValidationEmptyTitle() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        await #expect(throws: PersonServiceError.invalidData) {
            _ = try await personService.addPerson(firstName: "Jane", lastName: "Doe", title: "  \n  ", onboardDate: Date())
        }
    }
    
    @Test func testAddPersonTrimming() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        let person = try await personService.addPerson(firstName: "  Alice  ", lastName: "  Smith\t", title: "  Designer  ", onboardDate: Date())
        #expect(person.firstName == "Alice")
        #expect(person.lastName == "Smith")
        #expect(person.currentTitle == "Designer")
    }
    
    @Test func testAddPersonOrderingAfterAddition() async throws {
        let container = try ModelContainer(for: Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        _ = try await personService.addPerson(firstName: "Charlie", lastName: "Zeta", title: "Engineer", onboardDate: Date())
        _ = try await personService.addPerson(firstName: "Alice", lastName: "Alpha", title: "Engineer", onboardDate: Date())
        _ = try await personService.addPerson(firstName: "Bob", lastName: "Beta", title: "Engineer", onboardDate: Date())
        let people = personService.people.map { $0.displayName }
        #expect(people == ["Alice", "Bob", "Charlie"], "People should be sorted by displayName after each add")
    }
    
    // End of extended validation & ordering tests
}
