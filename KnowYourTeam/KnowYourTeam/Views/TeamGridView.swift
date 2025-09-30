import SwiftUI
import SwiftData
import KnowYourCore
import os.log
import UniformTypeIdentifiers

#if os(iOS)
import UIKit
#else
import AppKit
#endif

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
        // Check if this is iPad with larger screen
        let isLargeScreen = availableWidth > 600
        let minCardWidth: CGFloat = isLargeScreen ? 160 : 120 // Larger cards for iPad
        let spacing: CGFloat = 12 // Reduced spacing for tighter layout
        
        // Calculate optimal column count
        let columnCount = max(2, Int(availableWidth / (minCardWidth + spacing)))
        
        // iOS constraints: More columns for larger screens
        let maxColumns = isLargeScreen ? 6 : (availableWidth > 400 ? 3 : 2)
        let finalColumnCount = min(columnCount, maxColumns)
        #else
        // macOS: Even larger cards with tighter spacing
        let minCardWidth: CGFloat = 180 // Increased card size for macOS
        let spacing: CGFloat = 16 // Reduced spacing for better density
        
        // Calculate optimal column count for macOS
        let columnCount = max(3, Int(availableWidth / (minCardWidth + spacing)))
        
        // macOS: Allow more columns for larger screens, increased cap for better use of space
        let finalColumnCount = min(columnCount, 7)
        #endif
        
        return Array(repeating: GridItem(.flexible(), spacing: spacing), count: finalColumnCount)
    }
    
    // Filtered people based on selected team and search text
    private var filteredPeople: [Person] {
        var people = personService.people
        
        // Filter by selected team
        if let selectedTeam = selectedTeam {
            let teamMemberIds = teamService.getTeamMembers(teamId: selectedTeam.id)
            people = people.filter { teamMemberIds.contains($0.id) }
        }
        
        // Filter by search text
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
        // Modern macOS gradient with rich, attractive colors
        return [
            Color(red: 0.05, green: 0.05, blue: 0.12), // Deep navy
            Color(red: 0.08, green: 0.12, blue: 0.20), // Rich dark blue
            Color(red: 0.12, green: 0.08, blue: 0.25), // Deep purple-blue
            Color(red: 0.06, green: 0.08, blue: 0.15) // Very dark blue
        ]
        #endif
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                #if os(iOS)
                // iOS Background gradient
                LinearGradient(
                    gradient: Gradient(colors: backgroundColors),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                #else
                // Modern macOS background with sophisticated Liquid Glass design
                ZStack {
                    // Rich gradient foundation
                    LinearGradient(
                        gradient: Gradient(colors: backgroundColors),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    
                    // Multiple depth layers for visual richness
                    // Top accent light
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.cyan.opacity(0.15),
                            Color.blue.opacity(0.1),
                            Color.clear
                        ]),
                        center: .topLeading,
                        startRadius: 50,
                        endRadius: 400
                    )
                    .ignoresSafeArea()
                    
                    // Bottom accent light
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.purple.opacity(0.12),
                            Color.pink.opacity(0.08),
                            Color.clear
                        ]),
                        center: .bottomTrailing,
                        startRadius: 80,
                        endRadius: 500
                    )
                    .ignoresSafeArea()
                    
                    // Central highlight
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.08),
                            Color.clear
                        ]),
                        center: .center,
                        startRadius: 200,
                        endRadius: 800
                    )
                    .ignoresSafeArea()
                    
                    // Glass material overlay
                    Rectangle()
                        .fill(.ultraThinMaterial.opacity(0.6))
                        .ignoresSafeArea()
                }
                #endif
                
                // Main content
                VStack(spacing: 0) {
                    #if os(iOS)
                    // Custom search header with integrated add button for iOS
                    if !isSelectionMode {
                        searchHeaderView
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                    }
                    #endif
                    
                    teamSelectorView
                    mainContentView
                }
                
                #if !os(iOS)
                // Floating add button (only for macOS)
                LiquidGlassAddButton(
                    showingAddPerson: $showingAddPerson,
                    showingAddTeam: $showingAddTeam
                )
                #endif
            }
            .navigationTitle(isSelectionMode ? "Select People" : "KnowYourTeam")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #else
            .navigationBarTitleDisplayMode(.inline)
            #endif
            #if os(iOS)
            // Only use searchable for selection mode on iOS
            .searchable(text: $searchText, prompt: "Search names or titles", isPresented: .constant(isSelectionMode))
            #else
            // Always use searchable on macOS
            .searchable(text: $searchText, prompt: "Search names or titles")
            #endif
            .toolbar {
                toolbarContent
            }
            .sheet(isPresented: $showingAddPerson) {
                AddPersonView { person in
                    Task {
                        try await personService.savePerson(person)
                    }
                }
            }
            .sheet(isPresented: $showingAddTeam) {
                AddTeamView { team in
                    Task {
                        try await teamService.saveTeam(team)
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingTeamManagement) {
                TeamManagementSheet()
            }
            .sheet(item: $selectedPerson) { person in
                PersonDetailView(person: person)
            }
            .sheet(isPresented: $showingAddToTeamSheet) {
                AddToTeamSheet(
                    selectedPeople: Array(selectedPeople),
                    teams: teamService.teams,
                    onAssignToTeam: { teamId in
                        Task {
                            await assignSelectedPeopleToTeam(teamId)
                        }
                    }
                )
            }
            .alert("Delete Selected People", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    Task {
                        await deleteSelectedPeople()
                    }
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
                Button("Merge with Existing") {
                    importStrategy = .merge
                    showingFilePicker = true
                }
                Button("Replace All Data") {
                    importStrategy = .replace
                    showingFilePicker = true
                }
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
                    if let url = urls.first {
                        importData(from: url)
                    }
                case .failure(let error):
                    logger.error("File picker error: \(error.localizedDescription)")
                }
            }
            .task {
                // Load initial data when view appears
                do {
                    _ = try await personService.getAllPeople()
                    logger.info("Loaded \(personService.people.count) people")
                } catch {
                    logger.error("Failed to load people: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // MARK: - View Components
    
    private var gridSpacing: CGFloat {
        return 14 // Unified spacing for both platforms
    }
    
    @ViewBuilder
    private var teamSelectorView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                AllTeamsPillView(isSelected: selectedTeam == nil) {
                    selectedTeam = nil
                }
                ForEach(teamService.teams) { team in
                    TeamSelectorPillView(team: team, isSelected: selectedTeam?.id == team.id) {
                        selectedTeam = team
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 12)
//        .background(
//            ZStack {
//                // Base translucent material layer for both platforms
//                Rectangle()
//                    .fill(.regularMaterial)
//                
//                #if !os(iOS)
//                // Enhanced macOS-specific glass effects
//                LinearGradient(
//                    gradient: Gradient(colors: [
//                        Color.white.opacity(0.12),
//                        Color.clear,
//                        Color.black.opacity(0.04)
//                    ]),
//                    startPoint: .top,
//                    endPoint: .bottom
//                )
//                #endif
//            }
//        )
        .overlay(
            VStack {
                #if !os(iOS)
                // Top highlight for macOS glass effect
                Rectangle()
                    .fill(Color.white.opacity(0.18))
                    .frame(height: 0.5)
                #endif
                Spacer()
                // Bottom separator for both platforms
                Rectangle()
                    .fill(Color.black.opacity(0.08))
                    .frame(height: 0.5)
            }
        )
    }
    
    @ViewBuilder
    private var searchHeaderView: some View {
        HStack(spacing: 12) {
            // Custom search field
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: 16, weight: .medium))
                
                TextField("Search names or titles", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .font(.system(size: 16))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(.regularMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
                    )
            )
            
            // Compact add button
            Menu {
                Button {
                    showingAddPerson = true
                } label: {
                    Label("Add Person", systemImage: "person.badge.plus")
                }
                
                Button {
                    showingAddTeam = true
                } label: {
                    Label("Add Team", systemImage: "person.3.sequence.fill")
                }
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(.accentColor)
            }
        }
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
                showingAddPerson: $showingAddPerson, searchText: searchText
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
                    ForEach(filteredPeople) { person in
                        PersonCard(person: person, isSelected: selectedPeople.contains(person.id)) {
                            if isSelectionMode {
                                // Toggle selection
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
                .padding(.bottom, 80) // Extra padding for bottom overlay
                #else
                // Enhanced macOS grid padding
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .padding(.bottom, 100) // Extra padding for bottom overlay
                #endif
            }
        }
    }
    
    // MARK: - Selection Actions
    
    private func showAddToTeamSheet() {
        showingAddToTeamSheet = true
    }
    
    private func showDeleteConfirmation() {
        showingDeleteConfirmation = true
    }
    
    private func assignSelectedPeopleToTeam(_ teamId: UUID) async {
        await selectionManager.assignSelectedPeopleToTeam(selectedPeople, teamId: teamId)
        
        // Clear selection and exit selection mode
        selectedPeople.removeAll()
        isSelectionMode = false
        showingAddToTeamSheet = false
    }
    
    private func deleteSelectedPeople() async {
        await selectionManager.deleteSelectedPeople(selectedPeople)
        
        // Clear selection and exit selection mode
        selectedPeople.removeAll()
        isSelectionMode = false
    }
    
    // MARK: - Sharing Actions
    
    private func shareAllData() {
        Task {
            do {
                let export = try await dataExportService.createFullExport()
                let content = try dataExportService.createShareContent(export: export)
                await MainActor.run {
                    shareContent = content
                    showingShareSheet = true
                }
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
                await MainActor.run {
                    shareContent = content
                    showingShareSheet = true
                }
            } catch {
                logger.error("Failed to create team export: \(error.localizedDescription)")
            }
        }
    }
    
    private func showImportDialog() {
        showingImportConfirmation = true
    }
    
    private func importData(from url: URL) {
        Task {
            do {
                // Start accessing the security-scoped resource
                guard url.startAccessingSecurityScopedResource() else {
                    await MainActor.run {
                        logger.error("Failed to access security-scoped resource")
                    }
                    return
                }
                defer { url.stopAccessingSecurityScopedResource() }
                
                let jsonData = try Data(contentsOf: url)
                let export = try dataExportService.importFromJSON(jsonData)
                try await dataExportService.importAndApplyData(export, mergeStrategy: importStrategy)
                
                await MainActor.run {
                    logger.info("Successfully imported data with \(export.people.count) people and \(export.teams.count) teams")
                }
            } catch {
                await MainActor.run {
                    logger.error("Failed to import data: \(error.localizedDescription)")
                }
            }
        }
    }
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        #if os(iOS)
        // Leading toolbar items
        ToolbarItem(placement: .navigationBarLeading) {
            if isSelectionMode {
                Button("Cancel") {
                    isSelectionMode = false
                    selectedPeople.removeAll()
                }
                .foregroundColor(.accentColor)
            } else if !filteredPeople.isEmpty {
                Button("Select") {
                    isSelectionMode = true
                }
                .foregroundColor(.accentColor)
            }
        }
        
        // Trailing toolbar items
        ToolbarItem(placement: .navigationBarTrailing) {
            HStack(spacing: 16) {
                if isSelectionMode && !selectedPeople.isEmpty {
                    // Selection actions
                    Button {
                        // Add to Team action
                        showAddToTeamSheet()
                    } label: {
                        Image(systemName: "person.3.sequence.fill")
                            .font(.title2)
                            .foregroundColor(.accentColor)
                    }
                    
                    Button {
                        // Delete selected people
                        showDeleteConfirmation()
                    } label: {
                        Image(systemName: "trash")
                            .font(.title2)
                            .foregroundColor(.red)
                    }
                } else {
                    // Settings button styled like mail app
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundColor(.accentColor)
                    }
                    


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
                                    shareTeamData(teamId: selectedTeam.id)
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
                            .font(.title2)
                            .foregroundColor(.accentColor)
                    }
                }
            }
        }
        #else
        // Enhanced macOS toolbar with better spacing and hierarchy
        ToolbarItem(placement: .primaryAction) {
            HStack(spacing: 20) {
                if isSelectionMode && !selectedPeople.isEmpty {
                    // Selection mode actions with enhanced design
                    HStack(spacing: 16) {
                        Button {
                            showAddToTeamSheet()
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "person.3.sequence.fill")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.accentColor)
                                Text("Add to Team")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.regularMaterial)
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(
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
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.white.opacity(0.25), lineWidth: 0.5)
                        )
                        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                        
                        Button {
                            showDeleteConfirmation()
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "trash")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.red)
                                Text("Delete")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.regularMaterial)
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(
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
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.red.opacity(0.2), lineWidth: 0.5)
                        )
                        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                    }
                } else {
                    // Unified toolbar component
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
    
    @ViewBuilder
    private var enhancedSettingsButton: some View {
        Button {
            showingSettings = true
        } label: {
            VStack(spacing: 4) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                Text("Settings")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            ZStack {
                Capsule()
                    .fill(.regularMaterial)
                Capsule()
                    .fill(Color.accentColor.opacity(0.8))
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
        .shadow(color: Color.accentColor.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Platform-specific Share Views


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
