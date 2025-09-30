import SwiftUI
import SwiftData
import KnowYourCore
import os.log

#if os(iOS)
import UIKit
#endif

/// Main view displaying the team members in a grid layout
struct TeamGridView: View {
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "TeamGridView")
    
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    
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
    @State private var showingDeleteTeamConfirmation = false
    @State private var teamToDelete: Team?
    @State private var showingTeamManagement = false
    
    // Adaptive columns based on screen size
    private static func createAdaptiveColumns() -> [GridItem] {
        #if os(iOS)
        let screenWidth = UIScreen.main.bounds.width
        let columnCount: Int
        
        // Adaptive column count based on screen size
        if screenWidth > 430 { // iPhone Pro Max and larger
            columnCount = 3
        } else if screenWidth > 375 { // Regular iPhone
            columnCount = 3
        } else { // iPhone mini and smaller
            columnCount = 2
        }
        #else
        let columnCount = 4 // macOS/iPad gets more columns
        #endif
        
        return Array(repeating: GridItem(.flexible(), spacing: 8), count: columnCount)
    }
    
    private let adaptiveColumns = Self.createAdaptiveColumns()
    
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
        return [
            Color(NSColor.controlBackgroundColor),
            Color(NSColor.controlBackgroundColor).opacity(0.8),
            Color(NSColor.unemphasizedSelectedContentBackgroundColor)
        ]
        #endif
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: backgroundColors),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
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
            #if DEBUG
            .task {
                // Sample data loading disabled during development to avoid default teams
            }
            #endif
        }
        .confirmationDialog(
            "Delete Team",
            isPresented: $showingDeleteTeamConfirmation,
            presenting: teamToDelete
        ) { team in
            Button("Delete \(team.name)", role: .destructive) {
                teamService.deleteTeam(id: team.id)
                if selectedTeam?.id == team.id { selectedTeam = nil }
                teamToDelete = nil
            }
            Button("Cancel", role: .cancel) { teamToDelete = nil }
        } message: { team in
            Text("Are you sure you want to delete the team ‘\(team.name)’? This action cannot be undone.")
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
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(.white.opacity(0.2), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            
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
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(Color.accentColor)
                            .shadow(color: .accentColor.opacity(0.3), radius: 8, x: 0, y: 4)
                    )
                    .overlay(
                        Circle()
                            .stroke(.white.opacity(0.3), lineWidth: 1)
                    )
            }
            .menuStyle(.borderlessButton)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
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
        .background(.regularMaterial, in: Rectangle())
        .background(Color.clear)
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
            Capsule()
                .fill(selectedTeam == nil ? Color.accentColor : Color.secondary.opacity(0.3))
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        )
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
            Capsule()
                .fill(selectedTeam?.id == team.id ? team.color.color : Color.secondary.opacity(0.3))
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        )
    }
    
    @ViewBuilder
    private var mainContentView: some View {
        if teamService.teams.isEmpty {
            combinedNoTeamsAndMembersEmptyState
        } else if filteredPeople.isEmpty {
            noTeamMembersEmptyState
        } else {
            teamGridView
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
        ScrollView {
            LazyVGrid(columns: adaptiveColumns, spacing: 16) {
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
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .padding(.bottom, 80) // Extra padding for bottom overlay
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
            } else {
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
                    
                    // More options menu
                    if let selectedTeam {
                        Button {
                            teamToDelete = selectedTeam
                            showingDeleteTeamConfirmation = true
                        } label: {
                            Image(systemName: "trash")
                                .font(.title2)
                                .foregroundColor(.red)
                        }
                        .accessibilityLabel("Delete team \(selectedTeam.name)")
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
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title2)
                            .foregroundColor(.accentColor)
                    }
                }
            }
        }
        #else
        ToolbarItem {
            HStack(spacing: 12) {
                settingsToolbarButton
                moreOptionsMenu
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
