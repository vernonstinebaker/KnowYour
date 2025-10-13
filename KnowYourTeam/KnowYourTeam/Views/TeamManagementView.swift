import SwiftUI
import SwiftData
import KnowYourCore
import os.log
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

// MARK: - Color Selection View
private struct ColorSelectionView: View {
    let color: TeamColor
    let isSelected: Bool
    let onTap: () -> Void
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(color.color)
                        .frame(width: 30, height: 30)
                    
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(DesignTokens.Typography.scaledSystem(size: 12, weight: .bold, for: dynamicTypeSize))
                            .foregroundColor(.white)
                    }
                }
                
                Text(color.displayName)
                    .font(.caption2)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

/// Team management view with split layout - team listing/editing left, member management right
struct TeamManagementView: View {
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var personService: PersonService
    @Environment(\.dismiss) private var dismiss
    
    // Accessibility and layout environments
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // State
    @State private var searchText = ""
    @State private var memberSearchText = ""
    @State private var selectedTeamId: UUID?
    @State private var isEditingTeam: Bool = false
    @State private var isLoading = true
    @State private var errorMessages: [String] = []
    @State private var teamNameDraft = ""
    @State private var teamDescriptionDraft = ""
    @State private var selectedTeamColor: TeamColor = .blue
    @State private var showingAddTeamSheet = false
    @State private var showingAddMemberSheet = false
    @State private var showingSelectPersonSheet = false
    @State private var showingDeleteTeamAlert = false
    @State private var showingArchivedTeamsView = false
    @State private var isInitialLoad = true
    @State private var displayedTeams: [Team] = []
    
    // Multi-select state for member management
    @State private var isSelectionMode = false
    @State private var selectedMemberIds: Set<UUID> = []
    @State private var showingRemoveMembersAlert = false
    
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "TeamManagementView")
    
    var body: some View {
        NavigationSplitView {
            teamManagementSidebar
        } detail: {
            memberManagementDetail
        }
         .accessibilityIdentifier("team.management.root")
         .navigationTitle("Manage Teams")
         .sheet(isPresented: $showingAddTeamSheet) {
            AddTeamView { newTeam in
                teamService.addTeam(newTeam)
                selectedTeamId = newTeam.id
                teamService.selectTeam(id: newTeam.id)
            }
        }
        .sheet(isPresented: $showingAddMemberSheet) {
            if let team = selectedTeam {
                AddPersonView { person in
                    teamService.addPersonToTeam(personId: person.id, teamId: team.id)
                }
            } else {
                Text("Select a team first")
            }
        }
        .sheet(isPresented: $showingSelectPersonSheet) {
            if let team = selectedTeam {
                PersonSelectionView(onPersonSelected: { selectedPerson in
                    teamService.addPersonToTeam(personId: selectedPerson.id, teamId: team.id)
                }, teamId: team.id)
            } else {
                Text("Select a team first")
            }
        }
        .sheet(isPresented: $showingArchivedTeamsView) {
            ArchivedTeamsView()
                .environmentObject(teamService)
                .frame(minWidth: 500, idealWidth: 600, maxWidth: 800, minHeight: 400, idealHeight: 500, maxHeight: 700)
        }
        // Archive team alert
        .alert("Archive Team?", isPresented: $showingDeleteTeamAlert) {
            Button("Cancel", role: .cancel) {}
            if let team = selectedTeam {
                Button("Archive", role: .destructive) {
                    teamService.softDeleteTeam(id: team.id)
                    // Clear selection and editing state after archive
                    selectedTeamId = nil
                    teamService.selectTeam(id: nil)
                    isEditingTeam = false
                    teamNameDraft = ""
                    teamDescriptionDraft = ""
                }
            }
        } message: {
            Text("This will archive the team and preserve membership history. You can restore it later from Archived Teams.")
        }
        // Remove members alert
        .alert("Remove selected members?", isPresented: $showingRemoveMembersAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Remove", role: .destructive) {
                removeSelectedMembers()
            }
        } message: {
            Text("This will remove \(selectedMemberIds.count) selected member\(selectedMemberIds.count == 1 ? "" : "s") from the team. Membership history will be preserved.")
        }
        // Sync drafts when team selection changes
        .onChange(of: selectedTeam) { _, newTeam in
            if let team = newTeam {
                teamNameDraft = team.name
                teamDescriptionDraft = team.teamDescription ?? ""
                selectedTeamColor = team.color
            } else {
                isEditingTeam = false
                teamNameDraft = ""
                teamDescriptionDraft = ""
            }
        }
        .onChange(of: selectedTeamId) { _, newId in
            if teamService.selectedTeamId != newId { teamService.selectTeam(id: newId) }
        }
        .onChange(of: teamService.selectedTeamId) { _, newId in
            if selectedTeamId != newId { selectedTeamId = newId }
        }
        .onAppear {
            if isInitialLoad {
                updateDisplayedTeams()
                // Clear invalid service selection first
                if let serviceId = teamService.selectedTeamId,
                   teamService.team(for: serviceId) == nil {
                    teamService.selectTeam(id: nil)
                }
                
                // Auto-select only on split platforms (macOS/iPad); start fresh on iPhone
                if selectedTeamId == nil && horizontalSizeClass != .compact {
                    selectedTeamId = teamService.selectedTeamId ?? displayedTeams.first?.id
                }
                isInitialLoad = false
            }
        }
        .onChange(of: teamService.teams) {
            updateDisplayedTeams()
        }
        .onChange(of: searchText) {
            updateDisplayedTeams()
        }
    }
    
    private func updateDisplayedTeams() {
        if searchText.isEmpty {
            displayedTeams = teamService.teams.sorted { $0.name < $1.name }
        } else {
            displayedTeams = teamService.teams.filter { $0.name.localizedCaseInsensitiveContains(searchText) }.sorted { $0.name < $1.name }
        }
    }
    
    // MARK: - Computed Properties
    private var selectedTeam: Team? {
        guard let id = selectedTeamId else { return nil }
        return teamService.team(for: id)
    }
    
    // MARK: - Sidebar View (Left) - Team Management
    private var teamManagementSidebar: some View {
        VStack(spacing: 0) {

            if displayedTeams.isEmpty {
                emptyTeamsSidebar
            } else {
                teamsListSidebar
            }
            
            // Bottom actions
            Divider()
            VStack(spacing: 0) {
                Button {
                    showingAddTeamSheet = true
                } label: {
                    HStack {
                        Image(systemName: "plus")
                        Text("Add Team")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.regularMaterial)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("team.management.add.team")
                
                Divider()
                
                Button {
                    showingArchivedTeamsView = true
                } label: {
                    HStack {
                        Image(systemName: "archivebox")
                        Text("View Archived Teams")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.regularMaterial)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("team.management.view.archived")
            }
        }
        .navigationSplitViewColumnWidth(min: 280, ideal: 320)
    }
    
    // MARK: - Sidebar Components
    private var emptyTeamsSidebar: some View {
        EmptyStateComponent(configuration: .managementNoTeams())
    }
    
    private var teamsListSidebar: some View {
        List(displayedTeams, id: \.id, selection: $selectedTeamId) { team in
            HStack(spacing: DesignTokens.Spacing.m) {
                TeamAvatarView(team: team, size: 32, font: DesignTokens.Typography.caption)

                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(team.name)
                        .font(DesignTokens.Typography.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)

                    if let description = team.teamDescription, !description.isEmpty {
                        Text(description)
                            .font(DesignTokens.Typography.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }

                Spacer()
            }
            .padding(.vertical, DesignTokens.Spacing.xs)
            .accessibilityIdentifier("team.management.team.select.\(team.id)")
            .accessibilityLabel("Select \(team.name) team")
            .contentShape(Rectangle())
            .tag(team.id)
        }
        .listStyle(.sidebar)
    }
    
    // MARK: - Detail View (Right) - Member Management
    private var memberManagementDetail: some View {
        ZStack {
//            Color.secondary.opacity(0.1)
            if let team = selectedTeam {
                VStack(spacing: 0) {
                    // Team Header
                    teamHeaderView(team: team)

                    // Members List/Selection
                    membersContentView(team: team)
                }
            } else {
                // No team selected
                VStack(spacing: DesignTokens.Spacing.l) {
                    Image(systemName: "person.3")
                        .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, for: dynamicTypeSize))
                        .foregroundColor(.secondary)

                    Text("Select a Team")
                        .font(DesignTokens.Typography.title2)
                        .fontWeight(.semibold)

                    Text("Choose a team from the sidebar to view and manage its members.")
                        .font(DesignTokens.Typography.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
    
    // MARK: - Detail Components
    private func teamHeaderView(team: Team) -> some View {
        VStack(spacing: DesignTokens.Spacing.l) {
            // Team info
            HStack(spacing: DesignTokens.Spacing.m) {
                TeamAvatarView(team: team, size: 44, font: DesignTokens.Typography.subheadline)
                
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(team.name)
                        .font(DesignTokens.Typography.title2)
                        .fontWeight(.semibold)
                    
                    Text("\(members(for: team).count) member\(members(for: team).count == 1 ? "" : "s")")
                        .font(DesignTokens.Typography.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Edit button
                Button(isEditingTeam ? "Done" : "Edit") {
                    isEditingTeam.toggle()
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("team.management.edit.button")
            }
            
            // Team editing form (shown when editing)
            if isEditingTeam {
                VStack(spacing: DesignTokens.Spacing.m) {
                    // Team Color Section
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                        Text("Team Color")
                            .font(DesignTokens.Typography.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: DesignTokens.Spacing.s) {
                            ForEach(TeamColor.allCases, id: \.self) { color in
                                ColorSelectionView(
                                    color: color,
                                    isSelected: selectedTeamColor == color
                                ) {
                                    selectedTeamColor = color
                                    team.color = color
                                    teamService.updateTeam(team)
                                }
                            }
                            Spacer() // Ensures even spacing
                        }
                        .padding(.vertical, DesignTokens.Spacing.xs)
                    }
                    
                    // Name field
                    HStack {
                        Text("Name")
                            .font(DesignTokens.Typography.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                            .frame(width: 60, alignment: .leading)
                        
                        TextField("Team name", text: $teamNameDraft)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: teamNameDraft) { _, newValue in
                                team.name = newValue
                                teamService.updateTeam(team)
                            }
                    }
                    
                    // Description field
                    HStack(alignment: .top) {
                        Text("Description")
                            .font(DesignTokens.Typography.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                            .frame(width: 60, alignment: .leading)
                        
                        TextField("Team description (optional)", text: $teamDescriptionDraft, axis: .vertical)
                            .textFieldStyle(.roundedBorder)
                            .lineLimit(2...4)
                            .onChange(of: teamDescriptionDraft) { _, newValue in
                                team.teamDescription = newValue.isEmpty ? nil : newValue
                                teamService.updateTeam(team)
                            }
                    }
                    
                    // Archive team button
                    HStack {
                        Button("Archive Team", role: .destructive) {
                            showingDeleteTeamAlert = true
                        }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("team.management.archive.button")
                        
                        Spacer()
                    }
                }
                .padding()
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
            }
        }
        .padding()
        .background(.regularMaterial)
    }
    
    private func membersContentView(team: Team) -> some View {
        let membersList = members(for: team)
        return VStack(spacing: 0) {
            // Members toolbar with selection controls
            membersToolbarView(team: team)

            // Members list
            if membersList.isEmpty {
                emptyMembersView
            } else {
                membersGridView(team: team, members: membersList)
            }

            // Bottom actions
            if isSelectionMode && !selectedMemberIds.isEmpty {
                removeMembersButtonView()
            } else if !isSelectionMode {
                addMemberButtonsView()
            }
        }
        .searchable(text: $memberSearchText, prompt: "Search members...")
    }
    
    private func membersToolbarView(team: Team) -> some View {
        VStack(spacing: DesignTokens.Spacing.m) {
            HStack {
                if isSelectionMode {
                    Text("\(selectedMemberIds.count) selected")
                        .font(DesignTokens.Typography.caption)
                        .foregroundColor(.secondary)
                } else {
                    Text("Members")
                        .font(DesignTokens.Typography.headline)
                        .fontWeight(.semibold)
                }

                Spacer()

                // Selection mode toggle button
                Button(isSelectionMode ? "Cancel" : "Select") {
                    toggleSelectionMode()
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("team.management.select.toggle")
            }
        }
        .padding()
    }
    
    private var emptyMembersView: some View {
        EmptyStateComponent(configuration: .managementNoMembers(
            onAddMember: { showingAddMemberSheet = true }
        ))
        .padding()
    }
    
    private func addMemberButtonsView() -> some View {
        VStack(spacing: DesignTokens.Spacing.s) {
            HStack(spacing: DesignTokens.Spacing.s) {
                // Button to create new person
                Button {
                    showingAddMemberSheet = true
                } label: {
                    HStack {
                        Image(systemName: "person.badge.plus")
                        Text("Create New Person")
                    }
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("team.management.add.member.new")

                // Button to select from existing people
                Button {
                    showingSelectPersonSheet = true
                } label: {
                    HStack {
                        Image(systemName: "person.2")
                        Text("Add Existing Person")
                    }
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("team.management.add.member.existing")
            }
        }
        .padding()
    }

    private func removeMembersButtonView() -> some View {
        VStack(spacing: DesignTokens.Spacing.s) {
            Button("Remove \(selectedMemberIds.count) Member\(selectedMemberIds.count == 1 ? "" : "s")") {
                showingRemoveMembersAlert = true
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("team.management.remove.selected")
        }
        .padding()
    }
    
    private func membersGridView(team: Team, members: [Person]) -> some View {
        // Adaptive grid of compact row-style member tiles (previous look), wraps by width
        let columns = [GridItem(.adaptive(minimum: 260, maximum: 340), spacing: DesignTokens.Spacing.m)]
        return ScrollView {
            LazyVGrid(columns: columns, alignment: .leading, spacing: DesignTokens.Spacing.m) {
                ForEach(members) { member in
                    PersonRowComponent(
                        person: member,
                        style: .row,
                        isSelected: selectedMemberIds.contains(member.id),
                        showSelectionIndicator: isSelectionMode,
                        onTap: { toggleMemberSelection(member.id) }
                    )
                    .transition(.opacity.combined(with: .scale))
                }
            }
            .padding(DesignTokens.Spacing.m)
        }
        .animation(reduceMotion ? nil : DesignTokens.Animation.standard, value: isSelectionMode)
    }
    
    // MARK: - Selection Logic
    private func toggleSelectionMode() {
        isSelectionMode.toggle()
        if !isSelectionMode {
            selectedMemberIds.removeAll()
        }
    }
    
    private func toggleMemberSelection(_ personId: UUID) {
        if selectedMemberIds.contains(personId) {
            selectedMemberIds.remove(personId)
        } else {
            selectedMemberIds.insert(personId)
        }
    }
    
    private func removeSelectedMembers() {
        guard let team = selectedTeam else { return }
        
        for memberId in selectedMemberIds {
            teamService.removePersonFromTeam(personId: memberId, teamId: team.id)
        }
        
        let removedCount = selectedMemberIds.count
        selectedMemberIds.removeAll()
        isSelectionMode = false
        logger.info("🗑️ Removed \(removedCount) members from team: \(team.name)")
    }
    

    
    // MARK: - Members Helper
    private func members(for team: Team) -> [Person] {
        let memberIds = teamService.getTeamMembers(teamId: team.id)
        let members = personService.people.filter { memberIds.contains($0.id) }
        
        if memberSearchText.isEmpty {
            return members
        } else {
            return members.filter { $0.fullName.localizedCaseInsensitiveContains(memberSearchText) }
        }
    }
}

#Preview {
    let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    let personService = PersonService(persistenceService: InMemoryPersistenceService())
    
    TeamManagementView()
        .environmentObject(teamService)
        .environmentObject(personService)
        .modelContainer(container)
}