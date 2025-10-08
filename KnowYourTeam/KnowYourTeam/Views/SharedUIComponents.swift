import SwiftUI
import KnowYourCore

// MARK: - Glass Card Style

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

// MARK: - Section Header

/// A reusable view for displaying a consistent section header title with a divider.
struct SectionHeader: View {
    let title: String
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(scaledFont(.subheadline, weight: .semibold))
                .foregroundColor(.primary)
                .kerning(0.5)
            Rectangle()
                .fill(Color.primary.opacity(DesignTokens.Opacity.divider))
                .frame(height: 1)
        }
    }

    private func scaledFont(_ style: Font.TextStyle, weight: Font.Weight? = nil) -> Font {
        // This is a simplified version of the helper in PersonProfileView.
        // For a full design system, this could be further centralized.
        let baseFont = Font.system(style, design: .default)
        return weight.map { baseFont.weight($0) } ?? baseFont
    }
}

// MARK: - Floating Toolbar

/// A reusable floating toolbar with the standard "Liquid Glass" capsule aesthetic.
struct FloatingToolbar<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.m) {
            content
        }
        .padding(.horizontal, DesignTokens.Spacing.l)
        .padding(.vertical, DesignTokens.Spacing.m)
        .toolbarMaterial()
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5))
        .padding(DesignTokens.Spacing.l)
    }
}