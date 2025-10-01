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
    let onRemove: (() -> Void)?
    @State private var isPressed = false
    @State private var isHovered = false
    
    /// Initialize for a specific team
    init(team: Team, isSelected: Bool = false, onTap: (() -> Void)? = nil, onRemove: (() -> Void)? = nil) {
        self.team = team
        self.isSelected = isSelected
        self.onTap = onTap
        self.onRemove = onRemove
    }
    
    /// Initialize for "All Teams" option
    init(allTeams isSelected: Bool = false, onTap: (() -> Void)? = nil) {
        self.team = nil
        self.isSelected = isSelected
        self.onTap = onTap
        self.onRemove = nil
    }
    
    var body: some View {
        HStack(spacing: 8) {
            // Icon/indicator
            if let team = team {
                // Team color indicator
                Circle()
                    .fill(team.color.color)
                    .frame(width: 8, height: 8)
            } else {
                // All teams icon
                Image(systemName: "person.3.fill")
                    .font(.caption.weight(.medium))
                    .foregroundColor(textColor)
            }
            
            // Display name
            Text(team?.name ?? "All Teams")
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
            // Selected state with appropriate color and glass effect
            let selectedColor = team?.color.color ?? Color.accentColor
            Capsule()
                .fill(selectedColor.opacity(0.85))
                .overlay(
                    Capsule()
                        .fill(glassGradient)
                )
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
                )
                .shadow(color: selectedColor.opacity(0.3), radius: 6, x: 0, y: 2)
        } else {
            // Let system handle Liquid Glass with minimal customization
            let hintColor = team?.color.color ?? Color.accentColor
            Capsule()
                .fill(.regularMaterial)
                .overlay(
                    Capsule()
                        .fill(hintColor.opacity(0.1))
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
        TeamPillView(allTeams: true) {
            print("All Teams selected")
        }
        
        // All Teams - unselected
        TeamPillView(allTeams: false) {
            print("All Teams selected")
        }
        
        // Team selected state
        TeamPillView(team: sampleTeam, isSelected: true)
        
        // Team unselected state
        TeamPillView(team: sampleTeam, isSelected: false)
        
        // Team with remove button (membership style)
        TeamPillView(team: sampleTeam, isSelected: true, onRemove: {
            print("Remove tapped")
        })
        
        // Team selector style
        TeamPillView(team: sampleTeam, isSelected: false) {
            print("Selected")
        }
    }
}
