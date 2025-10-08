import SwiftUI
import KnowYourCore

struct GlassAddButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
             .opacity(configuration.isPressed ? DesignTokens.Opacity.buttonPressed : 1.0)
            .animation(reduceMotion ? nil : .spring(response: 0.2, dampingFraction: 0.8), value: configuration.isPressed)
            .background(
                ZStack {
                    // Use a more translucent material for the floating button
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Circle().fill(Color.accentColor.opacity(DesignTokens.Opacity.colorTintSubtle))
                        )
                    
                    // Enhanced gradient overlay for depth
                    Circle()
                        .fill(DesignTokens.Gradients.addButtonGlass)
                }
            )
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
            )
    }
}

struct LiquidGlassAddButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title3.weight(.medium))
                .foregroundStyle(.primary)
                .frame(width: 20, height: 20)
        }
        .buttonStyle(GlassAddButtonStyle())
        .frame(width: 56, height: 56)
        .clipShape(Circle())
         .shadow(color: .black.opacity(DesignTokens.Opacity.shadowBase), radius: 8, x: 0, y: 4)
        .accessibilityLabel("Add")
        .accessibilityHint("Double tap to add a new item")
        .accessibilityIdentifier("add.button")
    }
}
