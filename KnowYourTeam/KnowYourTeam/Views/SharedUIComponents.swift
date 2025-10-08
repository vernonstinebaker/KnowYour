import SwiftUI
import KnowYourCore

/// A view modifier that applies the standard "Liquid Glass" card aesthetic.
/// This includes the background material, corner radius, stroke, and shadow.
struct GlassCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .cardMaterial()
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(DesignTokens.Opacity.glassStroke),
                                Color.white.opacity(DesignTokens.Opacity.gradientHighlightBottom),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.5
                    )
            )
            .cardShadow()
    }
}

extension View {
    /// Applies the standard "Liquid Glass" card aesthetic to a view.
    func glassCardStyle() -> some View {
        self.modifier(GlassCardStyle())
    }
}
