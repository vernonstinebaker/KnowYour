import SwiftUI
import KnowYourCore

struct TeamGridToolbar: View {
    @Binding var showingSettings: Bool
    @Binding var showingTeamManagement: Bool
    @Binding var sortField: SortField
    @Binding var sortAscending: Bool
    let selectedTeam: Team?
    let shareAllData: () -> Void
    let shareTeamData: (UUID) -> Void
    let showImportDialog: () -> Void
    
    var body: some View {
         HStack(spacing: 8) {
            Spacer(minLength: 4)
            // Trailing actions remain anchored (ellipsis + settings) to avoid positional shift
            HStack(spacing: 4) {
                Menu {
                    Button { showingTeamManagement = true } label: {
                        Label("Manage Teams", systemImage: "person.3.sequence")
                    }
                     Divider()
                    Button { sortAscending.toggle() } label: {
                        Label(sortAscending ? "Sort Z-A" : "Sort A-Z", systemImage: "textformat.abc")
                    }
                    Menu {
                        Button { sortField = .firstName } label: {
                            Label("Sort by First Name", systemImage: sortField == .firstName ? "checkmark" : "")
                        }
                        Button { sortField = .lastName } label: {
                            Label("Sort by Last Name", systemImage: sortField == .lastName ? "checkmark" : "")
                        }
                    } label: {
                        Label("Sort By", systemImage: "arrow.up.arrow.down")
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
        .glassCapsule()

    }
    

}
