import KnowYourCore
import SwiftUI

/// A reusable view for selecting team colors that adapts its layout based on horizontal size class.
/// Displays colors in two rows on compact devices (iPhone) and one row on regular devices (iPad/macOS).
/// Colors are evenly distributed across the available horizontal space.
public struct TeamColorSelectionView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    let selectedColor: TeamColor
    let onColorSelected: (TeamColor) -> Void

    public init(selectedColor: TeamColor, onColorSelected: @escaping (TeamColor) -> Void) {
        self.selectedColor = selectedColor
        self.onColorSelected = onColorSelected
    }

    public var body: some View {
        if horizontalSizeClass == .compact {
            // Two rows for iPhone
            VStack(spacing: DesignTokens.Spacing.m) {
                // First row: Blue, Green, Orange, Red, Purple
                evenlySpacedColorRow(colors: [
                    TeamColor.blue,
                    TeamColor.green,
                    TeamColor.orange,
                    TeamColor.red,
                    TeamColor.purple
                ])

                // Second row: Yellow, Pink, Indigo, Teal, Mint
                evenlySpacedColorRow(colors: [
                    TeamColor.yellow,
                    TeamColor.pink,
                    TeamColor.indigo,
                    TeamColor.teal,
                    TeamColor.mint
                ])
            }
            .padding(.vertical, DesignTokens.Spacing.xs)
        } else {
            // Single row for iPad/macOS
            evenlySpacedColorRow(colors: TeamColor.allCases)
                .padding(.vertical, DesignTokens.Spacing.xs)
        }
    }

    /// Creates a horizontal row of color selection views with even spacing across the full width.
    private func evenlySpacedColorRow(colors: [TeamColor]) -> some View {
        HStack(spacing: 0) {
            Spacer()
            ForEach(colors, id: \.self) { color in
                ColorSelectionView(
                    color: color,
                    isSelected: selectedColor == color
                ) {
                    onColorSelected(color)
                }
                if color != colors.last {
                    Spacer()
                }
            }
            Spacer()
        }
    }
}

// MARK: - Color Selection Component (shared)

private struct ColorSelectionView: View {
    let color: TeamColor
    let isSelected: Bool
    let onTap: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(color.color)
                        .frame(width: 30, height: 30)

                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(DesignTokens.Typography.scaledSystem(
                                size: 12,
                                weight: .bold,
                                dynamicTypeSize: dynamicTypeSize
                            ))
                            .foregroundColor(.white)
                    }
                }

                Text(color.displayName)
                    .font(.caption2)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityIdentifier("team.color.\(color.displayName.lowercased())")
    }
}

#Preview {
    VStack {
        Text("Compact (iPhone)")
            .font(.headline)
        TeamColorSelectionView(selectedColor: .blue) { _ in }
            .environment(\.horizontalSizeClass, .compact)

        Divider()

        Text("Regular (iPad/macOS)")
            .font(.headline)
        TeamColorSelectionView(selectedColor: .green) { _ in }
            .environment(\.horizontalSizeClass, .regular)
    }
    .padding()
}
