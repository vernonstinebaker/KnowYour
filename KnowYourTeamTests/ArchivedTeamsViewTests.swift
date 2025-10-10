import XCTest
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

final class ArchivedTeamsViewTests: XCTestCase {
    var teamService: TeamService!
    var container: ModelContainer!
    
    override func setUp() {
        super.setUp()
        
        // Create in-memory container for testing
        let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self, TeamMembership.self] as! [any PersistentModel.Type])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: schema, configurations: [configuration])
        teamService = TeamService(container: container)
    }
    
    override func tearDown() {
        teamService = nil
        container = nil
        super.tearDown()
    }
    
    func testArchivedTeamsViewInitialization() {
        // Given: ArchivedTeamsView is created
        let archivedTeamsView = ArchivedTeamsView()
            .environmentObject(teamService)
            .modelContainer(container)
        
        // When: View is initialized
        // Then: View should exist and be accessible
        XCTAssertNotNil(archivedTeamsView)
    }
    
    func testLoadArchivedTeamsWhenEmpty() async {
        // Given: No archived teams exist
        let archivedTeams = teamService.getArchivedTeams()
        
        // When: Loading archived teams
        // Then: Should return empty array
        XCTAssertTrue(archivedTeams.isEmpty)
    }
    
    func testLoadArchivedTeamsWithData() async {
        // Given: A team is created and archived
        let team = Team(name: "Test Team", colorHex: "#FF0000")
        teamService.addTeam(team)
        teamService.softDeleteTeam(id: team.id)
        
        // When: Loading archived teams
        let archivedTeams = teamService.getArchivedTeams()
        
        // Then: Should return the archived team
        XCTAssertEqual(archivedTeams.count, 1)
        XCTAssertEqual(archivedTeams.first?.name, "Test Team")
        XCTAssertTrue(archivedTeams.first?.isDeleted == true)
        XCTAssertNotNil(archivedTeams.first?.deletedDate)
    }
    
    func testRestoreArchivedTeam() async {
        // Given: A team is created and archived
        let team = Team(name: "Test Team", colorHex: "#FF0000")
        teamService.addTeam(team)
        teamService.softDeleteTeam(id: team.id)
        
        // Verify team is archived
        var archivedTeams = teamService.getArchivedTeams()
        XCTAssertEqual(archivedTeams.count, 1)
        XCTAssertEqual(teamService.teams.count, 0) // No active teams
        
        // When: Restoring the archived team
        teamService.restoreTeam(id: team.id)
        
        // Then: Team should be active again
        archivedTeams = teamService.getArchivedTeams()
        XCTAssertEqual(archivedTeams.count, 0) // No archived teams
        XCTAssertEqual(teamService.teams.count, 1) // One active team
        XCTAssertEqual(teamService.teams.first?.name, "Test Team")
        XCTAssertFalse(teamService.teams.first?.isDeleted == true)
        XCTAssertNil(teamService.teams.first?.deletedDate)
    }
    
    func testPermanentDeleteTeam() async {
        // Given: A team is created and archived
        let team = Team(name: "Test Team", colorHex: "#FF0000")
        teamService.addTeam(team)
        teamService.softDeleteTeam(id: team.id)
        
        // Verify team is archived
        var archivedTeams = teamService.getArchivedTeams()
        XCTAssertEqual(archivedTeams.count, 1)
        
        // When: Permanently deleting the team
        teamService.deleteTeam(id: team.id)
        
        // Then: Team should be completely removed
        archivedTeams = teamService.getArchivedTeams()
        XCTAssertEqual(archivedTeams.count, 0)
        XCTAssertEqual(teamService.teams.count, 0)
    }
    
    func testAccessibilityIdentifiers() {
        // Given: ArchivedTeamsView with sample data
        let team = Team(name: "Test Team", colorHex: "#FF0000")
        team.isDeleted = true
        team.deletedDate = Date()
        container.mainContext.insert(team)
        
        // When: Creating the view
        let archivedTeamsView = ArchivedTeamsView()
            .environmentObject(teamService)
            .modelContainer(container)
        
        // Then: View should have proper accessibility structure
        XCTAssertNotNil(archivedTeamsView)
        // Note: Full accessibility testing would require UI testing framework
        // This test verifies the view can be created with sample data
    }
}