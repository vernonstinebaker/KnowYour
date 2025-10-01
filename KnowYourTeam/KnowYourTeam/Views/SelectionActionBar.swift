import SwiftUI
import KnowYourCore

/// A dedicated selection action bar providing a stable toggle area plus contextual actions.
/// - Shows a toggle (enter/exit selection) when there are people to select
/// - Expands to reveal Add-To-Team and Delete when there are selected people
struct SelectionActionBar: View {
    @Binding var isSelectionMode: Bool
    @Binding var selectedPeople: Set<UUID>
    let filteredPeople: [Person]
    let showAddToTeamSheet: () -> Void
    let showDeleteConfirmation: () -> Void

    private var canShowActions: Bool { isSelectionMode && !selectedPeople.isEmpty }

    private var actionsWidth: CGFloat { 54 } // 24 + 6 + 24 reserved space for two action icons

    var body: some View {
        HStack(spacing: 6) {
            if !filteredPeople.isEmpty {
                Button {
                    if isSelectionMode {
                        isSelectionMode = false
                        selectedPeople.removeAll()
                    } else {
                        isSelectionMode = true
                    }
                } label: {
                    Image(systemName: isSelectionMode ? "xmark.circle" : "checkmark.circle")
                        .font(.system(size: 16, weight: .medium))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(filteredPeople.isEmpty ? .secondary : (isSelectionMode ? .red : .accentColor))
                        .accessibilityLabel(isSelectionMode ? "Exit selection mode" : "Enter selection mode")
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(filteredPeople.isEmpty)
                .help(filteredPeople.isEmpty ? "No people to select" : (isSelectionMode ? "Exit selection mode" : "Enter selection mode"))
                .frame(width: 24, height: 24, alignment: .center) // Fixed toggle footprint (prevents shift)
            }

            // Reserve constant width for the action buttons to prevent trailing toolbar shift
            HStack(spacing: 6) {
                Button { showAddToTeamSheet() } label: {
                    Image(systemName: "person.3.sequence.fill")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.accentColor)
                        .accessibilityLabel("Add selected to team")
                }
                .buttonStyle(PlainButtonStyle())

                Button { showDeleteConfirmation() } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.red)
                        .accessibilityLabel("Delete selected people")
                }
                .buttonStyle(PlainButtonStyle())
            }
            .frame(width: actionsWidth)
            .opacity(canShowActions ? 1 : 0)
            .allowsHitTesting(canShowActions)
            .accessibilityHidden(!canShowActions)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(glassBackground)
        .overlay(glassStroke)
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: canShowActions)
        .animation(.easeInOut(duration: 0.15), value: isSelectionMode)
    }

    private var glassBackground: some View {
        ZStack {
            Capsule().fill(.thinMaterial.opacity(DesignTokens.Opacity.toolbarUltraThin))
            Capsule().fill(.ultraThinMaterial.opacity(DesignTokens.Opacity.backgroundUltraThin))
            Capsule().fill(DesignTokens.Gradients.toolbarRadial)
        }
    }

    private var glassStroke: some View {
        Capsule()
            .stroke(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(DesignTokens.Opacity.glassStroke),
                        Color.white.opacity(0.1),
                        Color.clear
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 0.5
            )
    }
}
