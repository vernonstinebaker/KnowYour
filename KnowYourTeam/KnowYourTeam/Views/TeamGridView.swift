import SwiftUI
import SwiftData
import KnowYourCore
import os.log
import UniformTypeIdentifiers

/// Main view displaying the team members in a grid layout
struct TeamGridView: View {
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "TeamGridView")
    
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var settingsService: SettingsService
    
    // Data export service
    private var dataExportService: DataExportService {
        DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
    }
    
    // Selection management service
    private var selectionManager: SelectionManager {
        SelectionManager(
            personService: personService,
            teamService: teamService
        )
    }
    
    @State private var selectedPerson: Person?
    @State private var showingAddPerson = false
    @State private var showingAddTeam = false
    @State private var showingSettings = false
    @State private var selectedTeam: Team?
    @State private var searchText = ""
    @State private var isSelectionMode = false
    @State private var selectedPeople: Set<UUID> = []
    @State private var showingAddToTeamSheet = false
    @State private var showingDeleteConfirmation = false

    @State private var showingTeamManagement = false
    @State private var showingShareSheet = false
    @State private var shareContent: KnowYourCore.ShareContent?
    @State private var showingImportConfirmation = false
    @State private var showingFilePicker = false
    @State private var importStrategy: ImportStrategy = .merge
    
    // Dynamic columns that adapt to available width
    private func adaptiveColumns(for geometry: GeometryProxy) -> [GridItem] {
        let availableWidth = geometry.size.width - 32 // Account for horizontal padding
        
        #if os(iOS)
        let isLargeScreen = availableWidth > 600
        let minCardWidth: CGFloat = isLargeScreen ? 160 : 120
        let spacing: CGFloat = 12
        let columnCount = max(2, Int(availableWidth / (minCardWidth + spacing)))
        let maxColumns = isLargeScreen ? 6 : (availableWidth > 400 ? 3 : 2)
        let finalColumnCount = min(columnCount, maxColumns)
        #else
        let minCardWidth: CGFloat = 180
        let spacing: CGFloat = 16
        let columnCount = max(3, Int(availableWidth / (minCardWidth + spacing)))
        let finalColumnCount = min(columnCount, 7)
        #endif
        
        return Array(repeating: GridItem(.flexible(), spacing: spacing), count: finalColumnCount)
    }
    
    // Filtered people based on selected team and search text
    private var filteredPeople: [Person] {
        var people = personService.people
        if let selectedTeam = selectedTeam {
            let teamMemberIds = teamService.getTeamMembers(teamId: selectedTeam.id)
            people = people.filter { teamMemberIds.contains($0.id) }
        }
        if !searchText.isEmpty {
            people = people.filter { person in
                person.displayName.localizedCaseInsensitiveContains(searchText) ||
                person.currentTitle.localizedCaseInsensitiveContains(searchText)
            }
        }
        return people
    }
    
    private var backgroundColors: [Color] {
        #if os(iOS)
        return [
            Color(.systemBackground),
            Color(.systemBackground).opacity(0.8),
            Color(.systemGroupedBackground)
        ]
        #else
        return [
            Color(red: 0.05, green: 0.05, blue: 0.12),
            Color(red: 0.08, green: 0.12, blue: 0.20),
            Color(red: 0.12, green: 0.08, blue: 0.25),
            Color(red: 0.06, green: 0.08, blue: 0.15)
        ]
        #endif
    }
    
    var body: some View {
        NavigationStack {
            // Root ZStack to allow content under translucent pill bar
            ZStack(alignment: .top) {
                // Background (keep macOS clear for window translucency)
                #if os(iOS)
                LinearGradient(
                    gradient: Gradient(colors: backgroundColors),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                #else
                Color.clear.ignoresSafeArea()
                #endif
                
                // Scroll/grid content now starts at top so blur samples it
                mainContentView
                
                // Pill bar overlay with ultra-thin material (debug border retained)
                teamSelectorView
                    .background(
                        ZStack {
                            // Tuned material opacity for improved pill readability
                            #if os(macOS)
                            Color.clear.background(.ultraThinMaterial.opacity(0.22))
                            #else
                            Color.clear.background(.ultraThinMaterial.opacity(0.18))
                            #endif
                            // Subtle vertical gradient to add depth and separation from content
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.12),
                                    Color.white.opacity(0.04),
                                    Color.black.opacity(0.15)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .blendMode(.plusLighter)
                            .opacity(0.55)
                        }
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, topOverlayPadding)
                    .zIndex(10)
                
                // Floating add button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        addMenuButton
                    }
                }
            }
            .navigationTitle(isSelectionMode ? "Select People" : "KnowYourTeam")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .searchable(text: $searchText, prompt: "Search names or titles")
            .toolbar { toolbarContent }
            .toolbarColorScheme(.dark, for: .automatic)
            #if os(iOS)
            .toolbarBackground(.ultraThinMaterial.opacity(0.3), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            #else
            .toolbarBackground(.ultraThinMaterial.opacity(0.3), for: .windowToolbar)
            .toolbarBackground(.visible, for: .windowToolbar)
            #endif
            .sheet(isPresented: $showingAddPerson) {
                AddPersonView { person in
                    Task { try await personService.savePerson(person) }
                }
            }
            .sheet(isPresented: $showingAddTeam) {
                AddTeamView { team in
                    Task { try await teamService.saveTeam(team) }
                }
            }
            .sheet(isPresented: $showingSettings) { SettingsView() }
            .sheet(isPresented: $showingTeamManagement) { TeamManagementSheet() }
            .sheet(item: $selectedPerson) { person in
                PersonDetailView(person: person)
            }
            .sheet(isPresented: $showingAddToTeamSheet) {
                AddToTeamSheet(
                    selectedPeople: Array(selectedPeople),
                    teams: teamService.teams,
                    onAssignToTeam: { teamId in
                        Task { await assignSelectedPeopleToTeam(teamId) }
                    }
                )
            }
            .alert("Delete Selected People", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    Task { await deleteSelectedPeople() }
                }
            } message: {
                Text("Are you sure you want to delete \(selectedPeople.count) selected people? This action cannot be undone.")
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
            .confirmationDialog("Import Data", isPresented: $showingImportConfirmation) {
                Button("Merge with Existing") { importStrategy = .merge; showingFilePicker = true }
                Button("Replace All Data") { importStrategy = .replace; showingFilePicker = true }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Choose how to import the data. Merge will add to existing data, Replace will delete all current data.")
            }
            .fileImporter(
                isPresented: $showingFilePicker,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first { importData(from: url) }
                case .failure(let error):
                    logger.error("File picker error: \(error.localizedDescription)")
                }
            }
            .task {
                do {
                    _ = try await personService.getAllPeople()
                    logger.info("Loaded \(personService.people.count) people")
                } catch {
                    logger.error("Failed to load people: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // MARK: - Layout Constants
    private var pillBarHeight: CGFloat { 60 } // Approx height of pill bar + vertical padding
    private var topOverlayPadding: CGFloat { 0 }
    private var gridSpacing: CGFloat { 14 }
    
    // MARK: - Components
    @ViewBuilder
    private var teamSelectorView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                TeamPillView(allTeams: selectedTeam == nil) { selectedTeam = nil }
                ForEach(teamService.teams) { team in
                    TeamPillView(team: team, isSelected: selectedTeam?.id == team.id) { selectedTeam = team }
                }
            }
            .padding(.horizontal, 16)
        }
        .scrollContentBackground(.hidden)
        .padding(.vertical, 12)
    }
    
    @ViewBuilder
    private var mainContentView: some View {
        if !filteredPeople.isEmpty {
            teamGridView
        } else if teamService.teams.isEmpty {
            CombinedNoTeamsAndMembersEmptyState(
                showingAddPerson: $showingAddPerson,
                showingAddTeam: $showingAddTeam,
                searchText: searchText
            )
            
        } else {
            NoTeamMembersEmptyState(
                showingAddPerson: $showingAddPerson,
                searchText: searchText
            )
            
        }
    }
    
    @ViewBuilder
    private var teamGridView: some View {
        GeometryReader { geometry in
            ScrollView {
                LazyVGrid(
                    columns: adaptiveColumns(for: geometry),
                    spacing: gridSpacing
                ) {
                    // Transparent spacer allows first row readability while still under pill bar
                    Color.clear.frame(height: pillBarHeight + 8)
                    ForEach(filteredPeople) { person in
                        PersonCard(
                            person: person,
                            isSelected: selectedPeople.contains(person.id)
                        ) {
                            if isSelectionMode {
                                if selectedPeople.contains(person.id) {
                                    selectedPeople.remove(person.id)
                                } else {
                                    selectedPeople.insert(person.id)
                                }
                            } else {
                                selectedPerson = person
                            }
                        }
                    }
                }
                
                #if os(iOS)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .padding(.bottom, 80)
                #else
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .padding(.bottom, 100)
                #endif
            }
            
            #if os(macOS)
            .scrollContentBackground(.hidden)
            #endif
        }
        
    }
    
    private var addMenuButton: some View {
        Menu {
            Button { showingAddPerson = true } label: {
                Label("Add Person", systemImage: "person.fill.badge.plus")
            }
            Button { showingAddTeam = true } label: {
                Label("Add Team", systemImage: "person.3.sequence.fill")
            }
        } label: {
            Image(systemName: "plus")
                .font(.title3.weight(.medium))
                .foregroundStyle(.primary)
                .frame(width: 40, height: 40)
        }
        .buttonStyle(GlassAddButtonStyle())
        .frame(width: 45, height: 45)
        .clipShape(Circle())
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .padding(16)
    }
    
    // MARK: - Selection Actions
    private func showAddToTeamSheet() { showingAddToTeamSheet = true }
    private func showDeleteConfirmation() { showingDeleteConfirmation = true }
    private func assignSelectedPeopleToTeam(_ teamId: UUID) async {
        await selectionManager.assignSelectedPeopleToTeam(selectedPeople, teamId: teamId)
        selectedPeople.removeAll(); isSelectionMode = false; showingAddToTeamSheet = false
    }
    private func deleteSelectedPeople() async {
        await selectionManager.deleteSelectedPeople(selectedPeople)
        selectedPeople.removeAll(); isSelectionMode = false
    }
    
    // MARK: - Sharing Actions
    private func shareAllData() {
        Task {
            do {
                let export = try await dataExportService.createFullExport()
                let content = try dataExportService.createShareContent(export: export)
                await MainActor.run { shareContent = content; showingShareSheet = true }
            } catch {
                logger.error("Failed to create full export: \(error.localizedDescription)")
            }
        }
    }
    private func shareTeamData(teamId: UUID) {
        Task {
            do {
                let export = try dataExportService.createTeamExport(teamId: teamId)
                let content = try dataExportService.createShareContent(export: export)
                await MainActor.run { shareContent = content; showingShareSheet = true }
            } catch {
                logger.error("Failed to create team export: \(error.localizedDescription)")
            }
        }
    }
    private func showImportDialog() { showingImportConfirmation = true }
    private func importData(from url: URL) {
        Task {
            do {
                guard url.startAccessingSecurityScopedResource() else {
                    await MainActor.run { logger.error("Failed to access security-scoped resource") }
                    return
                }
                defer { url.stopAccessingSecurityScopedResource() }
                let jsonData = try Data(contentsOf: url)
                let export = try dataExportService.importFromJSON(jsonData)
                try await dataExportService.importAndApplyData(export, mergeStrategy: importStrategy)
                await MainActor.run { logger.info("Successfully imported data with \(export.people.count) people and \(export.teams.count) teams") }
            } catch {
                await MainActor.run { logger.error("Failed to import data: \(error.localizedDescription)") }
            }
        }
    }
    
    // MARK: - Toolbar
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        #if os(iOS)
        ToolbarItem(placement: .navigationBarLeading) {
            if isSelectionMode {
                Button("Cancel") { isSelectionMode = false; selectedPeople.removeAll() }
                    .foregroundColor(.accentColor)
            } else if !filteredPeople.isEmpty {
                Button("Select") { isSelectionMode = true }
                    .foregroundColor(.accentColor)
            }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            HStack(spacing: 16) {
                if isSelectionMode && !selectedPeople.isEmpty {
                    Button { showAddToTeamSheet() } label: {
                        Image(systemName: "person.3.sequence.fill").font(.title2).foregroundColor(.accentColor)
                    }
                    Button { showDeleteConfirmation() } label: {
                        Image(systemName: "trash").font(.title2).foregroundColor(.red)
                    }
                } else {
                    Button { showingSettings = true } label: {
                        Image(systemName: "gearshape.fill").font(.title2).foregroundColor(.accentColor)
                    }
                    Menu {
                        Button { showingTeamManagement = true } label: { Label("Manage Teams", systemImage: "person.3.sequence") }
                        Divider()
                        Button { } label: { Label("Sort by Name", systemImage: "textformat.abc") }
                        Button { } label: { Label("Filter", systemImage: "line.3.horizontal.decrease.circle") }
                        Divider()
                        Menu {
                            Button { shareAllData() } label: { Label("Share All Data", systemImage: "square.and.arrow.up") }
                            if let selectedTeam = selectedTeam {
                                Button { shareTeamData(teamId: selectedTeam.id) } label: { Label("Share \(selectedTeam.name) Team", systemImage: "person.3.sequence") }
                            }
                        } label: { Label("Share Data", systemImage: "square.and.arrow.up") }
                        Button { showImportDialog() } label: { Label("Import Data", systemImage: "square.and.arrow.down") }
                    } label: {
                        Image(systemName: "ellipsis.circle").font(.title2).foregroundColor(.accentColor)
                    }
                }
            }
        }
        #else
        ToolbarItem(placement: .primaryAction) {
            HStack(spacing: 20) {
                if isSelectionMode && !selectedPeople.isEmpty {
                    HStack(spacing: 16) {
                        Button { showAddToTeamSheet() } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "person.3.sequence.fill").font(.system(size: 18, weight: .medium)).foregroundColor(.accentColor)
                                Text("Add to Team").font(.caption2).foregroundColor(.secondary)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(regularGlassButtonBackground)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.25), lineWidth: 0.5))
                        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                        Button { showDeleteConfirmation() } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "trash").font(.system(size: 18, weight: .medium)).foregroundColor(.red)
                                Text("Delete").font(.caption2).foregroundColor(.secondary)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(deleteGlassButtonBackground)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.red.opacity(0.2), lineWidth: 0.5))
                        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                    }
                } else {
                    TeamGridToolbar(
                        showingSettings: $showingSettings,
                        showingTeamManagement: $showingTeamManagement,
                        isSelectionMode: $isSelectionMode,
                        selectedPeople: $selectedPeople,
                        filteredPeople: filteredPeople,
                        selectedTeam: selectedTeam,
                        shareAllData: shareAllData,
                        shareTeamData: shareTeamData,
                        showImportDialog: showImportDialog
                    )
                }
            }
        }
        #endif
    }
    
    // MARK: - Visual Helpers
    private var regularGlassButtonBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8).fill(.regularMaterial)
            RoundedRectangle(cornerRadius: 8).fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(0.1),
                        Color.clear,
                        Color.black.opacity(0.05)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
    private var deleteGlassButtonBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8).fill(.regularMaterial)
            RoundedRectangle(cornerRadius: 8).fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(0.1),
                        Color.clear,
                        Color.red.opacity(0.05)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
}

// MARK: - Preview
#Preview {
    let schema = Schema([
        Person.self,
        Team.self,
        AppSettings.self
    ] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    
    let persistenceService = InMemoryPersistenceService()
    let personService = PersonService(persistenceService: persistenceService)
    let teamService = TeamService(container: container)
    let settingsService = SettingsService(persistenceService: persistenceService)
    
    TeamGridView()
        .environmentObject(personService)
        .environmentObject(teamService)
        .environmentObject(settingsService)
}
