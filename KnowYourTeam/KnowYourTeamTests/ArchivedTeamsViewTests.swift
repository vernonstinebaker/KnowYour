import Testing
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
struct ArchivedTeamsViewTests {
    var teamService: TeamService
    var container: ModelContainer
    
    init() {
        // Create in-memory container for testing
        let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self, TeamMembership.self] as! [any PersistentModel.Type])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: schema, configurations: [configuration])
        teamService = TeamService(container: container)
    }
    
    // Note: ArchivedTeamsView tests focus on service layer logic for archived team operations.
    // UI testing and visual validation is handled by other test files in the suite.
    
    @Test func loadArchivedTeamsWhenEmpty() async {
        // Given: No archived teams exist
        let archivedTeams = teamService.getArchivedTeams()
        
        // When: Loading archived teams
        // Then: Should return empty array
        #expect(archivedTeams.isEmpty)
    }
    
    @Test func loadArchivedTeamsWithData() {
        // Given: A team is created and archived
        let team = Team(name: "Test Team", color: .red)
        teamService.addTeam(team)
        teamService.softDeleteTeam(id: team.id)
        
        try! container.mainContext.save()
        // When: Loading archived teams
        let archivedTeams = teamService.getArchivedTeams()
        // Then: Should return the archived team
        #expect(archivedTeams.count == 1)
        #expect(archivedTeams.first?.name == "Test Team")
        #expect(archivedTeams.first?.isDeleted == true)
        #expect(archivedTeams.first?.deletedDate != nil)
    }
    
    @Test func restoreArchivedTeam() {
        // Given: A team is created and archived
        let team = Team(name: "Test Team", color: .red)
        teamService.addTeam(team)
        teamService.softDeleteTeam(id: team.id)
        
        // Verify team is archived
        var archivedTeams = teamService.getArchivedTeams()
        #expect(archivedTeams.count == 1)
        #expect(teamService.teams.count == 0) // No active teams
        
        // When: Restoring the archived team
        teamService.restoreTeam(id: team.id)
        
        // Then: Team should be active again
        archivedTeams = teamService.getArchivedTeams()
        #expect(archivedTeams.count == 0) // No archived teams
        #expect(teamService.teams.count == 1) // One active team
        #expect(teamService.teams.first?.name == "Test Team")
        #expect(teamService.teams.first?.isDeleted != true)
        #expect(teamService.teams.first?.deletedDate == nil)
    }
    
    @Test func permanentDeleteTeam() {
        // Given: A team is created and archived
        let team = Team(name: "Test Team", color: .red)
        teamService.addTeam(team)
        teamService.softDeleteTeam(id: team.id)
        
        // Verify team is archived
        var archivedTeams = teamService.getArchivedTeams()
        #expect(archivedTeams.count == 1)
        
        // When: Permanently deleting the team
        teamService.deleteTeam(id: team.id)
        
        // Then: Team should be completely removed
        archivedTeams = teamService.getArchivedTeams()
        #expect(archivedTeams.count == 0)
        #expect(teamService.teams.count == 0)
    }
}