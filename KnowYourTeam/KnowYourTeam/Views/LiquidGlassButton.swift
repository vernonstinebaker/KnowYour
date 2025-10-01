import SwiftUI

struct LiquidGlassButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void
    @State private var isPressed = false
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(liquidGlassBackground)
        .overlay(liquidGlassOverlay)
        .shadow(color: Color.accentColor.opacity(0.15), radius: 3, x: 0, y: 1)
        .scaleEffect(isPressed ? 0.95 : (isHovered ? 1.02 : 1.0))
        .opacity(isPressed ? 0.9 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: isPressed)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
    
    private var liquidGlassBackground: some View {
        ZStack {
            // Enhanced base material with visible opacity
            Capsule()
                .fill(.regularMaterial.opacity(0.4))
            
            // Enhanced accent color overlay
            Capsule()
                .fill(Color.accentColor.opacity(0.8))
            
            // Enhanced gradient for visible depth
            Capsule()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.25),
                            Color.white.opacity(0.1),
                            Color.clear,
                            Color.black.opacity(0.08)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
    
    private var liquidGlassOverlay: some View {
        Capsule()
            .stroke(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(0.25),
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

struct LiquidGlassMenuButton<Content: View>: View {
    let title: String
    let systemImage: String
    let content: Content
    @State private var isPressed = false
    @State private var isHovered = false
    
    init(title: String, systemImage: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.systemImage = systemImage
        self.content = content()
    }
    
    var body: some View {
        Menu {
            content
        } label: {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .menuStyle(.borderlessButton)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(liquidGlassBackground)
        .overlay(liquidGlassOverlay)
        .shadow(color: Color.accentColor.opacity(0.15), radius: 3, x: 0, y: 1)
        .scaleEffect(isPressed ? 0.95 : (isHovered ? 1.02 : 1.0))
        .opacity(isPressed ? 0.9 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: isPressed)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
    
    private var liquidGlassBackground: some View {
        ZStack {
            // Enhanced base material with visible opacity
            Capsule()
                .fill(.regularMaterial.opacity(0.4))
            
            // Enhanced accent color overlay
            Capsule()
                .fill(Color.accentColor.opacity(0.8))
            
            // Enhanced gradient for visible depth
            Capsule()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.25),
                            Color.white.opacity(0.1),
                            Color.clear,
                            Color.black.opacity(0.08)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
    
    private var liquidGlassOverlay: some View {
        Capsule()
            .stroke(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(0.25),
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