//
//  TeamPillView.swift
//  KnowYourTeam
//
//  Created by Assistant on 9/30/25.
//

import KnowYourCore
import SwiftUI

/// Reusable team pill component with consistent Liquid Glass styling
struct TeamPillView: View {
    let team: Team? // nil for "All Teams"
    let isSelected: Bool
    let onTap: (() -> Void)?
    let icon: String? // Optional icon override
    @State private var isHovered = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor

    /// Initialize for a specific team
    init(team: Team, isSelected: Bool = false, onTap: (() -> Void)? = nil) {
        self.team = team
        self.isSelected = isSelected
        self.onTap = onTap
        icon = nil
    }

    /// Initialize for "All Teams" option
    init(allTeams isSelected: Bool = false, onTap: (() -> Void)? = nil) {
        team = nil
        self.isSelected = isSelected
        self.onTap = onTap
        icon = "person.3.fill"
    }

    /// Initialize with custom icon
    init(team: Team?, isSelected: Bool = false, icon: String?, onTap: (() -> Void)? = nil) {
        self.team = team
        self.isSelected = isSelected
        self.onTap = onTap
        self.icon = icon
    }

    var body: some View {
        Button(action: { onTap?() }) {
            HStack(spacing: DesignTokens.Spacing.s) {
                // Optional icon
                if let iconName = icon {
                    Image(systemName: iconName)
                        .font(.caption.weight(.medium))
                        .foregroundColor(textColor)
                }

                // Active indicator dot for selected pills
                if isSelected {
                    Circle()
                        .fill(team?.color.color ?? Color.accentColor)
                        .frame(width: 6, height: 6)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
                        )
                }

                // Display name
                Text(team?.name ?? "All Teams")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(textColor)
                    .lineLimit(1)

                // Accessibility: Add checkmark for selected state when color differentiation is disabled
                if isSelected, differentiateWithoutColor {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                        .foregroundColor(textColor)
                }
            }
            .contentShape(Rectangle())
            .padding(.horizontal, DesignTokens.Layout.pillHorizontalPadding)
            .padding(.vertical, DesignTokens.Layout.pillVerticalPadding)
            .background(backgroundView)
            .scaleEffect(isHovered ? 1.02 : 1.0)
            .animation(reduceMotion ? nil : DesignTokens.Animation.springStandard, value: isHovered)
            .onHover { hovering in
                isHovered = hovering
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(team == nil ? "team.pill.all" : "team.pill")
    }

    private var textColor: Color {
        isSelected ? .white : .primary
    }

    @ViewBuilder
    private var backgroundView: some View {
        let tintColor = team?.color.color ?? Color.accentColor
        if isSelected {
            // Selected state — crisp solid team color with legible white text in both Light & Dark Mode
            Capsule()
                .fill(tintColor.gradient)
                .overlay(
                    Capsule()
                        .strokeBorder(Color.white.opacity(DesignTokens.Opacity.strokeSecondary), lineWidth: 0.75)
                )
                .shadow(color: tintColor.opacity(0.28), radius: 4, x: 0, y: 2)
        } else {
            // Unselected state — subtle frosted capsule with team-colored border/hint
            Capsule()
                .fill(.thinMaterial)
                .overlay(
                    Capsule()
                        .strokeBorder(tintColor.opacity(0.32), lineWidth: 1)
                )
        }
    }
}

#Preview("Team Pills") {
    let sampleTeam = Team(name: "Engineering", color: .blue)
    VStack {
        VStack(spacing: 16) {
            // All Teams - selected
            TeamPillView(allTeams: true) {
                print("All Teams selected")
            }

            // All Teams - unselected
            TeamPillView(allTeams: false) {
                print("All Teams selected")
            }

            // Team selected state
            TeamPillView(team: sampleTeam, isSelected: true) {
                print("Team tapped")
            }

            // Team unselected state
            TeamPillView(team: sampleTeam, isSelected: false) {
                print("Team tapped")
            }

            // Custom icon example
            TeamPillView(team: sampleTeam, isSelected: true, icon: "star.fill") {
                print("Custom icon team tapped")
            }

            // No icon example
            TeamPillView(team: sampleTeam, isSelected: false, icon: nil) {
                print("No icon team tapped")
            }
        }
    }
}
