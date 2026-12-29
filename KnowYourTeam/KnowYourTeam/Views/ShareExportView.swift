import KnowYourCore
import SwiftData
import SwiftUI

typealias ExportScope = DataExportService.ExportScope
typealias ExportResult = TeamDataExport

/// Lightweight scaffold for upcoming share flow redesign.
/// Displays selectable scope and integrity metadata before generating share content.
struct ShareExportView: View {
    @State private var selectedScope: ExportScope = .all
    @State private var includeSettings = false
    @State private var prettyPrint = false
    @State private var export: TeamDataExport?
    @State private var isBuilding = false
    @State private var errorMessage: String?
    @State private var shareContent: ShareContent?

    @Environment(\.accessibilityReduceMotion) var reduceMotion: Bool

    let onDismiss: () -> Void

    let personService: PersonService
    let teamService: TeamService
    let settingsService: SettingsService

    init(
        personService: PersonService,
        teamService: TeamService,
        settingsService: SettingsService,
        onDismiss: @escaping () -> Void = {},
        initialScope: ExportScope = .all,
        preloadedExport: TeamDataExport? = nil
    ) {
        self.personService = personService
        self.teamService = teamService
        self.settingsService = settingsService
        self.onDismiss = onDismiss
        _selectedScope = State(initialValue: initialScope)
        if let preloadedExport {
            _export = State(initialValue: preloadedExport)
        }
    }

    private var dataExportService: DataExportService {
        DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
    }

    private var mainView: some View {
        #if os(iOS)
            NavigationStack {
                ScrollView {
                    content
                }
                .navigationTitle("Share Export")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") {
                            onDismiss()
                        }
                    }
                }
            }
        #else
            NavigationStack {
                ZStack {
                    LiquidGlassSheetBackground()

                    Form {
                        Section {
                            scopePills
                        } header: {
                            Text("Scope")
                        }

                        Section {
                            settingsSection
                        } header: {
                            Text("Settings")
                        }

                        Section {
                            integritySection
                        } header: {
                            Text("Integrity")
                        }
                    }
                    .formStyle(.grouped)
                    .scrollContentBackground(.hidden)
                }
                .navigationTitle("Share Export")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Done") {
                            onDismiss()
                        }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        if let shareContent, let url = shareContent.fileURL {
                            ShareLink(
                                item: url,
                                subject: Text("KnowYourTeam Data Export"),
                                message: Text(shareContent.text),
                                preview: SharePreview("KnowYourTeam Export", icon: Image(systemName: "doc.text"))
                            ) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                            .disabled(export == nil || isBuilding)
                            .accessibilityIdentifier("share.export.share.button")
                        } else if export != nil, !isBuilding {
                            Button("Share") { Task { await share() } }
                                .accessibilityIdentifier("share.export.share.button")
                        } else {
                            Button("Share") {}
                                .disabled(true)
                                .accessibilityIdentifier("share.export.share.button")
                        }
                    }
                }
            }
            .frame(minWidth: 480, minHeight: 580)
        #endif
    }

    var body: some View {
        mainView
            .accessibilityIdentifier("share.export.root")
        #if os(iOS)
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        #endif
            .task(id: selectedScope) { await buildExport(force: true) }
            .onChange(of: includeSettings) { _, _ in Task { await buildExport(force: true) } }
            .onChange(of: prettyPrint) { _, _ in Task { await buildExport(force: true) } }
            .alert(
                "Export Error",
                isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
            ) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: { Text(errorMessage ?? "Unknown error") }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
            scopePills
            settingsSection
            integritySection
            Spacer()
            shareButton
        }
        .padding(DesignTokens.Spacing.l)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.ultraThinMaterial)
        .animation(reduceMotion ? nil : .default, value: export?.peopleCount)
    }

    private var scopePills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.s) {
                TeamPillView(allTeams: selectedScope == .all) {
                    selectedScope = .all
                }
                .accessibilityIdentifier("share.export.scope.all")
                ForEach(teamService.teams) { team in
                    TeamPillView(team: team, isSelected: selectedScope == .team(team.id)) {
                        selectedScope = .team(team.id)
                    }
                    .accessibilityIdentifier("share.export.scope.team")
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.xs)
        }
        .accessibilityIdentifier("share.export.scope.pills")
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle("Include App Settings", isOn: $includeSettings)
                .accessibilityIdentifier("share.export.settings.include")
                .accessibilityLabel("Include App Settings")
            Toggle("Pretty Print JSON", isOn: $prettyPrint)
                .accessibilityIdentifier("share.export.settings.pretty")
                .accessibilityLabel("Pretty Print JSON")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("share.export.settings.section")
    }

    private var integritySection: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let export {
                HStack(spacing: 16) {
                    statBlock(label: "People", value: export.peopleCount, id: "people")
                    statBlock(label: "Teams", value: export.teamsCount, id: "teams")
                }
                if !export.validateIntegrity() {
                    Text("Integrity validation failed")
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            } else if isBuilding {
                ProgressView("Building export...")
            } else {
                Text("No export built")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("share.export.integrity.section")
    }

    private func statBlock(label: String, value: Int?, id: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .accessibilityIdentifier("share.export.integrity.\(id)")
            Text("\(value ?? 0)")
                .font(.title3.weight(.semibold))
                .accessibilityIdentifier("share.export.integrity.\(id).count")
        }
    }

    private var shareButton: some View {
        HStack {
            Spacer()
            if let shareContent {
                if let url = shareContent.fileURL {
                    ShareLink(
                        item: url,
                        subject: Text("KnowYourTeam Data Export"),
                        message: Text(shareContent.text),
                        preview: SharePreview("KnowYourTeam Export", icon: Image(systemName: "doc.text"))
                    ) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    .disabled(export == nil || isBuilding)
                    .accessibilityIdentifier("share.export.share.button")
                } else {
                    ShareLink(
                        item: shareContent.text,
                        subject: Text("KnowYourTeam Data Export"),
                        message: Text(shareContent.text),
                        preview: SharePreview("KnowYourTeam Export", icon: Image(systemName: "doc.text"))
                    ) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    .disabled(export == nil || isBuilding)
                    .accessibilityIdentifier("share.export.share.button")
                }
            } else if export != nil, !isBuilding {
                Button("Share") {
                    Task {
                        await share()
                    }
                }
                .accessibilityIdentifier("share.export.share.button")
            } else {
                Button("Share") {}
                    .disabled(true)
                    .accessibilityIdentifier("share.export.share.button")
            }
        }
    }

    private func buildExport(force: Bool = false) async {
        if export != nil, !force { return }
        isBuilding = true
        defer { isBuilding = false }
        do {
            let options: DataExportService.ExportOptions = switch selectedScope {
            case .all: .init(scope: .all, includeSettings: includeSettings, prettyPrint: prettyPrint)
            case let .team(t): .init(scope: .team(t), includeSettings: includeSettings, prettyPrint: prettyPrint)
            case let .person(p): .init(scope: .person(p), includeSettings: includeSettings, prettyPrint: prettyPrint)
            }
            let built = try await dataExportService.buildExport(options: options)
            export = built
            await share() // Prepare share content
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func share() async {
        guard let export else { return }
        do {
            let content = try dataExportService.createShareContent(
                export: export,
                useTemporaryFile: true,
                prettyPrinted: prettyPrint
            )
            await MainActor.run {
                shareContent = content
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    let schema = Schema([
        Person.self,
        Team.self,
        TeamMembership.self,
        Relationship.self,
        Interest.self,
        EmploymentCompany.self,
        EmploymentRole.self,
        Activity.self,
        AppSettings.self
    ])
    if let container = try? ModelContainer(
        for: schema,
        configurations: [ModelConfiguration(isStoredInMemoryOnly: true)]
    ) {
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        ShareExportView(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService,
            onDismiss: {}
        )
    } else {
        Text("Preview unavailable")
    }
}
