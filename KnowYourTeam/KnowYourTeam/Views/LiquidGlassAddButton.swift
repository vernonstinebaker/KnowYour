import SwiftUI

struct LiquidGlassAddButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title3.weight(.medium))
                .foregroundStyle(.primary)
                .frame(width: 20, height: 20)
        }
        .buttonStyle(.glass)
        .frame(width: 56, height: 56)
        .clipShape(Circle())
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .animation(.easeInOut(duration: 0.2), value: action)
    }
}

extension ButtonStyle where Self == GlassButtonStyle {
    static var glass: GlassButtonStyle { GlassButtonStyle() }
}

struct GlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(glassBackground)
            .overlay(glassOverlay)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
    
    private var glassBackground: some View {
        ZStack {
            // Base ultra-translucent material
            Circle()
                .fill(.ultraThinMaterial)
            
            // Subtle accent tint
            Circle()
                .fill(Color.accentColor.opacity(0.15))
            
            // Glass depth effect
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.2),
                            Color.white.opacity(0.1),
                            Color.clear,
                            Color.black.opacity(0.05)
                        ]),
                        center: .topLeading,
                        startRadius: 15,
                        endRadius: 35
                    )
                )
        }
    }
    
    private var glassOverlay: some View {
        Circle()
            .stroke(.white.opacity(0.3), lineWidth: 1)
    }
}
