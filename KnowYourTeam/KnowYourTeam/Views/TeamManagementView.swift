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
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorScheme) private var colorScheme
    
    // State
    @State private var searchText = ""
    @State private var selectedTeam: Team?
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
    
    // Multi-select state for member management
    @State private var isSelectionMode = false
    @State private var selectedMemberIds: Set<UUID> = []
    @State private var showingRemoveMembersAlert = false
    
    // Layout measurement for adaptive grid
    @State private var gridWidth: CGFloat = 0
    
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "TeamManagementView")
    
    var body: some View {
        iOSSplitViewLayout
            .accessibilityIdentifier("team.management.root")
            // Archive team alert
            .alert("Archive Team?", isPresented: $showingDeleteTeamAlert) {
                Button("Cancel", role: .cancel) {}
                if let team = selectedTeam {
                    Button("Archive", role: .destructive) {
                        teamService.softDeleteTeam(id: team.id)
                        // Clear selection and editing state after archive
                        selectedTeam = nil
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
    }
    
    // MARK: - Layout Helpers
    @ViewBuilder
    private var iOSSplitViewLayout: some View {
        #if os(iOS)
        if horizontalSizeClass == .compact {
            // iOS compact - use scrolling layout
            NavigationStack {
                iOSCompatibileLayout
            }
            .navigationTitle("Manage Teams")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search teams or members...")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showingAddTeamSheet) {
                AddTeamView { newTeam in
                    teamService.addTeam(newTeam)
                    selectedTeam = newTeam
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
        } else {
            // iOS regular - can use split view on iPad
            NavigationSplitView {
                teamManagementSidebar
            } detail: {
                memberManagementDetail
            }
            .navigationTitle("Manage Teams")
            .searchable(text: $searchText, prompt: "Search teams or members...")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showingAddTeamSheet) {
                AddTeamView { newTeam in
                    teamService.addTeam(newTeam)
                    selectedTeam = newTeam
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
        }
        #else
        // macOS - use split view
        NavigationSplitView {
            teamManagementSidebar
        } detail: {
            memberManagementDetail
        }
        .navigationTitle("Manage Teams")
        .searchable(text: $searchText, prompt: "Search teams or members...")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
        .sheet(isPresented: $showingAddTeamSheet) {
            AddTeamView { newTeam in
                teamService.addTeam(newTeam)
                selectedTeam = newTeam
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
        #endif
    }
    
    // MARK: - Computed Properties
    private var filteredTeams: [Team] {
        if searchText.isEmpty {
            return teamService.teams.sorted { $0.name < $1.name }
        } else {
            return teamService.teams.filter { $0.name.localizedCaseInsensitiveContains(searchText) }.sorted { $0.name < $1.name }
        }
    }
    
    private var filteredMembers: [Person] {
        guard let team = selectedTeam else { return [] }
        let memberIds = teamService.getTeamMembers(teamId: team.id)
        let members = personService.people.filter { memberIds.contains($0.id) }
        if searchText.isEmpty {
            return members
        } else {
            return members.filter { $0.fullName.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    // MARK: - Sidebar View (Left) - Team Management
    private var teamManagementSidebar: some View {
        VStack(spacing: 0) {
            // Teams List
            if filteredTeams.isEmpty {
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
        ScrollView {
            LazyVStack(spacing: DesignTokens.Spacing.s) {
                ForEach(filteredTeams) { team in
                    Button(action: {
                        withAnimation(reduceMotion ? nil : DesignTokens.Animation.standard) {
                            selectedTeam = team
                        }
                    }) {
                        HStack(spacing: DesignTokens.Spacing.m) {
                            TeamAvatarView(team: team, size: 32, font: DesignTokens.Typography.caption)
                            
                            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                                Text(team.name)
                                    .font(DesignTokens.Typography.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.primary)
                                
                                Text(team.teamDescription ?? "")
                                    .font(DesignTokens.Typography.caption)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, DesignTokens.Spacing.m)
                        .padding(.vertical, DesignTokens.Spacing.s)
                        .background(
                            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                                .fill(selectedTeam?.id == team.id ? Color.accentColor.opacity(0.1) : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                                .stroke(selectedTeam?.id == team.id ? Color.accentColor.opacity(DesignTokens.Opacity.selectionStroke) : Color.clear, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("team.management.team.select.\(team.id)")
                    .accessibilityLabel("Select \(team.name) team")
                    .accessibilityAddTraits(selectedTeam?.id == team.id ? .isSelected : [])
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.s)
        }
    }
    
    // MARK: - Detail View (Right) - Member Management
    private var memberManagementDetail: some View {
        Group {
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
        .background(Color.secondary.opacity(0.1))
    }
    
    // MARK: - Detail Components
    private func adaptiveMemberColumns(for availableWidth: CGFloat) -> [GridItem] {
        // Dynamically determine column count from available width to avoid squished rows
        // and keep rows wide enough to prevent frequent wrapping on iPad.
        // Account for outer padding used by the grid container.
        let horizontalPadding = DesignTokens.Spacing.m * 2
        let usableWidth = max(availableWidth - horizontalPadding, 0)

        // Choose a reasonable minimum width per column by platform/size class
        #if os(iOS)
        let baseMinWidth: CGFloat = (horizontalSizeClass == .compact) ? 280 : 340
        #else
        let baseMinWidth: CGFloat = 320
        #endif
        let minWidth = dynamicTypeSize >= .accessibility2 ? baseMinWidth + 80 : baseMinWidth

        var count = Int(floor(usableWidth / minWidth))
        count = max(1, count)

        // Cap extremely wide layouts to maintain comfortable row widths
        #if os(iOS)
        if horizontalSizeClass == .regular { count = min(count, 4) }
        #else
        count = min(count, 6)
        #endif

        return Array(repeating: GridItem(.flexible(minimum: minWidth), spacing: DesignTokens.Spacing.m), count: count)
    }
    
    private func teamHeaderView(team: Team) -> some View {
        VStack(spacing: DesignTokens.Spacing.l) {
            // Team info
            HStack(spacing: DesignTokens.Spacing.m) {
                TeamAvatarView(team: team, size: 44, font: DesignTokens.Typography.subheadline)
                
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(team.name)
                        .font(DesignTokens.Typography.title2)
                        .fontWeight(.semibold)
                    
                    Text("\(team.memberCount) member\(team.memberCount == 1 ? "" : "s")")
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
        VStack(spacing: 0) {
            // Members toolbar with selection controls
            membersToolbarView(team: team)
            
            // Members list
            if filteredMembers.isEmpty {
                emptyMembersView
            } else {
                membersGridView(team: team)
            }
            
            // Add member buttons (when not in selection mode)
            if !isSelectionMode {
                addMemberButtonsView()
            }
        }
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
                
                #if os(iOS)
                // Selection mode toggle button
                Button(isSelectionMode ? "Cancel" : "Select") {
                    toggleSelectionMode()
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("team.management.select.toggle")
                #endif
            }
            
            // Selection action bar
            if isSelectionMode && !selectedMemberIds.isEmpty {
                HStack(spacing: DesignTokens.Spacing.s) {
                    Button("Remove \(selectedMemberIds.count)") {
                        showingRemoveMembersAlert = true
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("team.management.remove.selected")
                    
                    Spacer()
                }
                .padding()
                .background(.regularMaterial)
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
    }
    
    private func membersGridView(team: Team) -> some View {
        let columns = adaptiveMemberColumns(for: gridWidth)
        return ScrollView {
            LazyVGrid(columns: columns, spacing: DesignTokens.Spacing.m) {
                ForEach(filteredMembers) { member in
                    PersonRowComponent(
                        person: member,
                        style: .row,
                        isSelected: selectedMemberIds.contains(member.id),
                        showSelectionIndicator: isSelectionMode,
                        onTap: {
                            if isSelectionMode { toggleMemberSelection(member.id) }
                        }
                    )
                    .transition(.opacity.combined(with: .scale))
                }
            }
            .padding()
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .onAppear { gridWidth = proxy.size.width }
                        .onChange(of: proxy.size.width) { _, newWidth in
                            gridWidth = newWidth
                        }
                        .allowsHitTesting(false)
                }
                .allowsHitTesting(false)
            )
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
    
    // MARK: - iOS Layout Support (for smaller screens)
    private var iOSCompatibileLayout: some View {
        VStack(spacing: 0) {
            if let team = selectedTeam {
                // Team header on iOS
                teamHeaderView(team: team)
                
                // Members content on iOS
                membersContentView(team: team)
            } else {
                // No team selected on iOS - show teams list instead
                VStack(spacing: DesignTokens.Spacing.l) {
                    Text("Select a Team")
                        .font(DesignTokens.Typography.title2)
                        .fontWeight(.semibold)
                    
                    Text("Choose a team to manage its members.")
                        .font(DesignTokens.Typography.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    // Simplified teams list for iOS
                    ScrollView {
                        LazyVStack(spacing: DesignTokens.Spacing.s) {
                            ForEach(filteredTeams) { team in
                                Button(action: {
                                    withAnimation(reduceMotion ? nil : DesignTokens.Animation.standard) {
                                        selectedTeam = team
                                    }
                                }) {
                                    HStack(spacing: DesignTokens.Spacing.m) {
                                        TeamAvatarView(team: team, size: 32, font: DesignTokens.Typography.caption)
                                        
                                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                                            Text(team.name)
                                                .font(DesignTokens.Typography.subheadline)
                                                .fontWeight(.medium)
                                                .foregroundColor(.primary)
                                            
                                            Text(team.teamDescription ?? "")
                                                .font(DesignTokens.Typography.caption)
                                                .foregroundColor(.secondary)
                                                .lineLimit(2)
                                        }
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(DesignTokens.Spacing.m)
                                    .background(.regularMaterial)
                                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color.secondary.opacity(0.1))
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
