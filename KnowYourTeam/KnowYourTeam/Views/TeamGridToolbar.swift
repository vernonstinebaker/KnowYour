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
                .foregroundColor(filteredPeople.isEmpty ? .secondary : (isSelectionMode ? .red : .accentColor))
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
    
    var body: some View {
        HStack(spacing: 4) {
            // Main toolbar capsule with ellipsis menu and settings
            // More Options Menu - First (flipped order)
            Menu {
                Button {
                    showingTeamManagement = true
                } label: {
                    Label("Manage Teams", systemImage: "person.3.sequence")
                }
                
                Divider()
                
                Button {
                    // Sort options
                } label: {
                    Label("Sort by Name", systemImage: "textformat.abc")
                }

                Button {
                    // Filter options
                } label: {
                    Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                }
                
                Divider()
                
                Menu {
                    Button {
                        shareAllData()
                    } label: {
                        Label("Share All Data", systemImage: "square.and.arrow.up")
                    }
                    
                    if let selectedTeam = selectedTeam {
                        Button {
                            shareTeamData(selectedTeam.id)
                        } label: {
                            Label("Share \(selectedTeam.name) Team", systemImage: "person.3.sequence")
                        }
                    }
                } label: {
                    Label("Share Data", systemImage: "square.and.arrow.up")
                }
                
                Button {
                    showImportDialog()
                } label: {
                    Label("Import Data", systemImage: "square.and.arrow.down")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            
            // Settings Button - Second (flipped order)
            Button {
                showingSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        }
        .background(
            ZStack {
                // Enhanced base blur with visible material
                Capsule()
                    .fill(.thinMaterial.opacity(0.25))
                
                // Enhanced vibrancy effect for depth
                Capsule()
                    .fill(.ultraThinMaterial.opacity(0.12))
                
                // Enhanced gradient for visible glass effect
                Capsule()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.2),
                                Color.white.opacity(0.08),
                                Color.clear
                            ]),
                            center: .topLeading,
                            startRadius: 6,
                            endRadius: 35
                        )
                    )
            }
        )
        .overlay(
            Capsule()
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.3),
                            Color.white.opacity(0.1),
                            Color.clear
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.5
                )
        )
    }

}
