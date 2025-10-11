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

/// Import preview interface showing data differences and integrity validation
struct ShareImportView: View {
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var settingsService: SettingsService
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    let importData: TeamDataExport
    @State private var selectedStrategy: ImportStrategy = .merge
    @State private var isProcessing = false
    @State private var errorMessage: String?
    @State private var successMessage: String?
    @State private var showingConfirmation = false
    @Environment(\.dismiss) private var dismiss

    init(importData: TeamDataExport) {
        self.importData = importData
    }

    private var dataExportService: DataExportService {
        DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
    }
    
    var body: some View {
        content
            .confirmationDialog("Import Data", isPresented: $showingConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Import") { performImport() }
                    .disabled(isProcessing)
            } message: {
                Text("This will \(selectedStrategy == .replace ? "replace all existing data" : "merge") with \(importData.people.count) people and \(importData.teams.count) teams.")
            }
            .alert("Import Complete", isPresented: Binding(get: { successMessage != nil }, set: { if !$0 { successMessage = nil } })) {
                Button("OK", role: .cancel) {
                    successMessage = nil
                    dismiss()
                }
            } message: {
                Text(successMessage ?? "")
            }
            .alert("Import Error", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "Unknown error")
            }
    }
    
    @ViewBuilder private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xxl) {
                if isProcessing {
                    ProgressView("Processing...")
                        .progressViewStyle(.linear)
                }

                strategySection
                previewSection(for: importData)
                integritySection(for: importData)
                impactSection(for: importData)
            }
            .padding(DesignTokens.Spacing.xxl)
            .animation(reduceMotion ? nil : .default, value: importData.peopleCount)
        }
        .safeAreaInset(edge: .bottom) {
            HStack {
                Spacer()
                Button(selectedStrategy == .replace ? "Replace" : "Import") {
                    showingConfirmation = true
                }
                .buttonStyle(.borderedProminent)
                .disabled(isProcessing)
                .accessibilityIdentifier("share.import.import.button")
            }
            .padding([.horizontal, .bottom], DesignTokens.Spacing.xxl)
        }
    }

    private var strategySection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            Text("Import Strategy").font(.headline).textCase(.none)
            
            Picker("Strategy", selection: $selectedStrategy) {
                Text("Merge with Existing Data").tag(ImportStrategy.merge)
                Text("Replace All Data").tag(ImportStrategy.replace)
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("share.import.strategy.picker")
            #if os(iOS)
            AXAnchor(id: "share.import.strategy.picker")
            #endif
            
            Text(strategyDescription)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("share.import.strategy.section")
        #if os(iOS)
        .background(AXAnchor(id: "share.import.strategy.section"))
        #endif
    }
    
    private var strategyDescription: String {
        switch selectedStrategy {
        case .merge:
            return "New data will be added to existing people and teams. Existing data will remain unchanged."
        case .replace:
            return "All current data will be deleted and replaced with the imported data. This cannot be undone."
        }
    }
    
    private func previewSection(for data: TeamDataExport) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Preview").font(.headline).textCase(.none)
            
            HStack(spacing: DesignTokens.Spacing.xxl) {
                statBlock(label: "People", value: data.people.count, systemImage: "person.2")
                statBlock(label: "Teams", value: data.teams.count, systemImage: "person.3")
            }
            
            if selectedStrategy == .replace {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Text("This will permanently delete all existing data")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                .accessibilityIdentifier("share.import.warning.replace")
            }
            #if os(iOS)
            AXAnchor(id: "share.import.preview.section")
            #endif
        }
        .accessibilityIdentifier("share.import.preview.section")
    }
    
    private func integritySection(for data: TeamDataExport) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            Text("Integrity").font(.headline).textCase(.none)
            
            let isValid = data.validateIntegrity()
            
            HStack {
                Image(systemName: isValid ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(isValid ? .green : .red)
                
                Text(isValid ? "Integrity validation passed" : "Integrity validation failed")
                    .font(.subheadline)
                    .foregroundStyle(isValid ? .green : .red)
                
                Spacer()
            }
            .accessibilityIdentifier("share.import.integrity.status")
            
            HStack(spacing: DesignTokens.Spacing.l) {
                if let peopleCount = data.peopleCount {
                    integrityStat(label: "People", value: peopleCount, id: "share.import.integrity.people")
                }
                if let teamsCount = data.teamsCount {
                    integrityStat(label: "Teams", value: teamsCount, id: "share.import.integrity.teams")
                }
            }
            
            if let checksum = data.checksum {
                Text("Checksum: \(String(checksum.prefix(16)))...")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("share.import.integrity.checksum")
            }
            
            if !isValid {
                Text("The imported file may be corrupted or incomplete. Proceed with caution.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("share.import.integrity.warning")
            }
            #if os(iOS)
            AXAnchor(id: "share.import.integrity.section")
            #endif
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("share.import.integrity.section")
    }
    
    private func integrityStat(label: String, value: Int, id: String) -> some View {
        VStack(spacing: DesignTokens.Spacing.xs) {
            Text("\(value)")
                .font(.subheadline.weight(.semibold))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .accessibilityIdentifier(id)
    }
    
    private func impactSection(for data: TeamDataExport) -> some View {
        let currentPeople = Set(personService.people.map { $0.id })
        let currentTeams = Set(teamService.teams.map { $0.id })
        let importPeople = Set(data.people.map { $0.id })
        let importTeams = Set(data.teams.map { $0.id })
        
        let peopleAdds = importPeople.subtracting(currentPeople).count
        let peopleExisting = importPeople.intersection(currentPeople).count
        let _ = currentPeople.subtracting(importPeople).count
        
        let teamAdds = importTeams.subtracting(currentTeams).count
        let teamExisting = importTeams.intersection(currentTeams).count
        let _ = currentTeams.subtracting(importTeams).count
        
        return VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            Text("Impact").font(.headline).textCase(.none)
            
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                Text("People").font(.subheadline.weight(.semibold))
                HStack(spacing: DesignTokens.Spacing.l) {
                    if selectedStrategy == .merge {
                        impactStat(label: "Adds", value: peopleAdds, id: "share.import.impact.people.adds")
                        impactStat(label: "Existing", value: peopleExisting, id: "share.import.impact.people.existing")
                    } else {
                        impactStat(label: "Delete Current", value: currentPeople.count, id: "share.import.impact.people.deletes")
                        impactStat(label: "Import", value: importPeople.count, id: "share.import.impact.people.imports")
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                Text("Teams").font(.subheadline.weight(.semibold))
                HStack(spacing: DesignTokens.Spacing.l) {
                    if selectedStrategy == .merge {
                        impactStat(label: "Adds", value: teamAdds, id: "share.import.impact.teams.adds")
                        impactStat(label: "Existing", value: teamExisting, id: "share.import.impact.teams.existing")
                    } else {
                        impactStat(label: "Delete Current", value: currentTeams.count, id: "share.import.impact.teams.deletes")
                        impactStat(label: "Import", value: importTeams.count, id: "share.import.impact.teams.imports")
                    }
                }
            }
            
            if selectedStrategy == .merge && (peopleExisting > 0 || teamExisting > 0) {
                Text("Existing items remain unchanged unless IDs match; matching IDs will be updated.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("share.import.impact.note")
            }
            #if os(iOS)
            AXAnchor(id: "share.import.impact.section")
            #endif
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("share.import.impact.section")
    }
    
    private func impactStat(label: String, value: Int, id: String) -> some View {
        VStack(spacing: DesignTokens.Spacing.xs) {
            Text("\(value)")
                .font(.subheadline.weight(.semibold))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .accessibilityIdentifier(id)
    }
    
    private func statBlock(label: String, value: Int, systemImage: String) -> some View {
        VStack(spacing: 6) {
            Image.safeSystemName(systemImage)
                .font(.title2)
                .foregroundStyle(.secondary)
            
            Text("\(value)")
                .font(.title3.weight(.semibold))
            
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 60)
    }
    
    private func performImport() {
        isProcessing = true
        Task {
            do {
                try await dataExportService.importAndApplyData(importData, mergeStrategy: selectedStrategy)
                
                await MainActor.run {
                    successMessage = "Import completed successfully"
                    isProcessing = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to import data: \(error.localizedDescription)"
                    isProcessing = false
                }
            }
        }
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
    
    ShareImportView(importData: TeamDataExport(people: [], teams: []))
        .environmentObject(personService)
        .environmentObject(teamService)
        .environmentObject(settingsService)
}
