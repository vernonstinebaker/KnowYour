import SwiftUI
import SwiftData
import KnowYourCore

/// Dedicated sheet for comprehensive team management
struct TeamManagementSheet: View {
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var personService: PersonService
    @Environment(\.dismiss) private var dismiss
    
    // Accessibility environment variables
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var searchText = ""
    @State private var showingAddTeam = false
    @State private var teamToDelete: Team?
    @State private var showingDeleteConfirmation = false
    @State private var teamToEdit: Team?
    @State private var teamToManage: Team?
    @State private var isEditing = false
    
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
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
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
            .navigationTitle("Manage Teams")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .searchable(text: $searchText, prompt: "Search teams...")
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(DesignTokens.Typography.body)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isEditing ? "Done" : "Edit") {
                        isEditing.toggle()
                    }
                    .font(DesignTokens.Typography.body)
                }
                #else
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Button(isEditing ? "Done" : "Edit") {
                        isEditing.toggle()
                    }
                    .buttonStyle(.plain)
                }
                #endif
            }
        }
        .sheet(isPresented: $showingAddTeam) {
            AddTeamView { team in
                teamService.addTeam(team)
            }
        }
        .sheet(item: $teamToEdit) { team in
            EditTeamView(team: team)
        }
        .sheet(item: $teamToManage) { team in
            TeamMembershipView(team: team)
                .environmentObject(teamService)
                .environmentObject(personService)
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

    
    // MARK: - Teams List
    @ViewBuilder
    private var teamsList: some View {
        List {
            ForEach(filteredTeams) { team in
                TeamRowView(
                    team: team,
                    memberCount: memberCount(for: team),
                    isEditing: isEditing,
                    onEdit: { editTeam(team) },
                    onDelete: { confirmDelete(team) },
                    onManageMembers: { manageTeamMembers(team) }
                )
            }
            
            // Add Team button - shown only when editing, inline with the list
            if isEditing {
                Button(action: { showingAddTeam = true }) {
                    Label("Add Team", systemImage: "plus")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("team.management.add")
                .listRowBackground(Color.clear)
            }
        }
        #if os(iOS)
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
                .font(DesignTokens.Typography.scaledSystem(size: 64, weight: .regular, for: dynamicTypeSize))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {  // S spacing for related elements
                Text("No Teams")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Create your first team to organize your team members and manage your organization structure.")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, DesignTokens.Spacing.xxxl)
            }
            
            Button("Create Team") {
                showingAddTeam = true
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityHint("Opens form to create a new team")
            .animation(reduceMotion ? nil : .default, value: showingAddTeam)
            
            Spacer()
        }
        .padding(.horizontal, DesignTokens.Spacing.l)  // M spacing for section padding
    }
    
    @ViewBuilder
    private var searchEmptyState: some View {
        VStack(spacing: 24) {  // L spacing for section spacing
            Spacer()
            
            Image(systemName: "magnifyingglass")
                .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, for: dynamicTypeSize))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {  // S spacing for related elements
                Text("No Results")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("No teams match '\(searchText)'")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.secondary)
                    .accessibilityLabel("No teams found matching \(searchText)")
            }
            
            Spacer()
        }
        .padding(.horizontal, DesignTokens.Spacing.l)  // M spacing for section padding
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
    
    private func manageTeamMembers(_ team: Team) {
        teamToManage = team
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
    let isEditing: Bool
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onManageMembers: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Team color indicator - simplified for list context
            TeamAvatarView(team: team, size: 28, font: .caption2.weight(.semibold))
                .accessibilityLabel("Team color: \(team.color.rawValue)")
            
            // Team info - standard list row layout
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(team.name)
                        .font(DesignTokens.Typography.body)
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
            
            Spacer()
            
            // Show actions only when editing
            if isEditing {
                HStack(spacing: DesignTokens.Spacing.s) {
                    Button { onEdit() } label: {
                        Image(systemName: "pencil")
                    }
                    .buttonStyle(.borderless)
                    .accessibilityIdentifier("team.row.edit.\(team.id)")
                    .accessibilityLabel("Edit Team")
                    
                    Button(role: .destructive) { onDelete() } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.borderless)
                    .accessibilityIdentifier("team.row.delete.\(team.id)")
                    .accessibilityLabel("Delete Team")
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if isEditing {
                onManageMembers()
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Team: \(team.name). \(memberCount) members. \(team.teamDescription ?? "")")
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
                    .padding(.vertical, DesignTokens.Spacing.s)  // S spacing for tight component spacing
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
    let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self] as! [any PersistentModel.Type])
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
    let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    let persistenceService = InMemoryPersistenceService()
    let personService = PersonService(persistenceService: persistenceService)
    
    return TeamManagementSheet()
        .environmentObject(teamService)
        .environmentObject(personService)
}
