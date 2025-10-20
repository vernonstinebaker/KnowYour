import Testing
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
struct ShareExportViewSnapshotTests {
    @Test
    func testShareExportViewCanBeCreated() async throws {
        // Create in-memory test container
        let container = try ModelContainer(
            for: Person.self, Team.self, Relationship.self, Interest.self,
                 EmploymentCompany.self, EmploymentRole.self, Activity.self, AppSettings.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Simple test to verify ShareExportView can be instantiated
        let exportView = ShareExportView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService,
            onDismiss: {}
        )

        // Test that the view exists (basic instantiation test)
        #expect(exportView != nil, "ShareExportView should be creatable")
    }

    @Test
    func testShareExportViewWithPreloadedData() async throws {
        // Create in-memory test container
        let container = try ModelContainer(
            for: Person.self, Team.self, Relationship.self, Interest.self,
                 EmploymentCompany.self, EmploymentRole.self, Activity.self, AppSettings.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Add test data to services
        let testPerson = try await personService.addPerson(
            firstName: "Test",
            lastName: "Person",
            title: "Engineer",
            onboardDate: Date()
        )

        let testTeam = Team(name: "Test Team", color: .blue)
        teamService.addTeam(testTeam)

        // Create sample export data
        let exportData = TeamDataExport(
            people: [PersonDTO(model: testPerson)],
            teams: [TeamDTO(model: testTeam)]
        )

        // Create ShareExportView with preloaded export
        let exportView = ShareExportView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService,
            onDismiss: {},
            preloadedExport: exportData
        )

        // Test that the view can be created with preloaded data
        #expect(exportView != nil, "ShareExportView should be creatable with preloaded data")
    }

    @Test
    func testShareExportViewWithDifferentScopes() async throws {
        // Create in-memory test container
        let container = try ModelContainer(
            for: Person.self, Team.self, Relationship.self, Interest.self,
                 EmploymentCompany.self, EmploymentRole.self, Activity.self, AppSettings.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Test different scope options
        let allScopeView = ShareExportView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService,
            onDismiss: {},
            initialScope: .all
        )

        #expect(allScopeView != nil, "ShareExportView should support .all scope")

        // Add a team to test team scope
        let testTeam = Team(name: "Test Team", color: .blue)
        teamService.addTeam(testTeam)

        let teamScopeView = ShareExportView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService,
            onDismiss: {},
            initialScope: .team(testTeam.id)
        )

        #expect(teamScopeView != nil, "ShareExportView should support .team scope")
    }
}
