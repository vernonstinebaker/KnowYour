import KnowYourCore
import SwiftUI

/// A dedicated selection toolbar providing a stable toggle area plus contextual actions.
/// - Shows a toggle (enter/exit selection) when there are people to select
/// - Expands to reveal Add-To-Team and Delete when there are selected people
struct SelectionToolbar: View {
    @Binding var isSelectionMode: Bool
    @Binding var selectedPeople: Set<UUID>
    let filteredPeople: [Person]
    let showAddToTeamSheet: () -> Void
    let showDeleteConfirmation: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var canShowActions: Bool { isSelectionMode && !selectedPeople.isEmpty }

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.l) {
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
                        .font(DesignTokens.Typography.scaledSystem(
                            size: 16,
                            weight: .medium,
                            dynamicTypeSize: dynamicTypeSize
                        ))
                    #if os(iOS)
                        .symbolRenderingMode(.hierarchical)
                    #endif
                        .foregroundColor(filteredPeople.isEmpty ? .secondary : (isSelectionMode ? .red : .accentColor))
                        .accessibilityLabel(isSelectionMode ? "Exit selection mode" : "Enter selection mode")
                }
                #if !os(iOS)
                .frame(width: 20, height: 20, alignment: .center)
                .buttonStyle(.borderless)
                #endif
                .disabled(filteredPeople.isEmpty)
                .help(
                    filteredPeople
                        .isEmpty ? "No people to select" :
                        (isSelectionMode ? "Exit selection mode" : "Enter selection mode")
                )
            }

            // Dynamic expansion for both platforms
            if canShowActions {
                HStack(spacing: DesignTokens.Spacing.m) {
                    Button { showAddToTeamSheet() } label: {
                        Image(systemName: "person.3")
                            .font(DesignTokens.Typography.scaledSystem(
                                size: 16,
                                weight: .medium,
                                dynamicTypeSize: dynamicTypeSize
                            ))
                            .foregroundColor(.accentColor)
                            .accessibilityLabel("Add selected to team")
                    }
                    #if !os(iOS)
                    .buttonStyle(.borderless)
                    .frame(width: 20, height: 20, alignment: .center)
                    #endif

                    Button { showDeleteConfirmation() } label: {
                        Image(systemName: "trash")
                            .font(DesignTokens.Typography.scaledSystem(
                                size: 16,
                                weight: .medium,
                                dynamicTypeSize: dynamicTypeSize
                            ))
                            .foregroundColor(.red)
                            .accessibilityLabel("Delete selected people")
                    }
                    #if !os(iOS)
                    .buttonStyle(.borderless)
                    .frame(width: 20, height: 20, alignment: .center)
                    #endif
                }
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.85).combined(with: .opacity)
                        .animation(reduceMotion ? nil : DesignTokens.Animation.springBouncy),
                    removal: .opacity.animation(reduceMotion ? nil : DesignTokens.Animation.springQuick)
                ))
            }
        }
        .padding(.horizontal, 6)
    }
}
