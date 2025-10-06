import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct TeamPillViewSnapshotTests {
    @Test @MainActor
    func testTeamPillSelectedSnapshot() async throws {
        let team = Team(name: "Engineering", color: .blue)
        let pill = TeamPillView(team: team, isSelected: true, onTap: {})

        let hash = SnapshotHelper.hash(pill)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(pill)
        #expect(text.contains("Engineering"))
    }

    @Test @MainActor
    func testTeamPillUnselectedSnapshot() async throws {
        let team = Team(name: "Product", color: .green)
        let pill = TeamPillView(team: team, isSelected: false, onTap: {})

        let hash = SnapshotHelper.hash(pill)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(pill)
        #expect(text.contains("Product"))
    }

    @Test @MainActor
    func testTeamPillAllTeamsSelectedSnapshot() async throws {
        let pill = TeamPillView(allTeams: true, onTap: {})

        let hash = SnapshotHelper.hash(pill)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(pill)
        #expect(text.contains("All Teams"))
    }

    @Test @MainActor
    func testTeamPillAllTeamsUnselectedSnapshot() async throws {
        let pill = TeamPillView(allTeams: false, onTap: {})

        let hash = SnapshotHelper.hash(pill)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(pill)
        #expect(text.contains("All Teams"))
    }

    @Test @MainActor
    func testTeamPillWithCustomIconSnapshot() async throws {
        let team = Team(name: "Design", color: .purple)
        let pill = TeamPillView(team: team, isSelected: true, icon: "star.fill", onTap: {})

        let hash = SnapshotHelper.hash(pill)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(pill)
        #expect(text.contains("Design"))
    }

    @Test @MainActor
    func testTeamPillDifferentColorsSnapshot() async throws {
        let colors: [TeamColor] = [.blue, .green, .purple, .orange, .red]

        for color in colors {
            let team = Team(name: "Team \(color.rawValue)", color: color)
            let pill = TeamPillView(team: team, isSelected: true, onTap: {})

            let hash = SnapshotHelper.hash(pill)
            #expect(!hash.isEmpty)

            let text = SnapshotHelper.snapshot(pill)
            #expect(text.contains("Team \(color.rawValue)"))
        }
    }

    @Test @MainActor
    func testTeamPillLongNameSnapshot() async throws {
        let team = Team(name: "Very Long Team Name That Should Be Truncated", color: .blue)
        let pill = TeamPillView(team: team, isSelected: false, onTap: {})

        let hash = SnapshotHelper.hash(pill)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(pill)
        #expect(text.contains("Very Long Team Name That Should Be Truncated"))
    }

    @Test @MainActor
    func testTeamPillAccessibilitySelected() async throws {
        let team = Team(name: "Marketing", color: .orange)
        let pill = TeamPillView(team: team, isSelected: true, onTap: {})

        let text = SnapshotHelper.snapshot(pill)
        #expect(text.contains("Marketing"))
    }

    @Test @MainActor
    func testTeamPillAccessibilityUnselected() async throws {
        let team = Team(name: "Operations", color: .red)
        let pill = TeamPillView(team: team, isSelected: false, onTap: {})

        let text = SnapshotHelper.snapshot(pill)
        #expect(text.contains("Operations"))
    }
}