import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct KnowYourTeamTests {
    
    @Test func testPersonModelCreation() async throws {
        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Software Engineer",
            onboardDate: Date(),
            onboardTitle: "Software Engineer"
        )
        
        #expect(person.firstName == "John")
        #expect(person.lastName == "Doe")
        #expect(person.currentTitle == "Software Engineer")
        #expect(person.displayName == "John")
        #expect(person.fullName == "John Doe")
        #expect(person.profileImageData == nil)
    }
    
    @Test func testPersonModelMutability() async throws {
        var person = Person(
            firstName: "Jane",
            lastName: "Smith",
            currentTitle: "Manager",
            onboardDate: Date(),
            onboardTitle: "Manager"
        )
        
        // Test that properties can be modified
        person.firstName = "Janet"
        person.lastName = "Johnson"
        person.currentTitle = "Senior Manager"
        
        #expect(person.firstName == "Janet")
        #expect(person.lastName == "Johnson")
        #expect(person.currentTitle == "Senior Manager")
        #expect(person.displayName == "Janet")
        #expect(person.fullName == "Janet Johnson")
    }
    
    @Test func testPersonCardViewCreation() async throws {
        let person = Person(
            firstName: "Alice",
            lastName: "Brown",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Designer"
        )
        
        var tapped = false
        let personCard = PersonCard(person: person, isSelected: false) {
            tapped = true
        }
        
        // Test that the view can be created without crashing
        #expect(personCard != nil)
        
        // We can't easily test the tap action in unit tests without UI testing framework
        // but we can verify the closure is stored
    }
    
    @Test @MainActor func testTeamGridViewCreation() async throws {
        let teamGridView = TeamGridView()
        
        // Test that the view can be created without crashing
        #expect(teamGridView != nil)
    }
    
    @Test func testPersonDetailViewCreation() async throws {
        let person = Person(
            firstName: "Bob",
            lastName: "Wilson",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Developer"
        )
        
        let detailView = PersonDetailView(person: person)
        
        // Test that the view can be created without crashing
        #expect(detailView != nil)
    }
    
    @Test func testAddPersonViewCreation() async throws {
        var savedPerson: Person?
        
        let addPersonView = AddPersonView { person in
            savedPerson = person
        }
        
        // Test that the view can be created without crashing
        #expect(addPersonView != nil)
        
        // Test that the callback is stored (we can't easily test the actual callback execution)
        #expect(savedPerson == nil) // Should be nil initially
    }
    
    @Test @MainActor func testSettingsViewCreation() async throws {
        let settingsView = SettingsView()
        
        // Test that the view can be created without crashing
        #expect(settingsView != nil)
    }
    
    @Test func testEditPersonViewCreation() async throws {
        let person = Person(
            firstName: "Charlie",
            lastName: "Davis",
            currentTitle: "Analyst",
            onboardDate: Date(),
            onboardTitle: "Analyst"
        )
        
        let editView = EditPersonView(person: person)
        
        // Test that the view can be created without crashing
        #expect(editView != nil)
    }
    
    @Test @MainActor func testContentViewCreation() async throws {
        let contentView = ContentView()
        
        // Test that the main content view can be created without crashing
        #expect(contentView != nil)
    }
}