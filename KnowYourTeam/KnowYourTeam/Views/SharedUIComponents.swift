import SwiftUI
import KnowYourCore

// MARK: - Glass Card Style

/// Applies the standard "Liquid Glass" card aesthetic using shared design tokens.
extension View {
    func glassCardStyle() -> some View {
        self
            .background(.ultraThinMaterial)
            .cornerRadius(DesignTokens.CornerRadius.card)
            .shadow(
                color: DesignTokens.Shadows.card.color,
                radius: DesignTokens.Shadows.card.radius,
                x: DesignTokens.Shadows.card.x,
                y: DesignTokens.Shadows.card.y
            )
    }
}
