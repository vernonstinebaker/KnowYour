import SwiftUI
import KnowYourCore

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
        HStack(spacing: 16) {
            // Settings Button
            LiquidGlassButton(
                title: "Settings",
                systemImage: "gearshape.fill"
            ) {
                showingSettings = true
            }
            
            // More Options Menu
            LiquidGlassMenuButton(
                title: "More",
                systemImage: "ellipsis.circle"
            ) {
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
            }
            
            // Selection Toggle Button
            if !filteredPeople.isEmpty {
                selectionToggleButton
            }
        }
    }
    
    @ViewBuilder
    private var selectionToggleButton: some View {
        Button(isSelectionMode ? "Cancel" : "Select") {
            if isSelectionMode {
                isSelectionMode = false
                selectedPeople.removeAll()
            } else {
                isSelectionMode = true
            }
        }
        .font(.system(size: 14, weight: .medium))
        .foregroundColor(isSelectionMode ? .red : .white)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            ZStack {
                Capsule()
                    .fill(.regularMaterial)
                Capsule()
                    .fill((isSelectionMode ? Color.red : Color.accentColor).opacity(0.8))
                Capsule()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.2),
                                Color.clear,
                                Color.black.opacity(0.08)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
        )
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
        )
        .shadow(color: (isSelectionMode ? Color.red : Color.accentColor).opacity(0.2), radius: 4, x: 0, y: 2)
    }
}