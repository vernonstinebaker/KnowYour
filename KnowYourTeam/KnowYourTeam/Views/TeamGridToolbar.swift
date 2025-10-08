import SwiftUI
import KnowYourCore

struct TeamGridToolbar: View {
    @Binding var showingSettings: Bool
    @Binding var showingTeamManagement: Bool
    @Binding var sortField: SortField
    @Binding var sortAscending: Bool
    @EnvironmentObject private var settingsService: SettingsService
    let selectedTeam: Team?
    let openShareExport: () -> Void
    let showImportDialog: () -> Void
    
    var body: some View {
         HStack(spacing: 8) {
//            Spacer(minLength: 4)
            // Trailing actions remain anchored (ellipsis + settings) to avoid positional shift
//             HStack(spacing: 8) {
              HStack(spacing: 0) {
                  Menu {
                      Button { showingTeamManagement = true } label: {
                          Label("Manage Teams", systemImage: "person.3.sequence")
                      }

                      Divider()
                      Button { sortField = .firstName } label: {
                          Label("Sort by First Name", systemImage: sortField == .firstName ? "checkmark" : "")
                      }
                      Button { sortField = .lastName } label: {
                          Label("Sort by Last Name", systemImage: sortField == .lastName ? "checkmark" : "")
                      }
                      Button { sortAscending.toggle() } label: {
                          Label(sortAscending ? "Sort Z-A" : "Sort A-Z", systemImage: "arrow.up.arrow.down")
                      }

                       Divider()
                       Button { openShareExport() } label: {
                           Label("Share Data", systemImage: "square.and.arrow.up")
                       }
                       Button { showImportDialog() } label: {
                           Label("Import Data", systemImage: "square.and.arrow.down")
                       }
                  } label: {
                      Image(systemName: "ellipsis.circle")
                          .accessibilityLabel("More")
                  }
                  .menuStyle(.borderlessButton)
                  .padding(.horizontal, 4)

                  Button {
                      showingSettings = true
                  } label: {
                      Image(systemName: "gearshape.fill")
                          .accessibilityLabel("Settings")
                  }
                   .buttonStyle(.plain)
                  .padding(.horizontal, 4)
               }
               .padding(.horizontal, 8)
//            .padding(.trailing, 4)
          }

    }
    

}
