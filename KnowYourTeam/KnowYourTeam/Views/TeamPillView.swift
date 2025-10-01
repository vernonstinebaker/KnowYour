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
    let team: Team
    let isSelected: Bool
    let onTap: (() -> Void)?
    let onRemove: (() -> Void)?
    @State private var isPressed = false
    @State private var isHovered = false
    
    var body: some View {
        HStack(spacing: 8) {
            // Team color indicator
            Circle()
                .fill(team.color.color)
                .frame(width: 8, height: 8)
            
            // Team name
            Text(team.name)
                .font(.subheadline.weight(.medium))
                .foregroundColor(textColor)
                .lineLimit(1)
            
            // Remove button (if enabled)
            if let onRemove = onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.white.opacity(0.8))
                }
                .buttonStyle(.plain)
                .scaleEffect(isPressed ? 0.9 : 1.0)
                .animation(.spring(response: 0.2, dampingFraction: 0.8), value: isPressed)
            }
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
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .onTapGesture {
            onTap?()
        }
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
            Capsule()
                .fill(team.color.color.opacity(0.85))
                .overlay(
                    Capsule()
                        .fill(glassGradient)
                )
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
                )
                .shadow(color: team.color.color.opacity(0.3), radius: 6, x: 0, y: 2)
        } else {
            // Let system handle Liquid Glass with minimal customization
            Capsule()
                .fill(.regularMaterial)
                .overlay(
                    Capsule()
                        .fill(team.color.color.opacity(0.1))
                )
                .overlay(
                    Capsule()
                        .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                )
        }
    }
    
    private var glassGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.35),
                Color.white.opacity(0.15),
                Color.clear,
                Color.black.opacity(0.06)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

/// Simplified variant for team membership display
struct TeamMembershipPillView: View {
    let team: Team
    let onRemove: (() -> Void)?
    
    init(team: Team, onRemove: (() -> Void)? = nil) {
        self.team = team
        self.onRemove = onRemove
    }
    
    var body: some View {
        TeamPillView(
            team: team, 
            isSelected: true,
            onTap: nil,
            onRemove: onRemove
        )
    }
}

/// Simplified variant for team selection
struct TeamSelectorPillView: View {
    let team: Team
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        TeamPillView(
            team: team,
            isSelected: isSelected,
            onTap: onTap,
            onRemove: nil
        )
    }
}

/// "All Teams" pill component
struct AllTeamsPillView: View {
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                // All teams icon
                Image(systemName: "person.3.fill")
                    .font(.caption.weight(.medium))
                    .foregroundColor(textColor)
                
                // "All Teams" text
                Text("All Teams")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(textColor)
                    .lineLimit(1)
            }
            .contentShape(Rectangle())
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(backgroundView)
        }
        .buttonStyle(.plain)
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
            // Selected state with accent color and glass effect
            Capsule()
                .fill(Color.accentColor.opacity(0.85))
                .overlay(
                    Capsule()
                        .fill(glassGradient)
                )
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
                )
                .shadow(color: Color.accentColor.opacity(0.3), radius: 6, x: 0, y: 2)
        } else {
            // Let system handle Liquid Glass with minimal customization
            Capsule()
                .fill(.regularMaterial)
                .overlay(
                    Capsule()
                        .fill(Color.accentColor.opacity(0.1))
                )
                .overlay(
                    Capsule()
                        .stroke(.separator.opacity(0.3), lineWidth: 0.5)
                )
        }
    }
    
    private var glassGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.35),
                Color.white.opacity(0.15),
                Color.clear,
                Color.black.opacity(0.06)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

#Preview("Team Pills") {
    let sampleTeam = Team(name: "Engineering", color: .blue)
    
    VStack(spacing: 16) {
        // All Teams - selected
        AllTeamsPillView(isSelected: true) {
            print("All Teams selected")
        }
        
        // All Teams - unselected
        AllTeamsPillView(isSelected: false) {
            print("All Teams selected")
        }
        
        // Selected state
        TeamPillView(team: sampleTeam, isSelected: true, onTap: nil, onRemove: nil)
        
        // Unselected state
        TeamPillView(team: sampleTeam, isSelected: false, onTap: nil, onRemove: nil)
        
        // With remove button
        TeamMembershipPillView(team: sampleTeam) {
            print("Remove tapped")
        }
        
        // Selector variant
        TeamSelectorPillView(team: sampleTeam, isSelected: false) {
            print("Selected")
        }
    }
    .padding()
//    .background(.regularMaterial)
}
