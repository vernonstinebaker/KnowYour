import SwiftUI
import KnowYourCore
import SwiftData

#if os(iOS)
private struct AXAnchor: UIViewRepresentable {
    let id: String
    func makeUIView(context: Context) -> UIView {
        let v = UIView(frame: .zero)
        v.isAccessibilityElement = true
        v.accessibilityIdentifier = id
        v.isHidden = true
        v.alpha = 0.01
        return v
    }
    func updateUIView(_ uiView: UIView, context: Context) { uiView.accessibilityIdentifier = id }
}
#endif

/// Lightweight scaffold for upcoming share flow redesign.
/// Displays selectable scope and integrity metadata before generating share content.
struct ShareExportView: View {
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var settingsService: SettingsService
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    enum Scope: Hashable, Identifiable { case all; case team(Team)
        var id: String { switch self { case .all: return "all"; case .team(let t): return t.id.uuidString } }
        var label: String { switch self { case .all: return "All Data"; case .team(let t): return t.name } }
    }
    
    @State private var selectedScope: Scope = .all
    @State private var isBuilding = false
    @State private var export: TeamDataExport?
    @State private var errorMessage: String?
    @State private var shareContent: ShareContent?
    @State private var showingShareSheet = false
    @State private var includeSettings = true
    @State private var prettyPrint = true
    
    init(initialScope: Scope = .all) {
        _selectedScope = State(initialValue: initialScope)
    }
    
    private var dataExportService: DataExportService {
        DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
    }
    
    private var scopes: [Scope] { [.all] + teamService.teams.map { .team($0) } }
    
    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Export Data")
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismissIfPresented() } } }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let shareContent = shareContent {
#if os(iOS)
                IOSShareView(shareContent: shareContent)
#else
                MacShareView(shareContent: shareContent)
#endif
            }
        }
        .task(id: selectedScope.id) { await buildExport() }
        .onChange(of: includeSettings) { _, _ in Task { await buildExport(force: true) } }
    }
    
    @ViewBuilder private var content: some View {
        VStack(alignment: .leading, spacing: 24) {
            scopePicker
            settingsSection
            if isBuilding { ProgressView().progressViewStyle(.linear) }
            integritySection
            Spacer()
            actionButtons
        }
        .padding(24)
        .background(Color.clear)
        .animation(reduceMotion ? nil : .default, value: export?.peopleCount)
        .alert("Export Error", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: { Text(errorMessage ?? "Unknown error") }
    }
    
    private var scopePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Scope").font(.headline).textCase(.none)
            Picker("Scope", selection: $selectedScope) {
                ForEach(scopes) { scope in
                    Text(scope.label).tag(scope)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("share.export.scope.picker")
#if os(iOS)
            // Anchor to ensure identifier is visible in UIKit hierarchy for snapshots
            AXAnchor(id: "share.export.scope.picker")
#endif
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("share.export.scope.section")
#if os(iOS)
        // Section anchor for snapshot stability
        .background(AXAnchor(id: "share.export.scope.section"))
#endif
    }
    
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Settings").font(.headline).textCase(.none)
            Toggle("Include App Settings", isOn: $includeSettings)
                .accessibilityIdentifier("share.export.settings.includeSettings")
            Toggle("Pretty Print JSON", isOn: $prettyPrint)
                .accessibilityIdentifier("share.export.settings.prettyPrint")
#if os(iOS)
            AXAnchor(id: "share.export.settings.includeSettings")
            AXAnchor(id: "share.export.settings.prettyPrint")
#endif
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("share.export.settings.section")
#if os(iOS)
        .background(AXAnchor(id: "share.export.settings.section"))
#endif
    }
    
    @ViewBuilder private var integritySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let export = export {
                Text("Integrity").font(.headline).textCase(.none)
                HStack(spacing: 16) {
                    statBlock(label: "People", value: export.peopleCount, id: "people")
                    statBlock(label: "Teams", value: export.teamsCount, id: "teams")
                    if let checksum = export.checksum {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Checksum").font(.caption)
                            Text(String(checksum.prefix(12)) + "…")
                                .font(.footnote.monospaced())
                                .accessibilityIdentifier("share.export.integrity.checksum")
                        }
                    }
                }
                if !export.validateIntegrity() {
                    Text("Integrity validation failed")
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            } else if !isBuilding {
                Text("No export built").font(.footnote).foregroundStyle(.secondary)
            } else {
                // Building state: keep section present but empty for snapshot anchor
                EmptyView()
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("share.export.integrity.section")
#if os(iOS)
        .background(AXAnchor(id: "share.export.integrity.section"))
#endif
    }
    
    private func statBlock(label: String, value: Int?, id: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption)
            Text("\(value ?? 0)").font(.title3.weight(.semibold))
        }
        .accessibilityIdentifier("share.export.integrity.\(id)")
    }
    
    private var actionButtons: some View {
        HStack {
            Button("Rebuild") { Task { await buildExport(force: true) } }
                .disabled(isBuilding)
            Spacer()
            Button("Share") { share() }
                .disabled(export == nil || isBuilding)
                .accessibilityIdentifier("share.export.share.button")
#if os(iOS)
            AXAnchor(id: "share.export.share.button")
#endif
        }
    }
    
    private func buildExport(force: Bool = false) async {
        if export != nil && !force { return }
        isBuilding = true
        defer { isBuilding = false }
        do {
            let options: DataExportService.ExportOptions
            switch selectedScope {
            case .all: options = .init(scope: .all, includeSettings: includeSettings, prettyPrint: prettyPrint)
            case .team(let t): options = .init(scope: .team(t.id), includeSettings: includeSettings, prettyPrint: prettyPrint)
            }
            let built = try await dataExportService.buildExport(options: options)
            export = built
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func share() {
        guard let export else { return }
        do {
            let content = try dataExportService.createShareContent(export: export, prettyPrinted: prettyPrint)
            shareContent = content
            showingShareSheet = true
        } catch { errorMessage = error.localizedDescription }
    }
    
    private func dismissIfPresented() {
#if os(iOS)
        // Dismiss logic will be handled by parent sheet; left intentionally blank
#else
        // macOS dismissal controlled by parent
#endif
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Person.self, Team.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self, Activity.self, AppSettings.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let persistence = SwiftDataPersistenceService(container: container)
    let personService = PersonService(persistenceService: persistence)
    let teamService = TeamService(container: container)
    let settingsService = SettingsService(persistenceService: persistence)
    ShareExportView()
        .environmentObject(personService)
        .environmentObject(teamService)
        .environmentObject(settingsService)
}

