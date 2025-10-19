import XCTest
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
class ShareExportViewSnapshotTests: XCTestCase {
    private var container: ModelContainer!
    private var personService: PersonService!
    private var teamService: TeamService!
    private var settingsService: SettingsService!
    
    override func setUp() async throws {
        try await super.setUp()
        
        // Create in-memory test container
        container = try ModelContainer(
            for: Person.self, Team.self, Relationship.self, Interest.self, 
                 EmploymentCompany.self, EmploymentRole.self, Activity.self, AppSettings.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        
        let persistence = SwiftDataPersistenceService(container: container)
        personService = PersonService(persistenceService: persistence)
        teamService = TeamService(container: container)
        settingsService = SettingsService(persistenceService: persistence)
    }
    
    override func tearDown() async throws {
        container = nil
        personService = nil
        teamService = nil
        settingsService = nil
        try await super.tearDown()
    }
    
    func testShareExportViewCanBeCreated() async throws {
        // Simple test to verify ShareExportView can be instantiated
        let exportView = ShareExportView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService,
            onDismiss: {}
        )
        
        // Test that the view exists (basic instantiation test)
        XCTAssertNotNil(exportView, "ShareExportView should be creatable")
    }

    func testShareExportViewWithPreloadedData() async throws {
        // Add test data to services
        let testPerson = try! await personService.addPerson(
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
        XCTAssertNotNil(exportView, "ShareExportView should be creatable with preloaded data")
    }
    
    func testShareExportViewWithDifferentScopes() async throws {
        // Test different scope options
        let allScopeView = ShareExportView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService,
            onDismiss: {},
            initialScope: .all
        )
        
        XCTAssertNotNil(allScopeView, "ShareExportView should support .all scope")
        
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
        
        XCTAssertNotNil(teamScopeView, "ShareExportView should support .team scope")
    }
}
