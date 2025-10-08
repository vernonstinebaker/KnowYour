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

    #if os(macOS)
    private var actionsWidth: CGFloat { 60 } // Increased to prevent clipping: 24 + 6 + 24 + 6 padding
    @State private var revealProgress: CGFloat = 0 // 0 -> 1 controls mask width
    #endif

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
                        .font(.title2.weight(.medium))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(filteredPeople.isEmpty ? .secondary : (isSelectionMode ? .red : .accentColor))
                        .accessibilityLabel(isSelectionMode ? "Exit selection mode" : "Enter selection mode")
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(filteredPeople.isEmpty)
                .help(filteredPeople.isEmpty ? "No people to select" : (isSelectionMode ? "Exit selection mode" : "Enter selection mode"))
                .frame(width: 24, height: 24, alignment: .center) // Fixed toggle footprint (prevents shift)
            }

            #if os(macOS)
            // macOS: mask-based reveal keeps overall width stable (prevents toolbar shift)
            HStack(spacing: 6) {
                Button { showAddToTeamSheet() } label: {
                    Image(systemName: "person.3.sequence.fill")
                        .font(DesignTokens.Typography.scaledSystem(size: 15, weight: .medium, for: dynamicTypeSize))
                        .foregroundColor(.accentColor)
                        .accessibilityLabel("Add selected to team")
                        .opacity(revealProgress)
                        .offset(x: (1 - revealProgress) * -4)
                }
                .buttonStyle(PlainButtonStyle())

                Button { showDeleteConfirmation() } label: {
                    Image(systemName: "trash")
                        .font(DesignTokens.Typography.scaledSystem(size: 15, weight: .medium, for: dynamicTypeSize))
                        .foregroundColor(.red)
                        .accessibilityLabel("Delete selected people")
                        .opacity(revealProgress)
                        .offset(x: (1 - revealProgress) * 4)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .frame(width: actionsWidth, alignment: .leading)
            .mask(
                Rectangle()
                    .frame(width: actionsWidth * revealProgress)
                    .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.85), value: revealProgress)
            )
            .opacity(revealProgress > 0 ? 1 : 0)
            .allowsHitTesting(revealProgress > 0)
            .accessibilityHidden(revealProgress == 0)
            #else
            // iOS / iPadOS: natural dynamic expand/shrink (preferred previous behavior)
            if canShowActions {
                HStack(spacing: 6) {
                    Button { showAddToTeamSheet() } label: {
                        Image(systemName: "person.3.sequence.fill")
                            .font(DesignTokens.Typography.scaledSystem(size: 15, weight: .medium, for: dynamicTypeSize))
                            .foregroundColor(.accentColor)
                            .accessibilityLabel("Add selected to team")
                    }
                    .buttonStyle(PlainButtonStyle())

                    Button { showDeleteConfirmation() } label: {
                        Image(systemName: "trash")
                            .font(DesignTokens.Typography.scaledSystem(size: 15, weight: .medium, for: dynamicTypeSize))
                            .foregroundColor(.red)
                            .accessibilityLabel("Delete selected people")
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.85).combined(with: .opacity).animation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.85)),
                    removal: .opacity.animation(reduceMotion ? nil : .easeOut(duration: 0.15))
                ))
            }
            #endif
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)

        #if os(macOS)
        .onChange(of: canShowActions) { _, newValue in
            if reduceMotion {
                revealProgress = newValue ? 1 : 0
            } else {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    revealProgress = newValue ? 1 : 0
                }
            }
        }
        .onChange(of: isSelectionMode) { _, _ in
            if !canShowActions {
                if reduceMotion {
                    revealProgress = 0
                } else {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { revealProgress = 0 }
                }
            }
        }
        #endif
    }


}
