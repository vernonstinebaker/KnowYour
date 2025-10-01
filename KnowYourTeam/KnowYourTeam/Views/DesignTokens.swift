import SwiftUI

/// Centralized design tokens for Liquid Glass implementation.
/// Phase 1: Local to KnowYourTeam; can be elevated to KnowYourCore when shared by multiple modules.
enum DesignTokens {
    /// Opacity tokens centralizing translucency values across glass components.
    enum Opacity {
        static let toolbarUltraThin: Double = 0.25   // HIG: toolbar .ultraThinMaterial.opacity(0.25)
        static let backgroundUltraThin: Double = 0.15 // Main background elements
        static let interactiveRegularMin: Double = 0.4
        static let interactiveRegularMax: Double = 0.6
        static let pillUnselectedMaterial: Double = 0.55 // Matches pills and add button coherence
        static let pillUnselectedTintIOS: Double = 0.26
        static let pillUnselectedTintMac: Double = 0.42
        static let pillSelectedBase: Double = 0.92
        static let pillSelectedGlassOverlay: Double = 0.85
        static let addButtonMaterial: Double = 0.6
        static let addButtonGradientHighlight: Double = 0.3
        static let addButtonGradientShadow: Double = 0.15
        static let glassStroke: Double = 0.4
        static let glassShadowBase: Double = 0.1
    }
    /// Layout spacing, sizing, and padding tokens ensuring consistency across devices.
    enum Layout {
        static let pillBarHeight: CGFloat = 60
        static let gridSpacing: CGFloat = 14
        static let horizontalPaddingIOS: CGFloat = 16
        static let horizontalPaddingMac: CGFloat = 24
        static let bottomPaddingIOS: CGFloat = 80
        static let bottomPaddingMac: CGFloat = 100
        static let pillHorizontalSpacing: CGFloat = 12
        static let pillHorizontalPadding: CGFloat = 16
        static let pillVerticalPadding: CGFloat = 6 // Adjusted to match current pill sizing
    }
    /// Stroke opacity tokens (cap at 0.3 per design guidelines for subtle glass edges).
    enum Stroke {
        static let standardStrokeOpacity: Double = 0.3
        static let maxStrokeOpacity: Double = 0.3
    }
    /// Shadow colors for elevation; keep subtle to preserve glass effect.
    enum Shadows {
        static let floatingButton = Color.black.opacity(0.1)
    }
    /// Gradient definitions for layered glass lighting effects (highlight → mid → clear → shadow).
    enum Gradients {
        static let pillBarOverlay = LinearGradient(
            colors: [
                Color.white.opacity(0.12),
                Color.white.opacity(0.04),
                Color.black.opacity(0.15)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        static let pillSelectedGlass = LinearGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.4),
                Color.white.opacity(0.2),
                Color.clear,
                Color.black.opacity(0.1)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        static let pillUnselectedStroke = LinearGradient(
            colors: [
                Color.white.opacity(0.55),
                Color.white.opacity(0.15)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        static let addButtonGlass = LinearGradient(
            colors: [
                Color.white.opacity(Opacity.addButtonGradientHighlight),
                Color.clear,
                Color.black.opacity(Opacity.addButtonGradientShadow)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        static let interactiveGlass = LinearGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.25),
                Color.white.opacity(0.1),
                Color.clear,
                Color.black.opacity(0.08)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        static let toolbarRadial = RadialGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.2),
                Color.white.opacity(0.08),
                Color.clear
            ]),
            center: .topLeading,
            startRadius: 6,
            endRadius: 35
        )
    }
}
