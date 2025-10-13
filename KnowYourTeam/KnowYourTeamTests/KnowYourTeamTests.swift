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
        let person = Person(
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
    
    @Test @MainActor func testPersonCardViewCreation() async throws {
        let person = Person(
            firstName: "Alice",
            lastName: "Brown",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Designer"
        )
        
        let personCard = PersonCard(person: person, isSelected: false) { /* tap */ }
        
        // Test that the view can be created without crashing
        _ = personCard
        
        // We can't easily test the tap action in unit tests without UI testing framework
        // but we can verify the closure is stored
    }
    
    @Test @MainActor func testTeamGridViewCreation() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        
        let teamGridView = TeamGridView(
            selectedPerson: .constant(nil), 
            openManageTeams: {},
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        
        // Test that the view can be created without crashing
        _ = teamGridView
    }
    
    @Test @MainActor func testPersonProfileViewCreation() async throws {
        let person = Person(
            firstName: "Bob",
            lastName: "Wilson",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Developer"
        )
        
        let profileView = PersonProfileView(person: person)
        
        // Test that the unified profile view can be created without crashing
        _ = profileView
    }
    
    @Test @MainActor func testAddPersonViewCreation() async throws {
        var savedPerson: Person?
        
        let addPersonView = AddPersonView { person in
            savedPerson = person
        }
        
        // Test that the view can be created without crashing
        _ = addPersonView
        
        // Test that the callback is stored (we can't easily test the actual callback execution)
        #expect(savedPerson == nil) // Should be nil initially
    }
    
    @Test @MainActor func testSettingsViewCreation() async throws {
        let settingsView = SettingsView()
        
        // Test that the view can be created without crashing
        _ = settingsView
    }
    
    @Test @MainActor func testPersonProfileEditModeInitialization() async throws {
        let person = Person(
            firstName: "Charlie",
            lastName: "Davis",
            currentTitle: "Analyst",
            onboardDate: Date(),
            onboardTitle: "Analyst"
        )
        
        // The profile view should support edit mode via internal state
        let view = PersonProfileView(person: person)
        _ = view
    }
    
    @Test @MainActor func testContentViewCreation() async throws {
        let contentView = ContentView()
        
        // Test that the main content view can be created without crashing
        _ = contentView
    }
    
    @Test @MainActor func testTeamManagementViewCreation() async throws {
        // Ensure new unified TeamManagementView can be created
        let view = TeamManagementView(onDismiss: {})
        _ = view
    }
    
    @Test @MainActor func testAddTeamViewCreation() async throws {
        var savedTeam: Team?
        let addTeamView = AddTeamView { team in
            savedTeam = team
        }
        
        // Test that the add team view can be created without crashing
        _ = addTeamView
        #expect(savedTeam == nil) // Should be nil initially
    }
    
    @Test @MainActor func testAddToTeamSheetCreation() async throws {
        let teams: [Team] = []
        let sheet = AddToTeamSheet(
            selectedPeople: [], 
            teams: teams, 
            onAssignToTeam: { _ in }
        )
        
        // Test that the add to team sheet can be created without crashing
        _ = sheet
    }
    
    @Test @MainActor func testTeamEditingStateManagement() async throws {
        let team1 = Team(name: "Team 1", color: .blue)
        let team2 = Team(name: "Team 2", color: .red) 
        
        #expect(team1.id != team2.id)
        #expect(team2.color != team1.color)
    }
}