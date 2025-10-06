import Testing
import SwiftUI
@testable import KnowYourTeam

struct EmptyStateViewsSnapshotTests {
    @Test @MainActor
    func testNoTeamMembersEmptyStateSnapshot() async throws {
        let showingAddPerson = Binding.constant(false)
        let emptyState = NoTeamMembersEmptyState(showingAddPerson: showingAddPerson, searchText: "")

        let hash = SnapshotHelper.hash(emptyState)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(emptyState)
        #expect(text.contains("No Team Members"))
        #expect(text.contains("Add your first team member to get started"))
        #expect(text.contains("empty.state.no.members"))
        #expect(text.contains("empty.state.add.member.button"))
    }

    @Test @MainActor
    func testNoTeamMembersEmptyStateWithSearchSnapshot() async throws {
        let showingAddPerson = Binding.constant(false)
        let emptyState = NoTeamMembersEmptyState(showingAddPerson: showingAddPerson, searchText: "john")

        let hash = SnapshotHelper.hash(emptyState)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(emptyState)
        #expect(text.contains("No Team Members"))
        #expect(text.contains("No members match your search"))
        #expect(text.contains("empty.state.no.members"))
        // Should not contain add button when searching
        #expect(!text.contains("empty.state.add.member.button"))
    }

    @Test @MainActor
    func testCombinedEmptyStateSnapshot() async throws {
        let showingAddPerson = Binding.constant(false)
        let showingAddTeam = Binding.constant(false)
        let emptyState = CombinedNoTeamsAndMembersEmptyState(
            showingAddPerson: showingAddPerson,
            showingAddTeam: showingAddTeam,
            searchText: ""
        )

        let hash = SnapshotHelper.hash(emptyState)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(emptyState)
        #expect(text.contains("No Team Members"))
        #expect(text.contains("No Teams"))
        #expect(text.contains("Add your first team member to get started"))
        #expect(text.contains("Create your first team to organize your team members"))
        #expect(text.contains("empty.state.no.members"))
        #expect(text.contains("empty.state.no.teams"))
        #expect(text.contains("empty.state.add.member.button"))
        #expect(text.contains("empty.state.add.team.button"))
    }

    @Test @MainActor
    func testCombinedEmptyStateWithSearchSnapshot() async throws {
        let showingAddPerson = Binding.constant(false)
        let showingAddTeam = Binding.constant(false)
        let emptyState = CombinedNoTeamsAndMembersEmptyState(
            showingAddPerson: showingAddPerson,
            showingAddTeam: showingAddTeam,
            searchText: "engineering"
        )

        let hash = SnapshotHelper.hash(emptyState)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(emptyState)
        #expect(text.contains("No Team Members"))
        #expect(text.contains("No Teams"))
        #expect(text.contains("No members match your search"))
        #expect(text.contains("Create your first team to organize your team members"))
        #expect(text.contains("empty.state.no.members"))
        #expect(text.contains("empty.state.no.teams"))
        // Should not contain add member button when searching
        #expect(!text.contains("empty.state.add.member.button"))
        #expect(text.contains("empty.state.add.team.button"))
    }

    @Test @MainActor
    func testEmptyStateAccessibility() async throws {
        let showingAddPerson = Binding.constant(false)
        let emptyState = NoTeamMembersEmptyState(showingAddPerson: showingAddPerson, searchText: "")

        let text = SnapshotHelper.snapshot(emptyState)
        #expect(text.contains("No Team Members"))
        #expect(text.contains("empty.state.no.members"))
    }

    @Test @MainActor
    func testCombinedEmptyStateAccessibility() async throws {
        let showingAddPerson = Binding.constant(false)
        let showingAddTeam = Binding.constant(false)
        let emptyState = CombinedNoTeamsAndMembersEmptyState(
            showingAddPerson: showingAddPerson,
            showingAddTeam: showingAddTeam,
            searchText: ""
        )

        let text = SnapshotHelper.snapshot(emptyState)
        #expect(text.contains("empty.state.no.members"))
        #expect(text.contains("empty.state.no.teams"))
        #expect(text.contains("empty.state.add.member.button"))
        #expect(text.contains("empty.state.add.team.button"))
    }
}