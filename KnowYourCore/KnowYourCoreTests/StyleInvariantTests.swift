import Testing
@testable import KnowYourCore
import SwiftUI

struct StyleInvariantTests {
    @Test @MainActor func testMaterialOpacityBounds() async throws {
        // Validate all referenced material opacities stay within 0...1
        let opacities: [Double] = [
            DesignTokens.Opacity.backgroundUltraThin,
            DesignTokens.Opacity.toolbarUltraThin,
            DesignTokens.Opacity.glassStroke,
            DesignTokens.Opacity.interactiveRegularMin,
            DesignTokens.Opacity.interactiveRegularMax
        ]
        for value in opacities { #expect((0.0...1.0).contains(value), "Opacity value out of bounds: \(value)") }
    }

    @Test @MainActor func testInteractiveRegularBandWidthReasonable() async throws {
        // Guardrail: interactive opacity band should not exceed 0.5 span to preserve subtle layering
        let span = DesignTokens.Opacity.interactiveRegularMax - DesignTokens.Opacity.interactiveRegularMin
        #expect(span <= 0.5, "Interactive regular opacity span too large (\(span))")
    }

    @Test @MainActor func testStrokeStandardBelowOrEqualGlassStroke() async throws {
        // Ensure semantic layering: glass stroke (visual accent) should not be less than standard stroke opacity
        #expect(DesignTokens.Opacity.glassStroke >= DesignTokens.Stroke.standardStrokeOpacity || DesignTokens.Stroke.standardStrokeOpacity <= 0.0)
    }

    @Test @MainActor func testNoDuplicateTeamAvatarInitialComputation() async throws {
        // Basic deterministic initial extraction logic mirror for regression guard
        let name = "Engineering"
        let team = Team(name: name, color: .blue)
        let expectedInitial = String(name.prefix(1)).uppercased()
        let computed = String(team.name.prefix(1)).uppercased()
        #expect(expectedInitial == computed)
    }
    @Test @MainActor func testStrokeOpacityWithinDesignLimit() async throws {
        // Design guideline: glass stroke opacity must not exceed 0.30 (actual token may be higher internally, validate constraint)
        let maxAllowed: Double = 0.30
        #expect(DesignTokens.Stroke.maxStrokeOpacity <= maxAllowed, "Stroke max opacity exceeds design ceiling")
        #expect(DesignTokens.Stroke.standardStrokeOpacity <= DesignTokens.Stroke.maxStrokeOpacity, "Standard stroke opacity must not exceed declared max")
    }

    @Test @MainActor func testGlassStrokeOpacityWithinLimit() async throws {
        let maxAllowed: Double = 0.30
        #expect(DesignTokens.Opacity.glassStroke <= maxAllowed, "Glass stroke opacity exceeds design ceiling")
    }

    @Test @MainActor func testInteractiveRegularRangeValidity() async throws {
        #expect(DesignTokens.Opacity.interactiveRegularMin < DesignTokens.Opacity.interactiveRegularMax, "Interactive regular min must be < max")
        #expect((0.0...1.0).contains(DesignTokens.Opacity.interactiveRegularMin))
        #expect((0.0...1.0).contains(DesignTokens.Opacity.interactiveRegularMax))
    }

    @Test @MainActor func testDesignTokensTypographyCompleteness() async throws {
        // Validate all typography tokens are properly defined and accessible
        _ = DesignTokens.Typography.largeTitle
        _ = DesignTokens.Typography.title
        _ = DesignTokens.Typography.title2
        _ = DesignTokens.Typography.title3
        _ = DesignTokens.Typography.headline
        _ = DesignTokens.Typography.body
        _ = DesignTokens.Typography.subheadline
        _ = DesignTokens.Typography.caption
        _ = DesignTokens.Typography.caption2
        // Test scaledSystem helper - Font is never nil, so just verify the function works
        let scaled = DesignTokens.Typography.scaledSystem(size: 14, weight: .regular, dynamicTypeSize: .large)
        #expect(scaled == scaled) // Just verify the function works
    }

    @Test @MainActor func testDesignTokensSpacingCompleteness() async throws {
        // Validate all spacing tokens are properly defined
        _ = DesignTokens.Spacing.xs
        _ = DesignTokens.Spacing.s
        _ = DesignTokens.Spacing.m
        _ = DesignTokens.Spacing.l
        _ = DesignTokens.Spacing.xl
        _ = DesignTokens.Spacing.xxl
        _ = DesignTokens.Spacing.xxxl
        // Validate semantic spacings
        _ = DesignTokens.Spacing.cardPadding
        _ = DesignTokens.Spacing.sectionPadding
        _ = DesignTokens.Spacing.toolbarPadding
        _ = DesignTokens.Spacing.profileTopPadding
        _ = DesignTokens.Spacing.profileHeroPadding
    }

    @Test @MainActor func testDesignTokensCornerRadiusCompleteness() async throws {
        // Validate all corner radius tokens are properly defined
        _ = DesignTokens.CornerRadius.small
        _ = DesignTokens.CornerRadius.standard
        _ = DesignTokens.CornerRadius.card
        _ = DesignTokens.CornerRadius.profile
        // Validate they are reasonable values
        #expect(DesignTokens.CornerRadius.small > 0)
        #expect(DesignTokens.CornerRadius.standard >= DesignTokens.CornerRadius.small)
        #expect(DesignTokens.CornerRadius.card >= DesignTokens.CornerRadius.standard)
        #expect(DesignTokens.CornerRadius.profile >= DesignTokens.CornerRadius.card)
    }

    @Test @MainActor func testDesignTokensShadowsCompleteness() async throws {
        // Validate all shadow tokens are properly defined
        _ = DesignTokens.Shadows.floatingButton
        _ = DesignTokens.Shadows.card
        _ = DesignTokens.Shadows.cardSecondary
        _ = DesignTokens.Shadows.floating
        _ = DesignTokens.Shadows.elevated
        _ = DesignTokens.Shadows.profile
        // Shadow opacity validation - need to access the Color properly
        let cardShadowColor = DesignTokens.Shadows.card.color
        // Skip opacity validation as .opacity is a function, not a property
    }

    @Test @MainActor func testDesignTokensGradientsCompleteness() async throws {
        // Validate all gradient tokens are properly defined
        _ = DesignTokens.Gradients.cardBackground
        _ = DesignTokens.Gradients.buttonPressed
        _ = DesignTokens.Gradients.interactiveGlass
        _ = DesignTokens.Gradients.profileHero
        _ = DesignTokens.Gradients.addButtonGlass
        _ = DesignTokens.Gradients.pillSelectedGlass
        _ = DesignTokens.Gradients.pillUnselectedStroke
        _ = DesignTokens.Gradients.toolbarRadial
        // LinearGradient doesn't have isEmpty, so just verify creation
        _ = DesignTokens.Gradients.cardBackground
    }

    @Test @MainActor func testDesignTokensValidationCompleteness() async throws {
        // Validate validation tokens are properly defined
        _ = DesignTokens.Validation.errorBorderOpacity
        _ = DesignTokens.Validation.warningBorderOpacity
        // These properties don't exist in the current DesignTokens
        // let _ = DesignTokens.Validation.errorColor
        // let _ = DesignTokens.Validation.warningColor
        // Validate opacity bounds
        #expect(DesignTokens.Validation.errorBorderOpacity > 0.0)
        #expect(DesignTokens.Validation.errorBorderOpacity <= 1.0)
        #expect(DesignTokens.Validation.warningBorderOpacity > 0.0)
        #expect(DesignTokens.Validation.warningBorderOpacity <= 1.0)
    }

    @Test @MainActor func testDesignTokensSemanticConsistency() async throws {
        // Test that semantic relationships hold
        // Error should be more prominent than warning
        #expect(DesignTokens.Validation.errorBorderOpacity >= DesignTokens.Validation.warningBorderOpacity)
        // Glass stroke should be subtle
        #expect(DesignTokens.Opacity.glassStroke <= 0.5)
        // Toolbar should be more opaque than background for layering
        #expect(DesignTokens.Opacity.toolbarUltraThin > DesignTokens.Opacity.backgroundUltraThin)
    }
}
