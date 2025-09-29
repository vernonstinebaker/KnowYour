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
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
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
    
    var body: some View {
        NavigationStack {
            ZStack {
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
                // TODO: Fix SampleDataProvider import
                // await SampleDataProvider.loadSampleDataIfNeeded(
                //     personService: personService,
                //     teamService: teamService
                // )
            }
            #endif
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
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
            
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
                    .frame(width: 44, height: 44)
                    .background(Color.accentColor, in: Circle())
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
        .padding(.vertical, 8)
    }
    
    @ViewBuilder
    private var allTeamsButton: some View {
        Button("All Teams") {
            selectedTeam = nil
        }
        .font(.subheadline)
        .foregroundColor(selectedTeam == nil ? .white : .primary)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(selectedTeam == nil ? Color.accentColor : Color.secondary.opacity(0.2))
        )
    }
    
    @ViewBuilder
    private func teamButton(for team: Team) -> some View {
        Button(team.name) {
            selectedTeam = team
        }
        .font(.subheadline)
        .foregroundColor(selectedTeam?.id == team.id ? .white : .primary)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(selectedTeam?.id == team.id ? team.color.color : Color.secondary.opacity(0.2))
        )
    }
    
    @ViewBuilder
    private var mainContentView: some View {
        if filteredPeople.isEmpty {
            emptyStateView
        } else {
            teamGridView
        }
    }
    
    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.3.fill")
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
            LazyVGrid(columns: columns, spacing: 0) {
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
            .padding()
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
                    Menu {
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
                        
                        Button {
                            showingAddPerson = true
                        } label: {
                            Label("Add Person", systemImage: "person.badge.plus")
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
            settingsToolbarButton
        }
        #endif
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
