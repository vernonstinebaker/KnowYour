import SwiftUI
import KnowYourCore

// MARK: - Shared Selection Button Component
struct SelectionToggleButton: View {
    @Binding var isSelectionMode: Bool
    @Binding var selectedPeople: Set<UUID>
    let filteredPeople: [Person]
    
    var body: some View {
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
    }
}

struct TeamGridToolbar: View {
    @Binding var showingSettings: Bool
    @Binding var showingTeamManagement: Bool
    @Binding var isSelectionMode: Bool
    @Binding var selectedPeople: Set<UUID>
    
    let filteredPeople: [Person]
    let selectedTeam: Team?
    let shareAllData: () -> Void
    let shareTeamData: (UUID) -> Void
    let showImportDialog: () -> Void
    let showAddToTeamSheet: () -> Void
    let showDeleteConfirmation: () -> Void
    
    private var canPerformSelectionActions: Bool { isSelectionMode && !selectedPeople.isEmpty }
    
    var body: some View {
        HStack(spacing: 8) {
            // Leading actions (selection toggle + optional selection operations)
            HStack(spacing: 6) {
                if !filteredPeople.isEmpty {
                    SelectionToggleButton(isSelectionMode: $isSelectionMode, selectedPeople: $selectedPeople, filteredPeople: filteredPeople)
                }
                if canPerformSelectionActions {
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
            }
            .padding(.leading, 6)
            
            Spacer(minLength: 4)
            
            // Trailing actions remain anchored (ellipsis + settings) to avoid positional shift
            HStack(spacing: 4) {
                Menu {
                    Button { showingTeamManagement = true } label: {
                        Label("Manage Teams", systemImage: "person.3.sequence")
                    }
                    Divider()
                    Button { /* Sort options */ } label: {
                        Label("Sort by Name", systemImage: "textformat.abc")
                    }
                    Button { /* Filter options */ } label: {
                        Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                    }
                    Divider()
                    Menu {
                        Button { shareAllData() } label: {
                            Label("Share All Data", systemImage: "square.and.arrow.up")
                        }
                        if let selectedTeam = selectedTeam {
                            Button { shareTeamData(selectedTeam.id) } label: {
                                Label("Share \(selectedTeam.name) Team", systemImage: "person.3.sequence")
                            }
                        }
                    } label: {
                        Label("Share Data", systemImage: "square.and.arrow.up")
                    }
                    Button { showImportDialog() } label: {
                        Label("Import Data", systemImage: "square.and.arrow.down")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                        .accessibilityLabel("More actions")
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                
                Button { showingSettings = true } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Settings")
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
            }
            .padding(.trailing, 4)
        }
        .background(glassBackground)
        .overlay(glassStroke)
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: canPerformSelectionActions)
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
