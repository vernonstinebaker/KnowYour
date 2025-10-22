import SwiftUI
import SwiftData
import KnowYourCore
import os.log
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

// MARK: - Adaptive Team Management Entry Point
struct TeamManagementView: View {
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "TeamManagementView")
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        Group {
            #if os(macOS)
            TeamManagementSplitView()
            #else
            if horizontalSizeClass == .regular {
                TeamManagementSplitView()
            } else {
                TeamManagementStackView()
            }
            #endif
        }
        .onAppear {
            logger.info("TeamManagementView appeared")
        }
        .accessibilityIdentifier("team.management.root")
        .navigationTitle("Manage Teams")
    }
}

// MARK: - Split (macOS + iPad regular)
private struct TeamManagementSplitView: View {
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var personService: PersonService

    @State private var searchText = ""
    @State private var displayedTeams: [Team] = []
    @State private var selectedTeamId: UUID?

    @State private var showingAddTeamSheet = false
    @State private var showingArchivedTeamsView = false

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            if let id = selectedTeamId, teamService.team(for: id) != nil {
                TeamMembersDetailView(teamId: id)
            } else {
                selectTeamPlaceholder
            }
        }
        .onAppear { updateDisplayedTeams(); if selectedTeamId == nil { selectedTeamId = teamService.selectedTeamId ?? displayedTeams.first?.id } }
        .onChange(of: searchText) { updateDisplayedTeams() }
        .onChange(of: teamService.teams) { updateDisplayedTeams() }
        .onChange(of: selectedTeamId) { _, newId in if teamService.selectedTeamId != newId { teamService.selectTeam(id: newId) } }
        .onChange(of: teamService.selectedTeamId) { _, newId in if selectedTeamId != newId { selectedTeamId = newId } }
        .sheet(isPresented: $showingAddTeamSheet) {
            AddTeamView { newTeam in
                teamService.addTeam(newTeam)
                selectedTeamId = newTeam.id
                teamService.selectTeam(id: newTeam.id)
            }
        }
        .sheet(isPresented: $showingArchivedTeamsView) {
            ArchivedTeamsView()
                .environmentObject(teamService)
                .frame(minWidth: 500, idealWidth: 600, maxWidth: 800, minHeight: 400, idealHeight: 500, maxHeight: 700)
        }
    }

    private var sidebar: some View {
        VStack(spacing: 0) {
            if !displayedTeams.isEmpty {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search teams…", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(.horizontal, DesignTokens.Spacing.m)
                .padding(.vertical, DesignTokens.Spacing.s)
            }
            if displayedTeams.isEmpty {
                EmptyStateComponent(configuration: .managementNoTeams())
            } else {
                teamList
            }

            Divider()
            VStack(spacing: 0) {
                Button { showingAddTeamSheet = true } label: {
                    HStack { Image(systemName: "plus"); Text("Add Team") }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.regularMaterial)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("team.management.add.team")

                Divider()

                Button { showingArchivedTeamsView = true } label: {
                    HStack { Image(systemName: "archivebox"); Text("View Archived Teams") }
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

    private var teamList: some View {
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

    private var selectTeamPlaceholder: some View {
        VStack(spacing: DesignTokens.Spacing.l) {
            Image(systemName: "person.3")
                .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, dynamicTypeSize: .large))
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
        .background(.clear)
    }

    private func updateDisplayedTeams() {
        let teams = teamService.teams
        if searchText.isEmpty {
            displayedTeams = teams.sorted { $0.name < $1.name }
        } else {
            displayedTeams = teams.filter { $0.name.localizedCaseInsensitiveContains(searchText) }.sorted { $0.name < $1.name }
        }
    }
}

// MARK: - Stack (iPhone compact)
private struct TeamManagementStackView: View {
    @EnvironmentObject private var teamService: TeamService

    @State private var searchText = ""
    @State private var displayedTeams: [Team] = []

    @State private var showingAddTeamSheet = false
    @State private var showingArchivedTeamsView = false

    var body: some View {
        List {
            if !displayedTeams.isEmpty {
                Section {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)
                        TextField("Search teams…", text: $searchText)
                            .textFieldStyle(.plain)
                    }
                }
            }
            Section {
                ForEach(displayedTeams) { team in
                    NavigationLink {
                        TeamMembersDetailView(teamId: team.id)
                    } label: {
                        HStack(spacing: DesignTokens.Spacing.m) {
                            TeamAvatarView(team: team, size: 32, font: DesignTokens.Typography.caption)
                            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                                Text(team.name)
                                    .font(DesignTokens.Typography.subheadline)
                                    .fontWeight(.medium)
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
                        .accessibilityLabel("Open \(team.name) team")
                    }
                }
            }

            Section {
                Button { showingAddTeamSheet = true } label: {
                    HStack { Image(systemName: "plus"); Text("Add Team") }
                }
                .accessibilityIdentifier("team.management.add.team")

                Button { showingArchivedTeamsView = true } label: {
                    HStack { Image(systemName: "archivebox"); Text("View Archived Teams") }
                }
                .accessibilityIdentifier("team.management.view.archived")
            }
        }
        .onAppear { updateDisplayedTeams() }
        .onChange(of: searchText) { updateDisplayedTeams() }
        .onChange(of: teamService.teams) { updateDisplayedTeams() }
        .sheet(isPresented: $showingAddTeamSheet) {
            AddTeamView { newTeam in
                teamService.addTeam(newTeam)
            }
        }
        .sheet(isPresented: $showingArchivedTeamsView) {
            ArchivedTeamsView()
                .environmentObject(teamService)
        }
    }

    private func updateDisplayedTeams() {
        let teams = teamService.teams
        if searchText.isEmpty {
            displayedTeams = teams.sorted { $0.name < $1.name }
        } else {
            displayedTeams = teams.filter { $0.name.localizedCaseInsensitiveContains(searchText) }.sorted { $0.name < $1.name }
        }
    }
}

// MARK: - Members Detail (shared)
private struct TeamMembersDetailView: View {
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var personService: PersonService

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.dismiss) private var dismiss
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    let teamId: UUID

    @State private var isEditingTeam: Bool = false
    @State private var memberSearchText = ""
    @State private var selectedMemberIds: Set<UUID> = []
    @State private var isSelectionMode = false

    @State private var showingRemoveMembersAlert = false
    @State private var showingAddMemberSheet = false
    @State private var showingSelectPersonSheet = false
    @State private var showingDeleteTeamAlert = false

    @State private var teamNameDraft = ""
    @State private var teamDescriptionDraft = ""
    @State private var selectedTeamColor: TeamColor = .blue

    var body: some View {
        Group {
            if let team = teamService.team(for: teamId) {
                VStack(spacing: 0) {
                    header(team: team)
                    membersContent(team: team)
                }
                .onAppear {
                    if teamService.selectedTeamId != teamId { teamService.selectTeam(id: teamId) }
                    syncDrafts(with: team)
                }
                .onChange(of: team) { _, newTeam in
                    syncDrafts(with: newTeam)
                }
            } else {
                VStack(spacing: DesignTokens.Spacing.l) {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundColor(.secondary)
                    Text("Team not found")
                        .font(DesignTokens.Typography.headline)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .sheet(isPresented: $showingAddMemberSheet) {
            if let team = teamService.team(for: teamId) {
                AddPersonView { person in
                    teamService.addPersonToTeam(personId: person.id, teamId: team.id)
                }
            }
        }
        .sheet(isPresented: $showingSelectPersonSheet) {
            if let team = teamService.team(for: teamId) {
                PersonSelectionView(onPersonSelected: { selectedPerson in
                    teamService.addPersonToTeam(personId: selectedPerson.id, teamId: team.id)
                }, teamId: team.id)
            }
        }
        .alert("Archive Team?", isPresented: $showingDeleteTeamAlert) {
            Button("Cancel", role: .cancel) {}
            if let team = teamService.team(for: teamId) {
                Button("Archive", role: .destructive) {
                    teamService.softDeleteTeam(id: team.id)
                    teamService.selectTeam(id: nil)
                    isEditingTeam = false
                    clearDrafts()
                    #if os(iOS)
                    if horizontalSizeClass == .compact {
                        dismiss()
                    }
                    #endif
                }
            }
        } message: {
            Text("This will archive the team and preserve membership history. You can restore it later from Archived Teams.")
        }
        .alert("Remove selected members?", isPresented: $showingRemoveMembersAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Remove", role: .destructive) { removeSelectedMembers() }
        } message: {
            Text("This will remove \(selectedMemberIds.count) selected member\(selectedMemberIds.count == 1 ? "" : "s") from the team. Membership history will be preserved.")
        }
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func header(team: Team) -> some View {
        VStack(spacing: DesignTokens.Spacing.l) {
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
                Button(isEditingTeam ? "Done" : "Edit") { isEditingTeam.toggle() }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("team.management.edit.button")
            }
            if isEditingTeam { editForm(team: team) }
        }
        .padding()
        .background(.regularMaterial)
    }

    private func editForm(team: Team) -> some View {
        VStack(spacing: DesignTokens.Spacing.m) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                Text("Team Color")
                    .font(DesignTokens.Typography.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                HStack(spacing: DesignTokens.Spacing.s) {
                    ForEach(TeamColor.allCases, id: \.self) { color in
                        ColorSelectionView(color: color, isSelected: selectedTeamColor == color) {
                            selectedTeamColor = color
                            team.color = color
                            teamService.updateTeam(team)
                        }
                    }
                    Spacer()
                }
                .padding(.vertical, DesignTokens.Spacing.xs)
            }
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
            HStack {
                Button("Archive Team", role: .destructive) { showingDeleteTeamAlert = true }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("team.management.archive.button")
                Spacer()
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
    }

    private func membersContent(team: Team) -> some View {
        let membersList = members(for: team)
        return VStack(spacing: 0) {
            membersToolbar
            if membersList.isEmpty {
                EmptyStateComponent(configuration: .managementNoMembers(onAddMember: { showingAddMemberSheet = true }))
                    .padding()
            } else {
                membersGrid(team: team, members: membersList)
            }
            if isSelectionMode && !selectedMemberIds.isEmpty {
                removeMembersButton
            } else if !isSelectionMode {
                addMemberButtons
            }
        }
        .searchable(text: $memberSearchText, prompt: "Search members…")
    }

    private var membersToolbar: some View {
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
                Button(isSelectionMode ? "Cancel" : "Select") { toggleSelectionMode() }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("team.management.select.toggle")
            }
        }
        .padding()
    }

    private var addMemberButtons: some View {
        VStack(spacing: DesignTokens.Spacing.s) {
            HStack(spacing: DesignTokens.Spacing.s) {
                Button { showingAddMemberSheet = true } label: {
                    HStack { Image(systemName: "person.badge.plus"); Text("Create New Person") }
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("team.management.add.member.new")
                Button { showingSelectPersonSheet = true } label: {
                    HStack { Image(systemName: "person.2"); Text("Add Existing Person") }
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("team.management.add.member.existing")
            }
        }
        .padding()
    }

    private var removeMembersButton: some View {
        VStack(spacing: DesignTokens.Spacing.s) {
            Button("Remove \(selectedMemberIds.count) Member\(selectedMemberIds.count == 1 ? "" : "s")") {
                showingRemoveMembersAlert = true
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("team.management.remove.selected")
        }
        .padding()
    }

    private func membersGrid(team: Team, members: [Person]) -> some View {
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

    private func members(for team: Team) -> [Person] {
        let ids = teamService.getTeamMembers(teamId: team.id)
        let all = personService.people.filter { ids.contains($0.id) }
        if memberSearchText.isEmpty { return all }
        return all.filter { $0.fullName.localizedCaseInsensitiveContains(memberSearchText) }
    }

    private func toggleSelectionMode() {
        isSelectionMode.toggle()
        if !isSelectionMode { selectedMemberIds.removeAll() }
    }

    private func toggleMemberSelection(_ personId: UUID) {
        if selectedMemberIds.contains(personId) { selectedMemberIds.remove(personId) } else { selectedMemberIds.insert(personId) }
    }

    private func removeSelectedMembers() {
        guard let team = teamService.team(for: teamId) else { return }
        for memberId in selectedMemberIds { teamService.removePersonFromTeam(personId: memberId, teamId: team.id) }
        selectedMemberIds.removeAll(); isSelectionMode = false
    }

    private func syncDrafts(with team: Team) {
        teamNameDraft = team.name
        teamDescriptionDraft = team.teamDescription ?? ""
        selectedTeamColor = team.color
    }

    private func clearDrafts() {
        teamNameDraft = ""
        teamDescriptionDraft = ""
    }
}

// MARK: - Color Selection Component (shared)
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
                            .font(DesignTokens.Typography.scaledSystem(size: 12, weight: .bold, dynamicTypeSize: dynamicTypeSize))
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
