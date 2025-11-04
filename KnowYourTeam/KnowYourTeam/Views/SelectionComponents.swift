import SwiftUI
import KnowYourCore
import os.log

// MARK: - Selection Management Component

struct SelectionManager {
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "SelectionManager")
    private let personService: PersonService
    private let teamService: TeamService
    
    init(personService: PersonService, teamService: TeamService) {
        self.personService = personService
        self.teamService = teamService
    }
    
    func assignSelectedPeopleToTeam(_ selectedPeople: Set<UUID>, teamId: UUID) async {
        logger.info("Assigning \(selectedPeople.count) people to team \(teamId)")
        do {
            try teamService.assignMembersToTeam(personIds: Array(selectedPeople), teamId: teamId)
        } catch {
            logger.error("Failed to assign people to team: \(error)")
            // TODO: Show user error feedback
        }
    }
    
    func deleteSelectedPeople(_ selectedPeople: Set<UUID>) async {
        logger.info("Deleting \(selectedPeople.count) selected people")
        
        let peopleToDelete = personService.people.filter { selectedPeople.contains($0.id) }
        
        for person in peopleToDelete {
            try? await personService.deletePerson(withId: person.id)
        }
    }
}

// MARK: - Selection Action Buttons

struct SelectionActionButtons: View {
    @Binding var selectedPeople: Set<UUID>
    @Binding var showingAddToTeamSheet: Bool
    @Binding var showingDeleteConfirmation: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            SelectionActionButton(
                title: "Add to Team",
                systemImage: "person.3.sequence.fill",
                color: .accentColor,
                action: { showingAddToTeamSheet = true }
            )
            
            SelectionActionButton(
                title: "Delete",
                systemImage: "trash",
                color: .red,
                action: { showingDeleteConfirmation = true }
            )
        }
    }
}

struct SelectionActionButton: View {
    let title: String
    let systemImage: String
    let color: Color
    let action: () -> Void
    @State private var isPressed = false
    @State private var isHovered = false
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(DesignTokens.Typography.scaledSystem(size: 18, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                    .foregroundColor(color)
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal, DesignTokens.Spacing.m)
        .padding(.vertical, DesignTokens.Spacing.s)
        .background(selectionButtonBackground)
        .overlay(selectionButtonOverlay(color: color))
         .shadow(color: .black.opacity(DesignTokens.Opacity.shadowSubtle), radius: 2, x: 0, y: 1)
        .scaleEffect(isPressed ? 0.95 : (isHovered ? 1.02 : 1.0))
         .opacity(isPressed ? DesignTokens.Opacity.buttonPressed : 1.0)
        .animation(reduceMotion ? nil : DesignTokens.Animation.springQuick, value: isPressed)
        .animation(reduceMotion ? nil : DesignTokens.Animation.springStandard, value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
    
    private var selectionButtonBackground: some View {
        ZStack {
            // Base material with Apple Photos-level opacity
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                .fill(.thinMaterial)
            
            // Sophisticated gradient overlay with 4-color stops
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                .fill(
                     LinearGradient(
                         gradient: Gradient(colors: [
                             Color.white.opacity(DesignTokens.Opacity.gradientHighlightTop),
                              Color.white.opacity(DesignTokens.Opacity.gradientHighlightBottom),
                             Color.clear,
                             Color.black.opacity(DesignTokens.Opacity.gradientShadow)
                         ]),
                         startPoint: .topLeading,
                         endPoint: .bottomTrailing
                     )
                )
            
            // Subtle color tint based on button type
             RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                 .fill(color.opacity(DesignTokens.Opacity.colorTintSubtle))
        }
    }
    
    private func selectionButtonOverlay(color: Color) -> some View {
        ZStack {
            // Primary stroke with refined opacity
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                .stroke(color.opacity(DesignTokens.Opacity.strokePrimary), lineWidth: 0.5)
            
            // Inner highlight for depth
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                .stroke(Color.white.opacity(DesignTokens.Opacity.strokeSecondary), lineWidth: 0.25)
                .padding(0.5)
        }
    }
}
