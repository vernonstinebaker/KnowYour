import KnowYourCore
import SwiftUI

public enum SortField {
    case firstName
    case lastName
}

struct OptionsToolbar: View {
    @Binding var showingSettings: Bool
    @Binding var sortField: SortField
    @Binding var sortAscending: Bool
    @Environment(SettingsService.self) private var settingsService
    @Environment(Router.self) private var router
    let openShareExport: () -> Void
    let showImportDialog: () -> Void

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.s) {
            Menu {
                Button { router.showTeamManagement() } label: { Label("Manage Teams", systemImage: "person.3") }
                Divider()
                Picker("Sort by", selection: $sortField) {
                    Text("First Name").tag(SortField.firstName)
                    Text("Last Name").tag(SortField.lastName)
                }
                Button { sortAscending.toggle() } label: {
                    Label(sortAscending ? "Sort Z-A" : "Sort A-Z", systemImage: "arrow.up.arrow.down")
                }
                Divider()
                Button { openShareExport() } label: { Label("Share Data", systemImage: "square.and.arrow.up") }
                Button { showImportDialog() } label: { Label("Import Data", systemImage: "square.and.arrow.down") }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .menuStyle(.borderlessButton)
            .accessibilityLabel("More actions menu")
            .accessibilityIdentifier("more.actions.menu")
            #if os(iOS)
                .accessibilityAddTraits(.isButton)
            #endif

            Button {
                showingSettings = true
            } label: {
                #if os(macOS)
                    Image(systemName: "gearshape.fill")
                        .accessibilityLabel(Text("Settings"))
                #else
                    Image(systemName: "gearshape")
                        .accessibilityLabel(Text("Settings"))
                #endif
            }
            .accessibilityIdentifier("settings.button")
            #if os(iOS)
                .buttonStyle(.plain)
            #endif
            #if os(macOS)
            .buttonStyle(.borderless)
            .padding(.horizontal, 4)
            .help("Settings")
            #endif
        }
        #if os(iOS)
        .padding(.leading, DesignTokens.Spacing.s)
        #endif
    }
}
