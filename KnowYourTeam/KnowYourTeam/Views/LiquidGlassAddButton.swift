import SwiftUI
import KnowYourCore

/// A view that renders a circular "Liquid Glass" add button.
/// It uses an ultra-thin material to create a translucent, modern effect.
struct LiquidGlassAddButton: View {
    var body: some View {
        Image(systemName: "plus")
            .font(.title3.weight(.medium))
            .foregroundStyle(.primary)
            .frame(width: 40, height: 40)
            .background(
                Circle()
                    .fill(.ultraThinMaterial)
            )
            .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
    }
}
