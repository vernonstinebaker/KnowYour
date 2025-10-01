import SwiftUI

/// Reusable liquid glass sheet background matching TeamManagementSheet aesthetics.
struct LiquidGlassSheetBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.12),
                    Color(red: 0.08, green: 0.12, blue: 0.20),
                    Color(red: 0.12, green: 0.08, blue: 0.25),
                    Color(red: 0.06, green: 0.08, blue: 0.15)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            RadialGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.08),
                    Color.cyan.opacity(0.06),
                    Color.clear
                ]),
                center: .topTrailing,
                startRadius: 100,
                endRadius: 400
            )
            .ignoresSafeArea()

            Rectangle()
                .fill(.ultraThinMaterial.opacity(0.3))
                .ignoresSafeArea()
        }
    }
}

extension View {
    /// Applies the liquid glass sheet background behind the view hierarchy.
    func liquidGlassSheetBackground() -> some View {
        background(LiquidGlassSheetBackground())
    }
}
