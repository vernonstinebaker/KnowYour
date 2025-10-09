import SwiftUI
import SwiftData
import KnowYourCore
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// New full-screen team management view with adaptive layout.
/// Replaces TeamManagementSheet/Section for better screen utilization on macOS/iPadOS.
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
    @State private var selectedMember: Person?
    @State private var showingAddTeam = false
    @State private var showingAddMember = false
    @State private var isEditing = false
    @State private var isLoading = true
    @State private var errorMessages: [String] = []
    @State private var teamNameDraft = ""
    @State private var teamDescriptionDraft = ""
    @State private var teamColorDraft: Color = .blue
    
    // Computed
    private var filteredTeams: [Team] {
        if searchText.isEmpty {
            return teamService.teams.sorted { $0.name < $1.name }
        } else {
            return teamService.teams.filter { $0.name.localizedCaseInsensitiveContains(searchText) }.sorted { $0.name < $1.name }
        }
    }
    
    private var filteredMembers: [Person] {
        guard let team = selectedTeam else { return [] }
        let members = personService.people.filter { $0.teamId == team.id }
        if searchText.isEmpty {
            return members
        } else {
            return members.filter { $0.fullName.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationStack {
            // Root identifier for UI tests
            Color.clear.accessibilityIdentifier("team.management.root")
            ScrollView {
                ViewThatFits(in: .horizontal) {
                    if horizontalSizeClass == .regular {
                        leftRightLayout
                    } else {
                        scrollingLayout
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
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
                ToolbarItem(placement: .primaryAction) {
                    Button(isEditing ? "Done" : "Edit") {
                        isEditing.toggle()
                    }
                }
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    if selectedTeam == nil && !isEditing {
                        Button("Add Team") {
                            showingAddTeam = true
                        }
                    } else if selectedTeam != nil {
                        Button("Add Member") {
                            showingAddMember = true
                        }
                    }
                }
                #else
                ToolbarItem(placement: .automatic) {
                    if selectedTeam == nil && !isEditing {
                        Button("Add Team") {
                            showingAddTeam = true
                        }
                    } else if selectedTeam != nil {
                        Button("Add Member") {
                            showingAddMember = true
                        }
                    }
                }
                #endif
            }
            .sheet(isPresented: $showingAddTeam) {
                // TODO: Implement AddTeamView integration
                AddTeamView { newTeam in
                    teamService.addTeam(newTeam)
                    selectedTeam = newTeam
                }
            }
             .sheet(isPresented: $showingAddMember) {
                // TODO: Implement AddMembersToTeamView or similar
                if let team = selectedTeam {
                    // Placeholder for add member - use existing AddPersonView or implement selector
                    AddPersonView { person in
                        teamService.addPersonToTeam(personId: person.id, teamId: team.id)
                    }
                } else {
                    Text("Select a team first")
                }
            }
            .onAppear {
                isLoading = false
            }
            .onChange(of: selectedTeam) { _, newValue in
                if let newTeam = newValue {
                    // Sync drafts with selected team
                    teamNameDraft = newTeam.name
                    teamDescriptionDraft = newTeam.teamDescription ?? ""
                    teamColorDraft = newTeam.color.color
                }
            }
            .overlay {
                if isLoading {
                    ProgressView("Loading teams...")
                        .progressViewStyle(.circular)
                }
            }
            .alert("Error", isPresented: .constant(!errorMessages.isEmpty)) {
                Button("OK") { errorMessages = [] }
            } message: {
                Text(errorMessages.joined(separator: "\n"))
            }
        }
        .task {
            // Load teams if needed - using public method
            teamService.loadTeams()
        }
    }
    
    // MARK: - Layouts
    // MARK: - Adaptive Layouts
    private var leftRightLayout: some View {
        HStack(spacing: DesignTokens.Spacing.l) {
            if selectedTeam != nil {
                memberCardsColumn
                    .frame(minWidth: 400)
                teamDetailsColumn
                    .frame(minWidth: 300)
            } else {
                teamsColumn
                    .frame(minWidth: 400)
                Text("Select a team to manage members")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .frame(minWidth: 300)
            }
        }
    }
    
    private var scrollingLayout: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
            if selectedTeam != nil {
                memberCardsSection
                teamDetailsSection
            } else {
                teamsSection
            }
        }
    }
    
    // MARK: - Teams Section (No selected team)
    private var teamsSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
            Text("Teams")
                .font(DesignTokens.Typography.title2)
                .fontWeight(.semibold)
            
            if filteredTeams.isEmpty {
                EmptyStateView(
                    icon: "person.3",
                    title: "No Teams",
                    message: "Create your first team to get started.",
                    actionText: "Add Team",
                    action: { showingAddTeam = true }
                )
                .accessibilityIdentifier("team.management.teams.empty")
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: DesignTokens.Spacing.m), count: 2), spacing: DesignTokens.Spacing.m) {
                    ForEach(filteredTeams) { team in
                        Button(action: { 
                            withAnimation(reduceMotion ? nil : DesignTokens.Animation.standard) {
                                selectedTeam = team
                            }
                        }) {
                            VStack(spacing: DesignTokens.Spacing.s) {
                                TeamAvatarView(team: team, size: 60, font: DesignTokens.Typography.headline)
                                Text(team.name)
                                    .font(DesignTokens.Typography.subheadline)
                                    .fontWeight(.medium)
                                Text(team.teamDescription ?? "")
                                    .font(DesignTokens.Typography.caption)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                            .frame(maxWidth: .infinity, minHeight: 120)
                            .padding(DesignTokens.Spacing.m)
                            .background(.regularMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
                            .overlay(
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .stroke(selectedTeam?.id == team.id ? Color.accentColor.opacity(0.5) : Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
                            )
                            .cardShadow()
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("team.management.team.select.\(team.id)")
                        .accessibilityLabel("Select \(team.name) team")
                        .accessibilityAddTraits(selectedTeam?.id == team.id ? .isSelected : [])
                        .transition(.opacity.combined(with: .scale))
                    }
                }
                .animation(reduceMotion ? nil : DesignTokens.Animation.standard, value: selectedTeam)
                .accessibilityIdentifier("team.management.teams.grid")
            }
        }
        .padding(DesignTokens.Spacing.l)
    }
    
    private var teamsColumn: some View {
        ScrollView {
            teamsSection
        }
    }
    
    // MARK: - Member Cards Section (Selected team)
    private var memberCardsSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
            HStack {
                Text("Members (\(filteredMembers.count))")
                    .font(DesignTokens.Typography.title2)
                    .fontWeight(.semibold)
                Spacer()
                // Search uses global searchText for consistency
            }
            
            if filteredMembers.isEmpty {
                EmptyStateView(
                    icon: "person",
                    title: "No Members",
                    message: "Add your first team member.",
                    actionText: "Add Member",
                    action: { showingAddMember = true }
                )
                .accessibilityIdentifier("team.management.members.empty")
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: DesignTokens.Spacing.m), count: horizontalSizeClass == .regular ? 3 : 2), spacing: DesignTokens.Spacing.m) {
                    ForEach(filteredMembers) { member in
                        MemberCard(
                            person: member,
                            isSelected: selectedMember?.id == member.id,
                            onTap: { 
                                withAnimation(reduceMotion ? nil : DesignTokens.Animation.standard) {
                                    selectedMember = member
                                }
                            }
                        )
                        .transition(.opacity.combined(with: .scale))
                    }
                }
                .animation(reduceMotion ? nil : DesignTokens.Animation.standard, value: selectedMember)
                .accessibilityIdentifier("team.management.members.grid")
            }
        }
        .padding(DesignTokens.Spacing.l)
    }
    
    private var memberCardsColumn: some View {
        ScrollView {
            memberCardsSection
        }
    }
    
    // MARK: - Team Details Section
    private var teamDetailsSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
            Text("Team Details")
                .font(DesignTokens.Typography.title2)
                .fontWeight(.semibold)
            
            if selectedTeam != nil {
                // Name editing
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                    Text("Name")
                        .font(DesignTokens.Typography.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                    TextField("Team name", text: $teamNameDraft)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: teamNameDraft) { _, newValue in
                            if let team = selectedTeam {
                                team.name = newValue
                                teamService.updateTeam(team)
                            }
                        }
                        .accessibilityIdentifier("team.management.details.name")
                }
                
                // Color picker
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                    Text("Color")
                        .font(DesignTokens.Typography.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                    ColorPicker("Team color", selection: $teamColorDraft)
                        .onChange(of: teamColorDraft) { _, newValue in
                            if let team = selectedTeam {
                                // Map Color to TeamColor enum - find matching color or use default
                                let teamColor = TeamColor.allCases.first { $0.color == newValue } ?? .blue
                                team.color = teamColor
                                teamService.updateTeam(team)
                            }
                        }
                        .accessibilityIdentifier("team.management.details.color")
                }
                
                // Description
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                    Text("Description")
                        .font(DesignTokens.Typography.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                    TextField("Team description (optional)", text: $teamDescriptionDraft, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(3...5)
                        .onChange(of: teamDescriptionDraft) { _, newValue in
                            if let team = selectedTeam {
                                team.teamDescription = newValue.isEmpty ? nil : newValue
                                teamService.updateTeam(team)
                            }
                        }
                        .accessibilityIdentifier("team.management.details.description")
                }
                
                // Actions
                VStack(spacing: DesignTokens.Spacing.m) {
                    HStack(spacing: DesignTokens.Spacing.m) {
                        Button("Add Member") {
                            showingAddMember = true
                        }
                        .buttonStyle(.borderedProminent)
                        
                        if let member = selectedMember {
                            Button("Remove \(member.fullName)", role: .destructive) {
                                if let teamId = member.teamId {
                                    teamService.removePersonFromTeam(personId: member.id, teamId: teamId)
                                    selectedMember = nil
                                }
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
                .padding(.top, DesignTokens.Spacing.m)
            } else {
                Text("Select a team to edit details")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.secondary)
            }
        }
        .padding(DesignTokens.Spacing.l)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
        .cardShadow()
    }
    
    private var teamDetailsColumn: some View {
        ScrollView {
            teamDetailsSection
        }
    }
    
    // MARK: - Subviews
    private struct MemberCard: View {
        let person: Person
        let isSelected: Bool
        let onTap: () -> Void
        
        @Environment(\.dynamicTypeSize) private var dynamicTypeSize
        @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
        
        var body: some View {
            Button(action: onTap) {
                HStack(spacing: DesignTokens.Spacing.m) {
                    // Profile image
                    Group {
                        if let imageData = person.profileImageData {
                            #if canImport(UIKit)
                            if let uiImage = UIImage(data: imageData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 60, height: 60)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.circle")
                                    .font(.system(size: 60))
                                    .foregroundColor(.secondary)
                                    .frame(width: 60, height: 60)
                            }
                            #elseif canImport(AppKit)
                            if let nsImage = NSImage(data: imageData) {
                                Image(nsImage: nsImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 60, height: 60)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.circle")
                                    .font(.system(size: 60))
                                    .foregroundColor(.secondary)
                                    .frame(width: 60, height: 60)
                            }
                            #endif
                        } else {
                            Image(systemName: "person.circle")
                                .font(.system(size: 60))
                                .foregroundColor(.secondary)
                                .frame(width: 60, height: 60)
                        }
                    }
                    .overlay(Circle().stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 1))
                    
                    // Name and title
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                        Text(person.fullName)
                            .font(DesignTokens.Typography.body)
                            .fontWeight(.medium)
                        if !person.currentTitle.isEmpty {
                            Text(person.currentTitle)
                                .font(DesignTokens.Typography.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.accentColor)
                    }
                }
                .padding(DesignTokens.Spacing.m)
                .frame(maxWidth: .infinity)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                        .stroke(
                            isSelected ? Color.accentColor.opacity(0.5) : Color.white.opacity(DesignTokens.Opacity.glassStroke),
                            lineWidth: 0.5
                        )
                )
                .cardShadow()
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("team.management.member.\(person.id)")
            .accessibilityLabel("\(person.fullName), \(person.currentTitle.isEmpty ? "No title" : person.currentTitle)")
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityElement(children: .combine)
        }
    }
    
    // MARK: - Empty State (Reusing from EmptyStateViews if available, or inline)
    private struct EmptyStateView: View {
        let icon: String
        let title: String
        let message: String
        let actionText: String?
        let action: (() -> Void)?
        
        @Environment(\.dynamicTypeSize) private var dynamicTypeSize
        
        var body: some View {
            VStack(spacing: DesignTokens.Spacing.m) {
                Image(systemName: icon)
                    .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, for: dynamicTypeSize))
                    .foregroundColor(.secondary)
                
                Text(title)
                    .font(DesignTokens.Typography.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(message)
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                if let actionText = actionText, let action = action {
                    Button(actionText) {
                        action()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(DesignTokens.Spacing.xl)
            .frame(maxWidth: .infinity)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                    .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
            )
            .cardShadow()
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
