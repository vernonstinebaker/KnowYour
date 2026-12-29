@testable import KnowYourCore
import Testing

/// Central assertion helpers for design token & style invariants.
enum DesignTokenAsserts {
    static func assertStrokeOpacities(maxAllowed: Double = 0.30) {
        #expect(DesignTokens.Stroke.maxStrokeOpacity <= maxAllowed, "Stroke max opacity exceeds design ceiling")
        #expect(
            DesignTokens.Stroke.standardStrokeOpacity <= DesignTokens.Stroke.maxStrokeOpacity,
            "Standard stroke opacity must not exceed declared max"
        )
    }

    static func assertGlassStroke(maxAllowed: Double = 0.30) {
        #expect(DesignTokens.Opacity.glassStroke <= maxAllowed, "Glass stroke opacity exceeds design ceiling")
    }

    static func assertMaterialOpacityOrdering() {
        #expect(
            DesignTokens.Opacity.backgroundUltraThin < DesignTokens.Opacity.toolbarUltraThin,
            "Background ultra thin should be less opaque than toolbar layer"
        )
    }
}
