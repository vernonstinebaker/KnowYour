//
//  TeamPillView.swift
//  KnowYourTeam
//
//  Created by Assistant on 9/30/25.
//

import SwiftUI
import KnowYourCore

/// Reusable team pill component with consistent Liquid Glass styling
struct TeamPillView: View {
    let team: Team?  // nil for "All Teams"
    let isSelected: Bool
    let onTap: (() -> Void)?
    let icon: String?  // Optional icon override
    @State private var isPressed = false
    @State private var isHovered = false
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    
    /// Initialize for a specific team
    init(team: Team, isSelected: Bool = false, onTap: (() -> Void)? = nil) {
        self.team = team
        self.isSelected = isSelected
        self.onTap = onTap
        self.icon = nil
    }
    
    /// Initialize for "All Teams" option
    init(allTeams isSelected: Bool = false, onTap: (() -> Void)? = nil) {
        self.team = nil
        self.isSelected = isSelected
        self.onTap = onTap
        self.icon = "person.3.fill"
    }
    
    /// Initialize with custom icon
    init(team: Team?, isSelected: Bool = false, icon: String?, onTap: (() -> Void)? = nil) {
        self.team = team
        self.isSelected = isSelected
        self.onTap = onTap
        self.icon = icon
    }
    
    var body: some View {
        HStack(spacing: 8) {
            // Optional icon
            if let iconName = icon {
                Image(systemName: iconName)
                    .font(.caption.weight(.medium))
                    .foregroundColor(textColor)
            }
            
            // Display name
            Text(team?.name ?? "All Teams")
                .font(.subheadline.weight(.medium))
                .foregroundColor(textColor)
                .lineLimit(1)
            
            // Accessibility: Add checkmark for selected state when color differentiation is disabled
            if isSelected && differentiateWithoutColor {
                Image(systemName: "checkmark")
                    .font(.caption.weight(.bold))
                    .foregroundColor(textColor)
            }
        }
        .contentShape(Rectangle())
        .padding(.horizontal, DesignTokens.Layout.pillHorizontalPadding)
        .padding(.vertical, DesignTokens.Layout.pillVerticalPadding)
        .background(backgroundView)
        .scaleEffect(isPressed ? 0.95 : (isHovered ? 1.02 : 1.0))
        .opacity(isPressed ? 0.9 : 1.0)
        .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.75), value: isPressed)
        .animation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .onTapGesture {
            onTap?()
        }
        .onLongPressGesture(minimumDuration: 0, maximumDistance: 50, pressing: { pressing in
            if isPressed != pressing {
                isPressed = pressing
            }
        }, perform: {})
    }
    
    private var textColor: Color {
        if isSelected {
            return .white
        } else {
            #if os(iOS)
            return .primary
            #else
            return .white.opacity(0.9)
            #endif
        }
    }
    
    @ViewBuilder
    private var backgroundView: some View {
        if isSelected {
            // Selected state with team color and glass effect
            let selectedColor = team?.color.color ?? Color.accentColor
            Capsule()
                .fill(selectedColor.opacity(DesignTokens.Opacity.pillSelectedBase))
                .overlay(
                    Capsule()
                        .fill(DesignTokens.Gradients.pillSelectedGlass)
                        .opacity(DesignTokens.Opacity.pillSelectedGlassOverlay)
                )
                .overlay(
                    Capsule()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(DesignTokens.Stroke.standardStrokeOpacity),
                                    Color.white.opacity(0.15)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.8
                        )
                )
                .shadow(color: selectedColor.opacity(0.30), radius: 5, x: 0, y: 2)
        } else {
            // Unselected state with subtle team color hint
            let hintColor = team?.color.color ?? Color.accentColor
            Capsule()
                .fill(.regularMaterial)
                .overlay(
                    Capsule()
                        #if os(macOS)
                        .fill(hintColor.opacity(DesignTokens.Opacity.pillUnselectedTintMac))  // Stronger tint for macOS readability
                        #else
                        .fill(hintColor.opacity(DesignTokens.Opacity.pillUnselectedTintIOS))  // Slightly stronger iOS tint
                        #endif
                )
                .overlay(
                    Capsule()
                        .stroke(
                            DesignTokens.Gradients.pillUnselectedStroke.opacity(DesignTokens.Opacity.pillUnselectedMaterial),
                            lineWidth: 0.7
                        )
                )
        }
    }
    
    private var glassGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.4),  // Maximum glass highlight
                Color.white.opacity(0.2),
                Color.clear,
                Color.black.opacity(0.1)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}



#Preview("Team Pills") {
    let sampleTeam = Team(name: "Engineering", color: .blue)
    VStack() {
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
