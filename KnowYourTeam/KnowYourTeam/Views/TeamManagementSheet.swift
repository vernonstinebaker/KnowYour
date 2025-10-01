import SwiftUI
import SwiftData
import KnowYourCore

/// Dedicated sheet for comprehensive team management
struct TeamManagementSheet: View {
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var personService: PersonService
    @Environment(\.dismiss) private var dismiss
    
    @State private var searchText = ""
    @State private var showingAddTeam = false
    @State private var teamToDelete: Team?
    @State private var showingDeleteConfirmation = false
    @State private var teamToEdit: Team?
    
    // Filtered teams based on search
    private var filteredTeams: [Team] {
        if searchText.isEmpty {
            return teamService.teams.sorted { $0.name < $1.name }
        } else {
            return teamService.teams.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                ($0.teamDescription?.localizedCaseInsensitiveContains(searchText) ?? false)
            }.sorted { $0.name < $1.name }
        }
    }
    
    private var liquidGlassBackground: some View {
        ZStack {
            // Rich gradient foundation
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.12),
                    Color(red: 0.08, green: 0.12, blue: 0.20),
                    Color(red: 0.12, green: 0.08, blue: 0.25),
                    Color(red: 0.06, green: 0.08, blue: 0.15)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Accent light overlay
            RadialGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.08),
                    Color.cyan.opacity(0.06),
                    Color.clear
                ]),
                center: .topTrailing,
                startRadius: 100,
                endRadius: 400
            )
            .ignoresSafeArea()
            
            // Glass material overlay
            Rectangle()
                .fill(.ultraThinMaterial.opacity(0.3))
                .ignoresSafeArea()
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Liquid glass background
                liquidGlassBackground
                
                VStack(spacing: 0) {
                    // Search bar
                    searchBar
                    
                    // Main content
                    if filteredTeams.isEmpty {
                        if searchText.isEmpty {
                            emptyState
                        } else {
                            searchEmptyState
                        }
                    } else {
                        teamsList
                    }
                }
            }
            .navigationTitle("Manage Teams")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTeam = true }) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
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
                            .shadow(color: .accentColor.opacity(0.3), radius: 4, x: 0, y: 2)
                            .shadow(color: .black.opacity(0.1), radius: 1, x: 0, y: 0.5)
                    }
                    .accessibilityLabel("Add Team")
                }
            }
            #else
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Add Team", action: { showingAddTeam = true })
                }
            }
            #endif
        }
        .sheet(isPresented: $showingAddTeam) {
            AddTeamView { team in
                teamService.addTeam(team)
            }
        }
        .sheet(item: $teamToEdit) { team in
            EditTeamView(team: team)
        }
        .confirmationDialog(
            "Delete Team",
            isPresented: $showingDeleteConfirmation,
            presenting: teamToDelete
        ) { team in
            Button("Delete \(team.name)", role: .destructive) {
                deleteTeam(team)
            }
            Button("Cancel", role: .cancel) {
                teamToDelete = nil
            }
        } message: { team in
            Text("Are you sure you want to delete the team '\(team.name)'? This action cannot be undone.")
        }
        #if os(macOS)
        .frame(minWidth: 500, minHeight: 600)
        #endif
    }
    
    // MARK: - Search Bar
    @ViewBuilder
    private var searchBar: some View {
        #if os(iOS)
        // iOS uses searchable modifier - no additional search bar needed
        EmptyView()
        #else
        // macOS search field with liquid glass styling
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
                .font(.system(size: 16))
            TextField("Search teams...", text: $searchText)
                .textFieldStyle(.plain)
            
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                        .font(.system(size: 14))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        #endif
    }
    
    // MARK: - Teams List
    @ViewBuilder
    private var teamsList: some View {
        List {
            ForEach(filteredTeams) { team in
                TeamRowView(
                    team: team,
                    memberCount: memberCount(for: team),
                    onEdit: { editTeam(team) },
                    onDelete: { confirmDelete(team) }
                )
            }
        }
        #if os(iOS)
        .searchable(text: $searchText, prompt: "Search teams...")
        .listStyle(.insetGrouped)
        #else
        .listStyle(.sidebar)
        #endif
    }
    
    // MARK: - Empty States
    @ViewBuilder
    private var emptyState: some View {
        VStack(spacing: 32) {  // XL spacing for major sections
            Spacer()
            
            Image(systemName: "person.3.fill")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {  // S spacing for related elements
                Text("No Teams")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Create your first team to organize your team members and manage your organization structure.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button("Create Team") {
                showingAddTeam = true
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityHint("Opens form to create a new team")
            
            Spacer()
        }
        .padding(.horizontal, 16)  // M spacing for section padding
    }
    
    @ViewBuilder
    private var searchEmptyState: some View {
        VStack(spacing: 24) {  // L spacing for section spacing
            Spacer()
            
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {  // S spacing for related elements
                Text("No Results")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("No teams match '\(searchText)'")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .accessibilityLabel("No teams found matching \(searchText)")
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)  // M spacing for section padding
    }
    
    // MARK: - Helper Functions
    private func memberCount(for team: Team) -> Int {
        personService.people.filter { person in
            person.teamId == team.id
        }.count
    }
    
    private func editTeam(_ team: Team) {
        teamToEdit = team
    }
    
    private func confirmDelete(_ team: Team) {
        teamToDelete = team
        showingDeleteConfirmation = true
    }
    
    private func deleteTeam(_ team: Team) {
        teamService.deleteTeam(id: team.id)
        teamToDelete = nil
    }
}

// MARK: - Team Row View
private struct TeamRowView: View {
    let team: Team
    let memberCount: Int
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Team color indicator - simplified for list context
            Circle()
                .fill(team.color.color.gradient)
                .frame(width: 28, height: 28)
                .overlay {
                    Text(String(team.name.prefix(1).uppercased()))
                        .font(.system(.caption2, design: .rounded, weight: .semibold))
                        .foregroundColor(.white)
                }
                .accessibilityLabel("Team color: \(team.color.rawValue)")
            
            // Team info - standard list row layout
            VStack(alignment: .leading, spacing: 2) {  
                HStack {
                    Text(team.name)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    // Member count - simplified for list context
                    if memberCount > 0 {
                        Text("\(memberCount)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .accessibilityLabel("\(memberCount) team members")
                    }
                }
                
                if let description = team.teamDescription, !description.isEmpty {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Team: \(team.name). \(memberCount) members. \(team.teamDescription ?? "")")
        .contextMenu {
            Button("Edit Team", action: onEdit)
            Divider()
            Button("Delete Team", role: .destructive, action: onDelete)
        }
        #if os(iOS)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button("Delete", role: .destructive, action: onDelete)
            Button("Edit", action: onEdit)
                .tint(.blue)
        }
        #endif
    }
}

// MARK: - Edit Team View
private struct EditTeamView: View {
    let team: Team
    @EnvironmentObject private var teamService: TeamService
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var description: String
    @State private var selectedColor: TeamColor
    
    init(team: Team) {
        self.team = team
        self._name = State(initialValue: team.name)
        self._description = State(initialValue: team.teamDescription ?? "")
        self._selectedColor = State(initialValue: team.color)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Team Information") {
                    TextField("Team Name", text: $name)
                    TextField("Description (Optional)", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Team Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 16) {  // M spacing between colors
                        ForEach(TeamColor.allCases, id: \.self) { color in
                            Circle()
                                .fill(color.color.gradient)
                                .frame(width: 44, height: 44)
                                .overlay {
                                    if selectedColor == color {
                                        Image(systemName: "checkmark")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                    }
                                }
                                .onTapGesture {
                                    selectedColor = color
                                }
                                .accessibilityLabel("\(color.rawValue.capitalized) color")
                                .accessibilityAddTraits(selectedColor == color ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 8)  // S spacing for tight component spacing
                }
            }
            .navigationTitle("Edit Team")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            #else
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            #endif
        }
    }
    
    private func saveChanges() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Update team properties
        team.name = trimmedName
        team.teamDescription = trimmedDescription.isEmpty ? nil : trimmedDescription
        team.color = selectedColor
        
        // Save through service
        teamService.updateTeam(team)
        
        dismiss()
    }
}

// MARK: - Preview
#Preview("Team Management Sheet") {
    let schema = Schema([Team.self, Person.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    let persistenceService = InMemoryPersistenceService()
    let personService = PersonService(persistenceService: persistenceService)
    
    // Add sample teams
    let team1 = Team(name: "Engineering", color: .blue)
    team1.teamDescription = "Software development and technical teams"
    teamService.addTeam(team1)
    
    let team2 = Team(name: "Marketing", color: .orange)
    team2.teamDescription = "Brand marketing and growth teams"
    teamService.addTeam(team2)
    
    return TeamManagementSheet()
        .environmentObject(teamService)
        .environmentObject(personService)
}

#Preview("Empty State") {
    let schema = Schema([Team.self, Person.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    let persistenceService = InMemoryPersistenceService()
    let personService = PersonService(persistenceService: persistenceService)
    
    return TeamManagementSheet()
        .environmentObject(teamService)
        .environmentObject(personService)
}