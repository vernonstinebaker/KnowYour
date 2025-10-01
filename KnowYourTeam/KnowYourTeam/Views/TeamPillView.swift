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
        }
        .contentShape(Rectangle())
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(backgroundView)
        .scaleEffect(isPressed ? 0.95 : (isHovered ? 1.02 : 1.0))
        .opacity(isPressed ? 0.9 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: isPressed)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in 
                    if !isPressed {
                        isPressed = true
                    }
                }
                .onEnded { _ in 
                    isPressed = false
                    onTap?()  // Call onTap when drag ends
                }
        )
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
                .fill(selectedColor.opacity(0.98))  // Maximum visibility while maintaining glass effect
                .overlay(
                    Capsule()
                        .fill(glassGradient)
                )
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.4), lineWidth: 0.7)  // Stronger stroke for better definition
                )
                .shadow(color: selectedColor.opacity(0.25), radius: 4, x: 0, y: 1)  // Softer shadow
        } else {
            // Unselected state with subtle team color hint
            let hintColor = team?.color.color ?? Color.accentColor
            Capsule()
                .fill(.regularMaterial)
                .overlay(
                    Capsule()
                        #if os(macOS)
                        .fill(hintColor.opacity(0.35))  // Much stronger hint for macOS visibility
                        #else
                        .fill(hintColor.opacity(0.18))  // Keep iOS as is
                        #endif
                )
                .overlay(
                    Capsule()
                        .stroke(.separator.opacity(0.4), lineWidth: 0.6)  // Stronger unselected stroke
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
