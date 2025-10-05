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
    
    // Accessibility environment variables
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    
    #if os(iOS)
    // Used to align grid item width with PersonCard size
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    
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
    @State private var sortField: SortField = .firstName
    @State private var sortAscending = true

    @State private var showingTeamManagement = false
    @State private var showingShareExport = false
    @State private var showingShareImport = false
    @State private var showingFilePicker = false
    @State private var importData: TeamDataExport?
    @State private var isImportProcessing = false
    @State private var importErrorMessage: String?
    @State private var importSuccessMessage: String?
    
    // MARK: - Accessibility-Aware Materials
    private var accessibleUltraThinMaterial: AnyShapeStyle {
        if reduceTransparency {
            return AnyShapeStyle(.background)
        } else {
            return AnyShapeStyle(.ultraThinMaterial)
        }
    }
    
    private var accessibleRegularMaterial: AnyShapeStyle {
        if reduceTransparency {
            return AnyShapeStyle(.secondary)
        } else {
            return AnyShapeStyle(.regularMaterial)
        }
    }
    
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
    
    private var gridItems: [GridItem] {
        #if os(iOS)
        // Align grid cell minimum with PersonCard's width to prevent overlap
        let minCardWidth: CGFloat = (horizontalSizeClass == .regular) ? 160 : 110
        let spacing: CGFloat = DesignTokens.Layout.gridSpacing // unified spacing for iOS/iPadOS
        #else
        let minCardWidth: CGFloat = 180
        let spacing: CGFloat = 16
        #endif
        return [GridItem(.adaptive(minimum: minCardWidth), spacing: spacing)]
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
        
        people.sort {
            let value1: String
            let value2: String
            
            switch sortField {
            case .firstName:
                value1 = $0.firstName
                value2 = $1.firstName
            case .lastName:
                value1 = $0.lastName
                value2 = $1.lastName
            }
            
            return sortAscending ? value1 < value2 : value1 > value2
        }
        
        return people
    }
    
    var body: some View {
        NavigationStack {
            // Root ZStack to allow content under translucent pill bar
            ZStack(alignment: .top) {
                
                // Scroll/grid content now starts at top so blur samples it
                mainContentView
                
                // Pill bar overlay with ultra-thin material
                teamSelectorView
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
            #if os(iOS)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            #else
            .toolbarBackground(.ultraThinMaterial, for: .windowToolbar)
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
                PersonProfileView(person: person)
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
            .sheet(isPresented: $showingShareExport) {
                ShareExportView(
                    personService: personService,
                    teamService: teamService,
                    settingsService: settingsService,
                    onDismiss: { showingShareExport = false },
                    initialScope: selectedTeam.map { .team($0.id) } ?? .all
                )
            }

            .sheet(isPresented: $showingShareImport) {
                ShareImportView(preloadedImport: importData)
                    .environmentObject(personService)
                    .environmentObject(teamService)
                    .environmentObject(settingsService)
            }
            .fileImporter(
                isPresented: $showingFilePicker,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                handleFileSelection(result)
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
    private var pillBarHeight: CGFloat { DesignTokens.Layout.pillBarHeight }
    private var gridSpacing: CGFloat { DesignTokens.Layout.gridSpacing }
    private var pillVerticalPadding: CGFloat { 2 }
    private var topOverlayPadding: CGFloat { 0 }
    private var gridTopInset: CGFloat { DesignTokens.Layout.gridTopInsetForPillBar }
    
    // MARK: - Components
    @ViewBuilder
    private var teamSelectorView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                if !teamService.teams.isEmpty {
                    TeamPillView(allTeams: selectedTeam == nil) { selectedTeam = nil }
                }
                ForEach(teamService.teams) { team in
                    TeamPillView(team: team, isSelected: selectedTeam?.id == team.id) { selectedTeam = team }
                }
            }
            .padding(.horizontal, 16)
        }
        .scrollContentBackground(.hidden)
        .frame(height: pillBarHeight)
        .padding(.vertical, pillVerticalPadding)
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
        ScrollView {
            VStack(spacing: 0) {
                LazyVGrid(
                    columns: gridItems,
                    spacing: gridSpacing
                ) {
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
            }
            #if os(iOS)
            .padding(.horizontal, DesignTokens.Layout.horizontalPaddingIOS)
            .padding(.vertical, 8)
            .padding(.top, gridTopInset)
            .padding(.bottom, DesignTokens.Layout.bottomPaddingIOS)
            #else
            .padding(.horizontal, DesignTokens.Layout.horizontalPaddingMac)
            .padding(.vertical, 16)
            .padding(.top, gridTopInset)
            .padding(.bottom, DesignTokens.Layout.bottomPaddingMac)
            #endif
        }
        .scrollContentBackground(.hidden)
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
        .accessibilityIdentifier("add.person.button")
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
    
    // MARK: - Sharing / Import Actions
    private func showImportDialog() { 
        showingFilePicker = true
    }
    
    private func handleFileSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            loadImportData(from: url)
        case .failure(let error):
            importErrorMessage = "File selection failed: \(error.localizedDescription)"
        }
    }
    
    private func loadImportData(from url: URL) {
        isImportProcessing = true
        Task {
            do {
                guard url.startAccessingSecurityScopedResource() else {
                    await MainActor.run {
                        importErrorMessage = "Failed to access selected file"
                        isImportProcessing = false
                    }
                    return
                }
                defer { url.stopAccessingSecurityScopedResource() }
                
                let jsonData = try Data(contentsOf: url)
                let dataExportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
                let export = try dataExportService.importFromJSON(jsonData)
                
                await MainActor.run {
                    importData = export
                    showingShareImport = true
                    isImportProcessing = false
                    importErrorMessage = nil
                }
            } catch {
                await MainActor.run {
                    importErrorMessage = "Failed to load file: \(error.localizedDescription)"
                    isImportProcessing = false
                }
            }
        }
    }
    
    // MARK: - Toolbar
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        #if os(iOS)
        ToolbarItem(placement: .navigationBarLeading) {
            SelectionActionBar(
                isSelectionMode: $isSelectionMode,
                selectedPeople: $selectedPeople,
                filteredPeople: filteredPeople,
                showAddToTeamSheet: { showAddToTeamSheet() },
                showDeleteConfirmation: { showDeleteConfirmation() }
            )
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            HStack(spacing: 12) {
                LiquidGlassMenuButton(title: "More", systemImage: "ellipsis.circle") {
                    Button { showingTeamManagement = true } label: { Label("Manage Teams", systemImage: "person.3.sequence") }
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
                    Button {
                        showingShareExport = true
                    } label: { Label("Share Data", systemImage: "square.and.arrow.up") }
                    Button { showImportDialog() } label: { Label("Import Data", systemImage: "square.and.arrow.down") }
                }
                .accessibilityLabel("More actions menu")
                
                LiquidGlassButton(title: "Settings", systemImage: "gearshape.fill") {
                    showingSettings = true
                }
                .accessibilityLabel("Settings")
            }
        }
        #else
        ToolbarItem(placement: .principal) {
            SelectionActionBar(
                isSelectionMode: $isSelectionMode,
                selectedPeople: $selectedPeople,
                filteredPeople: filteredPeople,
                showAddToTeamSheet: { showAddToTeamSheet() },
                showDeleteConfirmation: { showDeleteConfirmation() }
            )
        }
        ToolbarItem(placement: .automatic) {
                TeamGridToolbar(
                    showingSettings: $showingSettings,
                    showingTeamManagement: $showingTeamManagement,
                    sortField: $sortField,
                    sortAscending: $sortAscending,
                    selectedTeam: selectedTeam,
                    openShareExport: { showingShareExport = true },
                    showImportDialog: showImportDialog
                )
        }
        #endif
    }
    
    // MARK: - Visual Helpers
    private var regularGlassButtonBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8).fill(accessibleRegularMaterial)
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
            RoundedRectangle(cornerRadius: 8).fill(accessibleRegularMaterial)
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
        AppSettings.self,
        Relationship.self,
        Interest.self,
        EmploymentCompany.self,
        EmploymentRole.self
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
