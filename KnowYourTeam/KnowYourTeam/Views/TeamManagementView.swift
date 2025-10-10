import SwiftUI
import SwiftData
import KnowYourCore
import os.log
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Team management view with split layout - team listing/editing left, member management right
struct TeamManagementView: View {
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var personService: PersonService
    @Environment(\.dismiss) private var dismiss
    
    // Accessibility and layout environments
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    
    // State
    @State private var searchText = ""
    @State private var selectedTeam: Team?
    @State private var isEditingTeam: Bool = false
    @State private var isLoading = true
    @State private var errorMessages: [String] = []
    @State private var teamNameDraft = ""
    @State private var teamDescriptionDraft = ""
    @State private var teamColorDraft: Color = .blue
    @State private var showingAddTeamSheet = false
    @State private var showingAddMemberSheet = false
    @State private var showingDeleteTeamAlert = false
    @State private var showingArchivedTeamsView = false
    
    // Multi-select state for member management
    @State private var isSelectionMode = false
    @State private var selectedMemberIds: Set<UUID> = []
    @State private var showingRemoveMembersAlert = false
    
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "TeamManagementView")
    
    var body: some View {
        Group {
            #if os(iOS)
            if horizontalSizeClass == .compact {
                // iOS compact - use scrolling layout
                NavigationStack {
                    iOSCompatibileLayout
                }
            } else {
                // iOS regular - can use split view on iPad
                NavigationSplitView {
                    teamManagementSidebar
                } detail: {
                    memberManagementDetail
                }
            }
            #else
            // macOS - use split view
            NavigationSplitView {
                teamManagementSidebar
            } detail: {
                memberManagementDetail
            }
            #endif
        }
        .navigationTitle("Manage Teams")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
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
        .sheet(isPresented: $showingArchivedTeamsView) {
            ArchivedTeamsView()
                .environmentObject(teamService)
        }
        .onAppear { 
            isLoading = false 
            logger.info("📊 TeamManagementView appeared")
        }
        .onChange(of: selectedTeam) { _, newValue in
            if let newTeam = newValue {
                isEditingTeam = false
                teamNameDraft = newTeam.name
                teamDescriptionDraft = newTeam.teamDescription ?? ""
                teamColorDraft = newTeam.color.color
                selectedMemberIds.removeAll()
                isSelectionMode = false
                logger.info("🎯 Selected team: \(newTeam.name)")
            }
        }
        .alert("Archive Team", isPresented: $showingDeleteTeamAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Archive", role: .destructive) {
                if let team = selectedTeam {
                    teamService.softDeleteTeam(id: team.id)
                    selectedTeam = nil
                }
            }
        } message: {
            Text("Are you sure you want to archive this team? Members will be removed from the team, but the team history will be preserved.")
        }
        .alert("Remove Members", isPresented: $showingRemoveMembersAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Remove", role: .destructive) {
                removeSelectedMembers()
            }
        } message: {
            Text("Are you sure you want to remove \(selectedMemberIds.count) member\(selectedMemberIds.count == 1 ? "" : "s") from this team?")
        }
        .overlay(alignment: .center) {
            if isLoading { ProgressView("Loading teams...").progressViewStyle(.circular) }
        }
        .alert("Error", isPresented: .constant(!errorMessages.isEmpty)) {
            Button("OK") { errorMessages = [] }
        } message: { Text(errorMessages.joined(separator: "\n")) }
        .task { 
            teamService.loadTeams()
            logger.info("🔄 Loading teams for team management")
        }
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
        VStack(spacing: DesignTokens.Spacing.l) {
            Image(systemName: "person.3")
                .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, for: dynamicTypeSize))
                .foregroundColor(.secondary)
            
            Text("No Teams")
                .font(DesignTokens.Typography.title2)
                .fontWeight(.semibold)
            
            Text("Create your first team to get started.")
                .font(DesignTokens.Typography.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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
    private var adaptiveMemberColumns: [GridItem] {
        // Heuristic: derive column count from approximate screen width using size class + platform
        #if os(iOS)
        // On iPhone compact width keep 2 columns; on regular width (iPad landscape) escalate
        let widthClass = horizontalSizeClass
        let count: Int
        switch widthClass {
        case .regular:
            // Further refine with dynamic type size (fewer columns for very large sizes)
            if dynamicTypeSize >= .accessibility2 { count = 2 }
            else if dynamicTypeSize >= .xxxLarge { count = 3 }
            else { count = 4 }
        case .compact: fallthrough
        default:
            count = dynamicTypeSize >= .accessibility2 ? 1 : 2
        }
        #else
        // macOS: allow more columns; adjust with dynamic type.
        let count: Int
        if dynamicTypeSize >= .accessibility3 { count = 2 }
        else if dynamicTypeSize >= .accessibility1 { count = 3 }
        else { count = 5 }
        #endif
        return Array(repeating: GridItem(.flexible(), spacing: DesignTokens.Spacing.m), count: count)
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
                    
                    // Color picker
                    HStack {
                        Text("Color")
                            .font(DesignTokens.Typography.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                            .frame(width: 60, alignment: .leading)
                        
                        ColorPicker("", selection: $teamColorDraft)
                            .labelsHidden()
                            .frame(width: 40)
                            .onChange(of: teamColorDraft) { _, newValue in
                                let teamColor = TeamColor.allCases.first { $0.color == newValue } ?? .blue
                                team.color = teamColor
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
            
            // Add member button (when not in selection mode)
            if !isSelectionMode {
                Button {
                    showingAddMemberSheet = true
                } label: {
                    HStack {
                        Image(systemName: "plus")
                        Text("Add Member")
                    }
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("team.management.add.member")
            }
        }
        .padding()
    }
    
    private var emptyMembersView: some View {
        VStack(spacing: DesignTokens.Spacing.l) {
            Image(systemName: "person.2")
                .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, for: dynamicTypeSize))
                .foregroundColor(.secondary)
            
            Text("No Members")
                .font(DesignTokens.Typography.title3)
                .fontWeight(.semibold)
            
            Text("Add your first team member to get started.")
                .font(DesignTokens.Typography.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Add Member") {
                showingAddMemberSheet = true
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("team.management.add.member.empty")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    private func membersGridView(team: Team) -> some View {
        ScrollView {
            LazyVGrid(columns: adaptiveMemberColumns, spacing: DesignTokens.Spacing.m) {
                ForEach(filteredMembers) { member in
                    MemberRowView(
                        person: member,
                        isSelected: selectedMemberIds.contains(member.id),
                        isSelectionMode: isSelectionMode,
                        onTap: toggleMemberSelection
                    )
                    .transition(.opacity.combined(with: .scale))
                }
            }
            .padding()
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
        
        selectedMemberIds.removeAll()
        isSelectionMode = false
        logger.info("🗑️ Removed \(selectedMemberIds.count) members from team: \(team.name)")
    }

// MARK: - Member Row Component
private struct MemberRowView: View {
        let person: Person
        let isSelected: Bool
        let isSelectionMode: Bool
        let onTap: (UUID) -> Void
        
        @Environment(\.dynamicTypeSize) private var dynamicTypeSize
        @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        
        @State private var isHovered = false
        
        var body: some View {
            Button(action: { onTap(person.id) }) {
                HStack(spacing: DesignTokens.Spacing.s) {
                    // Profile image
                    Group {
                        if let imageData = person.profileImageData {
                            #if canImport(UIKit)
                            if let uiImage = UIImage(data: imageData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 44, height: 44)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.circle")
                                    .font(.system(size: 44))
                                    .foregroundColor(.secondary)
                            }
                            #elseif canImport(AppKit)
                            if let nsImage = NSImage(data: imageData) {
                                Image(nsImage: nsImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 44, height: 44)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.circle")
                                    .font(.system(size: 44))
                                    .foregroundColor(.secondary)
                            }
                            #endif
                        } else {
                            Image(systemName: "person.circle")
                                .font(.system(size: 44))
                                .foregroundColor(.secondary)
                        }
                    }
                    .overlay(Circle().stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.75))
                    
                    // Person info
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                        Text(person.fullName)
                            .font(DesignTokens.Typography.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        if !person.currentTitle.isEmpty {
                            Text(person.currentTitle)
                                .font(DesignTokens.Typography.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                    
                    Spacer()
                    
                    // Selection indicator
                    if isSelectionMode || differentiateWithoutColor {
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .foregroundColor(.accentColor)
                        } else {
                            Image(systemName: "circle")
                                .font(.title3)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(DesignTokens.Spacing.s)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard))
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                        .stroke(
                            isSelected ? Color.accentColor.opacity(DesignTokens.Opacity.selectionStroke)
                            : (isHovered ? Color.accentColor.opacity(DesignTokens.Opacity.selectionStroke * 0.6)
                               : Color.white.opacity(DesignTokens.Opacity.glassStroke)), lineWidth: 0.75
                        )
                )
                .shadow(color: isSelected ? Color.accentColor.opacity(DesignTokens.Opacity.selectionGlow) : .clear, radius: 4)
                .animation(reduceMotion ? nil : DesignTokens.Animation.quick, value: isSelected)
                .animation(reduceMotion ? nil : DesignTokens.Animation.quick, value: isHovered)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("team.management.member.\(person.id)")
            .accessibilityLabel("\(person.fullName)\(person.currentTitle.isEmpty ? "" : ", \(person.currentTitle)")")
            .accessibilityValue(isSelected ? "Selected" : "Not selected")
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityElement(children: .ignore)
            #if os(macOS)
            .onHover { hovering in
                isHovered = hovering
            }
            #endif
        }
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
