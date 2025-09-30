import SwiftUI

struct LiquidGlassButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void
    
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
        .shadow(color: Color.accentColor.opacity(0.2), radius: 4, x: 0, y: 2)
    }
    
    private var liquidGlassBackground: some View {
        ZStack {
            Capsule()
                .fill(.regularMaterial)
            Capsule()
                .fill(Color.accentColor.opacity(0.8))
            Capsule()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.2),
                            Color.clear,
                            Color.black.opacity(0.08)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }
    
    private var liquidGlassOverlay: some View {
        Capsule()
            .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
    }
}

struct LiquidGlassMenuButton<Content: View>: View {
    let title: String
    let systemImage: String
    let content: Content
    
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
        .shadow(color: Color.accentColor.opacity(0.2), radius: 4, x: 0, y: 2)
    }
    
    private var liquidGlassBackground: some View {
        ZStack {
            Capsule()
                .fill(.regularMaterial)
            Capsule()
                .fill(Color.accentColor.opacity(0.8))
            Capsule()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.2),
                            Color.clear,
                            Color.black.opacity(0.08)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }
    
    private var liquidGlassOverlay: some View {
        Capsule()
            .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
    }
}