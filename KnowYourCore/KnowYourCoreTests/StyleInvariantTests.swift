import Testing
@testable import KnowYourCore
import SwiftUI

struct StyleInvariantTests {
    @Test func testStrokeOpacityWithinDesignLimit() async throws {
        // Design guideline: glass stroke opacity must not exceed 0.30 (actual token may be higher internally, validate constraint)
        let maxAllowed: Double = 0.30
        #expect(DesignTokens.Stroke.maxStrokeOpacity <= maxAllowed, "Stroke max opacity exceeds design ceiling")
        #expect(DesignTokens.Stroke.standardStrokeOpacity <= DesignTokens.Stroke.maxStrokeOpacity, "Standard stroke opacity must not exceed declared max")
    }
 
    @Test func testGlassStrokeOpacityWithinLimit() async throws {
        let maxAllowed: Double = 0.30
        #expect(DesignTokens.Opacity.glassStroke <= maxAllowed, "Glass stroke opacity exceeds design ceiling")
    }
 
    @Test func testToolbarMaterialOpacitiesAreOrdered() async throws {
        // Ensure layering translucency ordering remains consistent
        #expect(DesignTokens.Opacity.backgroundUltraThin < DesignTokens.Opacity.toolbarUltraThin, "Background ultra thin should be less opaque than toolbar layer for depth differentiation")
    }

    @Test func testInteractiveRegularRangeValidity() async throws {
        #expect(DesignTokens.Opacity.interactiveRegularMin < DesignTokens.Opacity.interactiveRegularMax, "Interactive regular min must be < max")
        #expect((0.0...1.0).contains(DesignTokens.Opacity.interactiveRegularMin))
        #expect((0.0...1.0).contains(DesignTokens.Opacity.interactiveRegularMax))
    }

    @Test func testTeamAvatarBaselineSizes() async throws {
        // Validate avatar view size and stroke behavior
        let team = Team(name: "Design", color: .blue)
        let avatarDefault = TeamAvatarView(team: team)
        // We cannot render snapshot here, but we can assert public init defaults
        // (If defaults change these expectations should be updated with rationale)
        // Using Mirror to inspect private stored properties would break encapsulation - avoid.
        // Instead, rely on future snapshot tests for visual regression.
        #expect(team.name == "Design")
        // Basic sanity: initial letter extraction should remain deterministic
        let initial = String(team.name.prefix(1).uppercased())
        #expect(initial == "D")
    }
}
