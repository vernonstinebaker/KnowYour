import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct LiquidGlassButtonTests {
    @Test @MainActor
    func testLiquidGlassButtonSnapshot() async throws {
        let button = LiquidGlassButton(
            title: "Test Button",
            systemImage: "star.fill",
            action: {}
        )

        let hash = SnapshotHelper.hash(button)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(button)
        #expect(text.contains("Test Button"))
    }

    @Test @MainActor
    func testLiquidGlassMenuButtonSnapshot() async throws {
        let menuButton = LiquidGlassMenuButton(
            title: "Test Menu",
            systemImage: "ellipsis.circle"
        ) {
            Button("Option 1", action: {})
            Button("Option 2", action: {})
        }

        let hash = SnapshotHelper.hash(menuButton)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(menuButton)
        #expect(text.contains("Test Menu"))
    }

    @Test @MainActor
    func testLiquidGlassButtonAccessibility() async throws {
        let button = LiquidGlassButton(
            title: "Accessible Button",
            systemImage: "heart.fill",
            action: {}
        )

        let text = SnapshotHelper.snapshot(button)
        #expect(text.contains("Accessible Button"))
    }

    @Test @MainActor
    func testLiquidGlassMenuButtonAccessibility() async throws {
        let menuButton = LiquidGlassMenuButton(
            title: "Accessible Menu",
            systemImage: "line.horizontal.3"
        ) {
            Button("Action 1", action: {})
            Button("Action 2", action: {})
        }

        let text = SnapshotHelper.snapshot(menuButton)
        #expect(text.contains("Accessible Menu"))
    }
}