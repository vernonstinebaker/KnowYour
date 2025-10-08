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
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var canShowActions: Bool { isSelectionMode && !selectedPeople.isEmpty }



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
                        .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, for: dynamicTypeSize))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(filteredPeople.isEmpty ? .secondary : (isSelectionMode ? .red : .accentColor))
                        .accessibilityLabel(isSelectionMode ? "Exit selection mode" : "Enter selection mode")
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(filteredPeople.isEmpty)
                .help(filteredPeople.isEmpty ? "No people to select" : (isSelectionMode ? "Exit selection mode" : "Enter selection mode"))
                 .frame(width: 24, height: 24, alignment: .center) // Fixed toggle footprint (prevents shift)
            }


            // Dynamic expansion for both platforms
            if canShowActions {
                HStack(spacing: 6) {
                    Button { showAddToTeamSheet() } label: {
                        Image(systemName: "person.3.sequence.fill")
                            .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, for: dynamicTypeSize))
                            .foregroundColor(.accentColor)
                            .accessibilityLabel("Add selected to team")
                    }
                    .buttonStyle(PlainButtonStyle())
                    .frame(width: 24, height: 24, alignment: .center) // Fixed size to match select button

                    Button { showDeleteConfirmation() } label: {
                        Image(systemName: "trash")
                            .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, for: dynamicTypeSize))
                            .foregroundColor(.red)
                            .accessibilityLabel("Delete selected people")
                    }
                    .buttonStyle(PlainButtonStyle())
                    .frame(width: 24, height: 24, alignment: .center) // Fixed size to match select button
                }
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.85).combined(with: .opacity).animation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.85)),
                    removal: .opacity.animation(reduceMotion ? nil : .easeOut(duration: 0.15))
                ))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)


    }


}
