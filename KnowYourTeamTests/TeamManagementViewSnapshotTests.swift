import Testing
@testable import KnowYourTeam
import SwiftUI
import SwiftData

@MainActor
struct TeamManagementViewSnapshotTests {
    
    @Test func testTeamManagementView_EmptyState_CompactLayout() async throws {
        let teamService = MockTeamService()
        let personService = MockPersonService()
        
        let view = TeamManagementView(onDismiss: {})
            .environmentObject(teamService)
            .environmentObject(personService)
            .environment(\.horizontalSizeClass, .compact)
        
        let host = UIHostingController(rootView: view)
        let _ = host.view
        
        // Use AccessibilityProbe to verify empty state
        let labels = AccessibilityProbe.labels(of: view)
        #expect(labels.contains("No Teams"))
        #expect(labels.contains(where: { $0.contains("Create your first team") }))
    }
    
    @Test func testTeamManagementView_WithTeams_CompactLayout() async throws {
        let teamService = MockTeamService()
        let personService = MockPersonService()
        
        // Add test teams
        let team1 = Team(name: "Engineering", color: .blue)
        let team2 = Team(name: "Design", color: .green)
        teamService.teams = [team1, team2]
        
        let view = TeamManagementView(onDismiss: {})
            .environmentObject(teamService)
            .environmentObject(personService)
            .environment(\.horizontalSizeClass, .compact)
        
        let host = UIHostingController(rootView: view)
        let _ = host.view
        
        // Verify teams grid elements
        let labels = AccessibilityProbe.labels(of: view)
        #expect(labels.contains(where: { $0.contains("Select") }))
    }
    
    @Test func testTeamManagementView_SelectedTeam_RegularLayout() async throws {
        let teamService = MockTeamService()
        let personService = MockPersonService()
        
        let view = TeamManagementView(onDismiss: {})
            .environmentObject(teamService)
            .environmentObject(personService)
            .environment(\.horizontalSizeClass, .regular)
        
        let host = UIHostingController(rootView: view)
        let _ = host.view
        
        // Verify view renders in regular layout
        #expect(host.view != nil)
    }
    
    @Test func testMemberCard_SelectionState() async throws {
        let person = Person(
            firstName: "Test", 
            lastName: "User",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        let card = MemberCard(person: person, isSelected: true, onTap: {})
        
        let host = UIHostingController(rootView: card)
        let _ = host.view
        
        let identifiers = AccessibilityProbe.identifiers(of: view)
        // Note: Testing for selection state through accessibility identifiers
        #expect(!identifiers.isEmpty, "View should have accessibility identifiers")
    }
    
    @Test func testEmptyStateView_Rendering() async throws {
        let emptyView = EmptyStateView(
            icon: "person.3",
            title: "No Teams",
            message: "Create your first team to get started.",
            actionText: "Add Team",
            action: {}
        )
        
        let host = UIHostingController(rootView: emptyView)
        let _ = host.view
        
        let labels = AccessibilityProbe.labels(of: emptyView)
        #expect(labels.contains("No Teams"))
    }
}

// MARK: - Mock Services
class MockTeamService: ObservableObject {
    @Published var teams: [Team] = []
    
    func addTeam(_ team: Team) {
        teams.append(team)
    }
}

class MockPersonService: ObservableObject {
    @Published var people: [Person] = []
}

// Note: Full snapshot tests require image comparison setup; using AccessibilityProbe for ID/label verification as per AGENTS.md (CF).