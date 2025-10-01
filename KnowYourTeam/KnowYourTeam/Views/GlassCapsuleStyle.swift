import SwiftUI

/// Shared glass capsule styling combining layered materials + radial gradient + subtle stroke.
/// Centralizes repeated glass background / stroke code used across toolbar-like capsules.
struct GlassCapsuleStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(glassBackground)
            .overlay(glassStroke)
    }

    private var glassBackground: some View {
        ZStack {
            Capsule().fill(.thinMaterial.opacity(DesignTokens.Opacity.toolbarUltraThin))
            Capsule().fill(.ultraThinMaterial.opacity(DesignTokens.Opacity.backgroundUltraThin))
            Capsule().fill(DesignTokens.Gradients.toolbarRadial)
        }
    }

    private var glassStroke: some View {
        Capsule()
            .stroke(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(DesignTokens.Opacity.glassStroke),
                        Color.white.opacity(0.1),
                        Color.clear
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 0.5
            )
    }
}

extension View {
    /// Applies the shared glass capsule style (background + stroke) to the view.
    func glassCapsule() -> some View { modifier(GlassCapsuleStyle()) }
}
