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
        HStack(spacing: 12) {
            // Settings Button - Simple Apple Mail style
            Button {
                showingSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(PlainButtonStyle())
            
            // More Options Menu - Simple style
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
            
            // Selection Toggle Button - Simplified
            if !filteredPeople.isEmpty {
                Button(isSelectionMode ? "Cancel" : "Select") {
                    if isSelectionMode {
                        isSelectionMode = false
                        selectedPeople.removeAll()
                    } else {
                        isSelectionMode = true
                    }
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelectionMode ? .red : .accentColor)
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

}