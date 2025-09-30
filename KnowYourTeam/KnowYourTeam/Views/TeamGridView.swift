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
    @State private var shareContent: ShareContent?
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
                    teamSelectorView
                    mainContentView
                }
                
                // Bottom overlay with semi-transparent search bar and new button
                VStack {
                    Spacer()
                    bottomBar
                }
            }
            .navigationTitle(isSelectionMode ? "Select People" : "KnowYourTeam")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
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
    
    @ViewBuilder
    private var bottomBar: some View {
        HStack {
            // Semi-transparent search bar
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: 16))
                
                TextField("Search names or titles", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .font(.system(size: 16))
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .font(.system(size: 14))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            #if os(iOS)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(.white.opacity(0.2), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            #else
            // Premium macOS search bar with vibrant Liquid Glass design
            .background(
                ZStack {
                    // Base glass layer with subtle tint
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.regularMaterial)
                    
                    // Rich gradient overlay for premium feel
                    RoundedRectangle(cornerRadius: 18)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.white.opacity(0.25),
                                    Color.cyan.opacity(0.08),
                                    Color.blue.opacity(0.05),
                                    Color.black.opacity(0.08)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Multiple highlight rings for depth
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.4), lineWidth: 1.5)
                        .padding(0.5)
                    
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.cyan.opacity(0.2), lineWidth: 0.5)
                        .padding(1.5)
                }
            )
            .shadow(color: .cyan.opacity(0.15), radius: 20, x: 0, y: 10)
            .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            #endif
            
            Spacer()
            
            // New add menu button positioned at bottom right
            Menu {
                Button {
                    showingAddPerson = true
                } label: {
                    Label("Add Team Member", systemImage: "person.badge.plus")
                }
                
                Button {
                    showingAddTeam = true
                } label: {
                    Label("Add Team", systemImage: "person.3.sequence.fill")
                }
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white)
                    #if os(iOS)
                    .frame(width: 50, height: 50)
                    .background(
                        ZStack {
                            // Base translucent material
                            Circle()
                                .fill(.regularMaterial)
                            
                            // Accent color overlay with transparency
                            Circle()
                                .fill(Color.accentColor.opacity(0.8))
                            
                            // Glass highlight
                            Circle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color.white.opacity(0.3),
                                            Color.clear,
                                            Color.black.opacity(0.1)
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    )
                    .overlay(
                        Circle()
                            .stroke(.white.opacity(0.4), lineWidth: 1)
                    )
                    .shadow(color: .accentColor.opacity(0.3), radius: 8, x: 0, y: 4)
                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                    #else
                    // Premium macOS add button with translucent Liquid Glass design
                    .frame(width: 64, height: 64)
                    .background(
                        ZStack {
                            // Base translucent material
                            Circle()
                                .fill(.regularMaterial)
                            
                            // Vibrant accent overlay with transparency
                            Circle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color.blue.opacity(0.9),
                                            Color.cyan.opacity(0.7),
                                            Color.blue.opacity(0.6)
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            // Glass overlay for premium effect
                            Circle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color.white.opacity(0.4),
                                            Color.clear,
                                            Color.black.opacity(0.08)
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            // Multiple highlight rings for depth
                            Circle()
                                .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                                .padding(1)
                            
                            Circle()
                                .stroke(Color.cyan.opacity(0.2), lineWidth: 0.8)
                                .padding(3)
                        }
                    )
                    .shadow(color: .cyan.opacity(0.25), radius: 16, x: 0, y: 8)
                    .shadow(color: .blue.opacity(0.2), radius: 8, x: 0, y: 4)
                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                    #endif
            }
            .menuStyle(.borderlessButton)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
    }
    
    private var gridSpacing: CGFloat {
        #if os(iOS)
        return 12 // Tighter vertical spacing
        #else
        return 16 // Reduced vertical spacing for macOS
        #endif
    }
    
    @ViewBuilder
    private var teamSelectorView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                allTeamsButton
                ForEach(teamService.teams) { team in
                    teamButton(for: team)
                }
        }
        .padding(.horizontal, 16)
        }
        .padding(.vertical, 12)
        .background(
            ZStack {
                // Base translucent material layer for both platforms
                Rectangle()
                    .fill(.regularMaterial)
                
                #if !os(iOS)
                // Enhanced macOS-specific effects
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(0.08),
                        Color.clear,
                        Color.black.opacity(0.03)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                #endif
            }
        )
        .overlay(
            VStack {
                #if !os(iOS)
                // Top highlight for macOS
                Rectangle()
                    .fill(Color.white.opacity(0.15))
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
    private var allTeamsButton: some View {
        Button("All Teams") {
            selectedTeam = nil
        }
        .font(.subheadline.weight(.medium))
        .foregroundColor(selectedTeam == nil ? .white : .primary)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(
            ZStack {
                if selectedTeam == nil {
                    // Active state with translucent glass effect
                    Capsule()
                        .fill(.regularMaterial)
                    
                    Capsule()
                        .fill(Color.accentColor.opacity(0.85))
                        
                    Capsule()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.white.opacity(0.25),
                                    Color.clear,
                                    Color.black.opacity(0.08)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                } else {
                    // Inactive state with subtle translucent material
                    Capsule()
                        .fill(.regularMaterial)
                    
                    Capsule()
                        .fill(Color.secondary.opacity(0.2))
                }
            }
        )
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(selectedTeam == nil ? 0.3 : 0.15), lineWidth: 0.5)
        )
        .shadow(color: selectedTeam == nil ? .accentColor.opacity(0.2) : .black.opacity(0.05), 
                radius: selectedTeam == nil ? 6 : 2, x: 0, y: selectedTeam == nil ? 3 : 1)
    }
    
    @ViewBuilder
    private func teamButton(for team: Team) -> some View {
        Button(team.name) {
            selectedTeam = team
        }
        .font(.subheadline.weight(.medium))
        .foregroundColor(selectedTeam?.id == team.id ? .white : .primary)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(
            ZStack {
                if selectedTeam?.id == team.id {
                    // Active state with translucent team color and glass effect
                    Capsule()
                        .fill(.regularMaterial)
                    
                    Capsule()
                        .fill(team.color.color.opacity(0.85))
                        
                    Capsule()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.white.opacity(0.25),
                                    Color.clear,
                                    Color.black.opacity(0.08)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                } else {
                    // Inactive state with subtle translucent material
                    Capsule()
                        .fill(.regularMaterial)
                    
                    Capsule()
                        .fill(Color.secondary.opacity(0.2))
                }
            }
        )
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(selectedTeam?.id == team.id ? 0.3 : 0.15), lineWidth: 0.5)
        )
        .shadow(color: selectedTeam?.id == team.id ? team.color.color.opacity(0.2) : .black.opacity(0.05), 
                radius: selectedTeam?.id == team.id ? 6 : 2, x: 0, y: selectedTeam?.id == team.id ? 3 : 1)
    }
    
    @ViewBuilder
    private var mainContentView: some View {
        if !filteredPeople.isEmpty {
            teamGridView
        } else if teamService.teams.isEmpty {
            combinedNoTeamsAndMembersEmptyState
        } else {
            noTeamMembersEmptyState
        }
    }

    @ViewBuilder
    private var combinedNoTeamsAndMembersEmptyState: some View {
        VStack(spacing: 48) {
            // Reuse existing layouts but without their internal spacers by recreating minimal content
            VStack(spacing: 20) {
                Image(systemName: "person.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.secondary)
                VStack(spacing: 8) {
                    Text("No Team Members")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text(searchText.isEmpty ? "Add your first team member to get started" : "No members match your search")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                if searchText.isEmpty {
                    Button("Add Team Member") { showingAddPerson = true }
                        .buttonStyle(.borderedProminent)
                }
            }
            .padding(.horizontal)

            VStack(spacing: 20) {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.secondary)
                VStack(spacing: 8) {
                    Text("No Teams")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text("Create your first team to organize your team members")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                Button("Add Team") { showingAddTeam = true }
                    .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal)
            Spacer()
        }
        .padding(.top, 40)
    }
    
    @ViewBuilder
    private var noTeamMembersEmptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.fill")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Team Members")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text(searchText.isEmpty ? "Add your first team member to get started" : "No members match your search")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if searchText.isEmpty {
                Button("Add Team Member") {
                    showingAddPerson = true
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        Spacer()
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
        logger.info("Assigning \(selectedPeople.count) people to team \(teamId)")
        
        // Assign the selected people to the team
        teamService.assignMembersToTeam(personIds: Array(selectedPeople), teamId: teamId)
        
        // Clear selection and exit selection mode
        selectedPeople.removeAll()
        isSelectionMode = false
        showingAddToTeamSheet = false
    }
    
    private func deleteSelectedPeople() async {
        logger.info("Deleting \(selectedPeople.count) selected people")
        
        // Get the selected people objects
        let peopleToDelete = personService.people.filter { selectedPeople.contains($0.id) }
        
        // Delete each person
        for person in peopleToDelete {
            try? await personService.deletePerson(withId: person.id)
        }
        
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
                    // Normal mode toolbar buttons
                    HStack(spacing: 16) {
                        enhancedSettingsButton
                        enhancedMoreOptionsMenu
                    }
                }
                
                // Selection toggle button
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
                    .foregroundColor(isSelectionMode ? .red : .white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        ZStack {
                            Capsule()
                                .fill(.regularMaterial)
                            Capsule()
                                .fill((isSelectionMode ? Color.red : Color.accentColor).opacity(0.8))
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
                    .shadow(color: (isSelectionMode ? Color.red : Color.accentColor).opacity(0.2), radius: 4, x: 0, y: 2)
                }
            }
        }
        #endif
    }
    
    @ViewBuilder
    private var moreOptionsMenu: some View {
        Menu {
            Button {
                showingTeamManagement = true
            } label: {
                Label("Manage Teams", systemImage: "person.3.sequence")
            }
        } label: {
            VStack(spacing: 2) {
                Image(systemName: "ellipsis.circle")
                    #if os(iOS)
                    .font(.title2)
                    #endif
                    .foregroundColor(.primary)
                Text("More")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    @ViewBuilder
    private var enhancedMoreOptionsMenu: some View {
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
            VStack(spacing: 4) {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                Text("More")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .menuStyle(.borderlessButton)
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
    
    @ViewBuilder
    private var settingsToolbarButton: some View {
        VStack(spacing: 2) {
            Button {
                showingSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    #if os(iOS)
                    .font(.title2)
                    #endif
                    .foregroundColor(.primary)
            }
            Text("Settings")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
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

#if os(iOS)
struct IOSShareView: View {
    let shareContent: ShareContent
    @Environment(\.dismiss) private var dismiss
    @State private var showingDocumentPicker = false
    @State private var showingSystemShare = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 48))
                        .foregroundColor(.accentColor)
                    
                    Text("Share Team Data")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text(shareContent.text)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.top)
                
                VStack(spacing: 16) {
                    // Save to Files button
                    Button {
                        showingDocumentPicker = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "folder")
                                .font(.title3)
                            Text("Save to Files")
                                .font(.body.weight(.medium))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.white.opacity(0.2), lineWidth: 0.5)
                        )
                    }
                    
                    // Copy JSON button
                    Button {
                        copyToClipboard()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "doc.on.doc")
                                .font(.title3)
                            Text("Copy JSON")
                                .font(.body.weight(.medium))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.white.opacity(0.2), lineWidth: 0.5)
                        )
                    }
                    
                    // Share via System button
                    Button {
                        showingSystemShare = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.title3)
                            Text("Share via System")
                                .font(.body.weight(.medium))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.white.opacity(0.2), lineWidth: 0.5)
                        )
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
            .navigationTitle("Share")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.accentColor)
                }
            }
        }
        .fileExporter(
            isPresented: $showingDocumentPicker,
            document: JSONDocument(data: shareContent.jsonData),
            contentType: .json,
            defaultFilename: shareContent.fileName
        ) { result in
            switch result {
            case .success:
                dismiss()
            case .failure:
                // Handle error silently for now
                break
            }
        }
        .sheet(isPresented: $showingSystemShare) {
            if let fileURL = shareContent.fileURL {
                ShareSheet(activityItems: [fileURL])
            } else {
                // Fallback to sharing the JSON data directly
                ShareSheet(activityItems: [JSONDocument(data: shareContent.jsonData)])
            }
        }
    }
    
    private func copyToClipboard() {
        if let jsonString = String(data: shareContent.jsonData, encoding: .utf8) {
            UIPasteboard.general.string = jsonString
        }
        dismiss()
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct JSONDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    
    let data: Data
    
    init(data: Data) {
        self.data = data
    }
    
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = data
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
#else
struct MacShareView: View {
    let shareContent: ShareContent
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Share Team Data")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(shareContent.text)
                .foregroundColor(.secondary)
            
            VStack(spacing: 12) {
                Button("Save to File") {
                    saveToFile()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Copy JSON") {
                    copyToClipboard()
                }
                .buttonStyle(.bordered)
                
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(24)
        .frame(minWidth: 300)
    }
    
    private func saveToFile() {
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.json]
        savePanel.nameFieldStringValue = shareContent.fileName
        
        if savePanel.runModal() == .OK, let url = savePanel.url {
            do {
                try shareContent.jsonData.write(to: url)
                dismiss()
            } catch {
                // Handle error
            }
        }
    }
    
    private func copyToClipboard() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(String(data: shareContent.jsonData, encoding: .utf8) ?? "", forType: .string)
        dismiss()
    }
}
#endif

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
