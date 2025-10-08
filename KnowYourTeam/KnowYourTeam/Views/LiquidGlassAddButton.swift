import SwiftUI
import KnowYourCore

struct GlassAddButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(reduceMotion ? nil : .spring(response: 0.2, dampingFraction: 0.8), value: configuration.isPressed)
            .background(glassBackground)
            .overlay(glassOverlay)
    }

    private var glassBackground: some View {
        ZStack {
                    Circle()
                        .fill(.regularMaterial)
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.3),
                            Color.clear,
                            Color.black.opacity(0.15)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }

    private var glassOverlay: some View {
        Circle()
            .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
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
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .accessibilityLabel("Add")
        .accessibilityHint("Double tap to add a new item")
        .accessibilityIdentifier("add.button")
    }
}
