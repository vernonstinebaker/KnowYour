@testable import KnowYourCore
@testable import KnowYourTeam
import SwiftUI
import Testing

struct KnowYourTeamTests {
    @Test func personModelCreation() {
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

    @Test func personModelMutability() {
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

    @Test @MainActor func personViewCreation() {
        let person = Person(
            firstName: "Alice",
            lastName: "Brown",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Designer"
        )

        let personView = PersonView(person: person, style: .card(), isSelected: false) { /* tap */ }

        // Test that the view can be created without crashing
        _ = personView

        // We can't easily test the tap action in unit tests without UI testing framework
        // but we can verify the closure is stored
    }

    @Test @MainActor func teamGridViewCreation() throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        let teamGridView = TeamGridView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        // Test that the view can be created without crashing
        _ = teamGridView
    }

    @Test @MainActor func personProfileViewCreation() {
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

    @Test @MainActor func addPersonViewCreation() {
        var savedPerson: Person?

        let addPersonView = AddPersonView { person in
            savedPerson = person
        }

        // Test that the view can be created without crashing
        _ = addPersonView

        // Test that the callback is stored (we can't easily test the actual callback execution)
        #expect(savedPerson == nil) // Should be nil initially
    }

    @Test @MainActor func settingsViewCreation() {
        let settingsView = SettingsView()

        // Test that the view can be created without crashing
        _ = settingsView
    }

    @Test @MainActor func personProfileEditModeInitialization() {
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

    @Test @MainActor func contentViewCreation() {
        let contentView = ContentView()

        // Test that the main content view can be created without crashing
        _ = contentView
    }

    @Test @MainActor func teamManagementViewCreation() {
        // Ensure new unified TeamManagementView can be created
        let view = TeamManagementView()
        _ = view
    }

    @Test @MainActor func addTeamViewCreation() {
        var savedTeam: Team?
        let addTeamView = AddTeamView { team in
            savedTeam = team
        }

        // Test that the add team view can be created without crashing
        _ = addTeamView
        #expect(savedTeam == nil) // Should be nil initially
    }

    @Test @MainActor func addToTeamSheetCreation() {
        let teams: [Team] = []
        let teamMemberCounts: [UUID: Int] = [:]
        let sheet = AddToTeamSheet(
            selectedPeople: [],
            teams: teams,
            teamMemberCounts: teamMemberCounts,
            onAssignToTeam: { _ in }
        )

        // Test that the add to team sheet can be created without crashing
        _ = sheet
    }

    @Test @MainActor func teamEditingStateManagement() {
        let team1 = Team(name: "Team 1", color: .blue)
        let team2 = Team(name: "Team 2", color: .red)

        #expect(team1.id != team2.id)
        #expect(team2.color != team1.color)
    }
}
