import SwiftUI
import SwiftData
import KnowYourCore

/// View for managing team membership - adding and removing team members
struct TeamMembershipView: View {
    let team: Team
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var personService: PersonService
    @Environment(\.dismiss) private var dismiss
    
    // Accessibility environment variables
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var searchText = ""
    @State private var showingAddMembers = false
    @State private var memberToRemove: Person?
    @State private var showingRemoveConfirmation = false
    
    // Current team members
    private var teamMembers: [Person] {
        let memberIds = teamService.getTeamMembers(teamId: team.id)
        return personService.people.filter { memberIds.contains($0.id) }
            .sorted { $0.firstName < $1.firstName }
    }
    
    // People who can be added to the team (not already members)
    private var availablePeople: [Person] {
        let memberIds = Set(teamService.getTeamMembers(teamId: team.id))
        return personService.people.filter { !memberIds.contains($0.id) }
            .sorted { $0.firstName < $1.firstName }
    }
    
    // Filtered members based on search
    private var filteredMembers: [Person] {
        if searchText.isEmpty {
            return teamMembers
        } else {
            return teamMembers.filter {
                $0.firstName.localizedCaseInsensitiveContains(searchText) ||
                $0.lastName.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Team header info
                teamHeaderSection
                
                // Main content
                if filteredMembers.isEmpty {
                    if searchText.isEmpty {
                        emptyState
                    } else {
                        searchEmptyState
                    }
                } else {
                    membersList
                }
            }
            .navigationTitle("Team Members")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .searchable(text: $searchText, prompt: "Search members...")
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(DesignTokens.Typography.body)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !availablePeople.isEmpty {
                        Button("Add Members") {
                            showingAddMembers = true
                        }
                        .font(DesignTokens.Typography.body)
                    }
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
                    if !availablePeople.isEmpty {
                        Button("Add Members") {
                            showingAddMembers = true
                        }
                        .buttonStyle(.plain)
                    }
                }
                #endif
            }
        }
        .sheet(isPresented: $showingAddMembers) {
            AddMembersToTeamView(
                team: team,
                availablePeople: availablePeople,
                onAddMembers: { personIds in
                    for personId in personIds {
                        teamService.addPersonToTeam(personId: personId, teamId: team.id)
                    }
                }
            )
        }
        .confirmationDialog(
            "Remove Member",
            isPresented: $showingRemoveConfirmation,
            presenting: memberToRemove
        ) { member in
            Button("Remove \(member.firstName) \(member.lastName)", role: .destructive) {
                removeMember(member)
            }
            Button("Cancel", role: .cancel) {
                memberToRemove = nil
            }
        } message: { member in
            Text("Are you sure you want to remove \(member.firstName) \(member.lastName) from the team '\(team.name)'?")
        }
        #if os(macOS)
        .frame(minWidth: 500, minHeight: 600)
        #endif
    }
    
    // MARK: - Team Header Section
    @ViewBuilder
    private var teamHeaderSection: some View {
        VStack(spacing: DesignTokens.Spacing.m) {
            HStack(spacing: DesignTokens.Spacing.m) {
                TeamAvatarView(team: team, size: 48, font: .title3.weight(.semibold))
                
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(team.name)
                        .font(DesignTokens.Typography.title3)
                        .fontWeight(.semibold)
                    
                    if let description = team.teamDescription, !description.isEmpty {
                        Text(description)
                            .font(DesignTokens.Typography.body)
                            .foregroundColor(.secondary)
                    }
                    
                    Text("\(teamMembers.count) members")
                        .font(DesignTokens.Typography.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(.horizontal, DesignTokens.Spacing.l)
            .padding(.vertical, DesignTokens.Spacing.m)
            .background(.regularMaterial)
        }
    }
    
    // MARK: - Members List
    @ViewBuilder
    private var membersList: some View {
        List {
            ForEach(filteredMembers) { member in
                MemberRowView(
                    person: member,
                    onRemove: { confirmRemove(member) }
                )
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
        VStack(spacing: DesignTokens.Spacing.xxxl) {
            Spacer()
            
            Image(systemName: "person.3.fill")
                .font(DesignTokens.Typography.scaledSystem(size: 64, weight: .regular, for: dynamicTypeSize))
                .foregroundColor(.secondary)
            
            VStack(spacing: DesignTokens.Spacing.s) {
                Text("No Members")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("This team doesn't have any members yet. Add people to this team to get started.")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, DesignTokens.Spacing.xxxl)
            }
            
            if !availablePeople.isEmpty {
                Button("Add Members") {
                    showingAddMembers = true
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .accessibilityHint("Opens sheet to add people to this team")
                .animation(reduceMotion ? nil : .default, value: showingAddMembers)
            }
            
            Spacer()
        }
        .padding(.horizontal, DesignTokens.Spacing.l)
    }
    
    @ViewBuilder
    private var searchEmptyState: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            Spacer()
            
            Image(systemName: "magnifyingglass")
                .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, for: dynamicTypeSize))
                .foregroundColor(.secondary)
            
            VStack(spacing: DesignTokens.Spacing.s) {
                Text("No Results")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("No team members match '\(searchText)'")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.secondary)
                    .accessibilityLabel("No team members found matching \(searchText)")
            }
            
            Spacer()
        }
        .padding(.horizontal, DesignTokens.Spacing.l)
    }
    
    // MARK: - Helper Functions
    private func confirmRemove(_ member: Person) {
        memberToRemove = member
        showingRemoveConfirmation = true
    }
    
    private func removeMember(_ member: Person) {
        teamService.removePersonFromTeam(personId: member.id, teamId: team.id)
        memberToRemove = nil
    }
}

// MARK: - Member Row View
private struct MemberRowView: View {
    let person: Person
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: DesignTokens.Spacing.m) {
            // Profile image placeholder
            Circle()
                .fill(.regularMaterial)
                .frame(width: 40, height: 40)
                .overlay {
                    Text(person.initials)
                        .font(DesignTokens.Typography.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                }
            
            // Person info
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text("\(person.firstName) \(person.lastName)")
                    .font(DesignTokens.Typography.body)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                if !person.currentEmployment.isEmpty,
                   let employment = person.currentEmployment.first {
                    Text(employment.roleTitle)
                        .font(DesignTokens.Typography.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            // Remove button
            Button(role: .destructive) { onRemove() } label: {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.red)
            }
            .buttonStyle(.borderless)
            .accessibilityIdentifier("member.remove.\(person.id)")
            .accessibilityLabel("Remove \(person.firstName) \(person.lastName) from team")
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Team member: \(person.firstName) \(person.lastName)")
    }
}

// MARK: - Add Members View
private struct AddMembersToTeamView: View {
    let team: Team
    let availablePeople: [Person]
    let onAddMembers: ([UUID]) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    @State private var selectedPeople: Set<UUID> = []
    @State private var searchText = ""
    
    // Filtered people based on search
    private var filteredPeople: [Person] {
        if searchText.isEmpty {
            return availablePeople
        } else {
            return availablePeople.filter {
                $0.firstName.localizedCaseInsensitiveContains(searchText) ||
                $0.lastName.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if filteredPeople.isEmpty {
                    if searchText.isEmpty {
                        noAvailablePeopleEmptyState
                    } else {
                        searchEmptyState
                    }
                } else {
                    availablePeopleList
                }
            }
            .navigationTitle("Add to \(team.name)")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .searchable(text: $searchText, prompt: "Search people...")
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(DesignTokens.Typography.body)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add (\(selectedPeople.count))") {
                        onAddMembers(Array(selectedPeople))
                        dismiss()
                    }
                    .font(DesignTokens.Typography.body)
                    .disabled(selectedPeople.isEmpty)
                }
                #else
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Button("Add (\(selectedPeople.count))") {
                        onAddMembers(Array(selectedPeople))
                        dismiss()
                    }
                    .disabled(selectedPeople.isEmpty)
                }
                #endif
            }
        }
        #if os(macOS)
        .frame(minWidth: 400, minHeight: 500)
        #endif
    }
    
    @ViewBuilder
    private var availablePeopleList: some View {
        List {
            ForEach(filteredPeople) { person in
                SelectableMemberRowView(
                    person: person,
                    isSelected: selectedPeople.contains(person.id),
                    onToggle: {
                        if selectedPeople.contains(person.id) {
                            selectedPeople.remove(person.id)
                        } else {
                            selectedPeople.insert(person.id)
                        }
                    }
                )
            }
        }
        #if os(iOS)
        .listStyle(.insetGrouped)
        #else
        .listStyle(.sidebar)
        #endif
    }
    
    @ViewBuilder
    private var noAvailablePeopleEmptyState: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            Spacer()
            
            Image(systemName: "person.3.sequence.fill")
                .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, for: dynamicTypeSize))
                .foregroundColor(.secondary)
            
            VStack(spacing: DesignTokens.Spacing.s) {
                Text("All People Assigned")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("Everyone is already a member of this team.")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
        .padding(.horizontal, DesignTokens.Spacing.l)
    }
    
    @ViewBuilder
    private var searchEmptyState: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            Spacer()
            
            Image(systemName: "magnifyingglass")
                .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, for: dynamicTypeSize))
                .foregroundColor(.secondary)
            
            VStack(spacing: DesignTokens.Spacing.s) {
                Text("No Results")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("No people match '\(searchText)'")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.secondary)
                    .accessibilityLabel("No people found matching \(searchText)")
            }
            
            Spacer()
        }
        .padding(.horizontal, DesignTokens.Spacing.l)
    }
}

// MARK: - Selectable Member Row View
private struct SelectableMemberRowView: View {
    let person: Person
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: DesignTokens.Spacing.m) {
            // Selection indicator
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isSelected ? .accentColor : .secondary)
                .font(.title3)
            
            // Profile image placeholder
            Circle()
                .fill(.regularMaterial)
                .frame(width: 40, height: 40)
                .overlay {
                    Text(person.initials)
                        .font(DesignTokens.Typography.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                }
            
            // Person info
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text("\(person.firstName) \(person.lastName)")
                    .font(DesignTokens.Typography.body)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                if !person.currentEmployment.isEmpty,
                   let employment = person.currentEmployment.first {
                    Text(employment.roleTitle)
                        .font(DesignTokens.Typography.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onToggle()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(person.firstName) \(person.lastName)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Tap to \(isSelected ? "deselect" : "select") for adding to team")
    }
}

// MARK: - Preview
#Preview("Team Membership - With Members") {
    let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    let persistenceService = InMemoryPersistenceService()
    let personService = PersonService(persistenceService: persistenceService)
    
    // Add sample team and people
    let team = Team(name: "Engineering", color: .blue)
    team.teamDescription = "Software development team"
    teamService.addTeam(team)
    
    let person1 = Person(firstName: "Alice", lastName: "Johnson", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
    let person2 = Person(firstName: "Bob", lastName: "Smith", currentTitle: "Designer", onboardDate: Date(), onboardTitle: "Designer")
    container.mainContext.insert(person1)
    container.mainContext.insert(person2)
    teamService.addPersonToTeam(personId: person1.id, teamId: team.id)
    teamService.addPersonToTeam(personId: person2.id, teamId: team.id)
    
    return TeamMembershipView(team: team)
        .environmentObject(teamService)
        .environmentObject(personService)
}

#Preview("Team Membership - Empty") {
    let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    let persistenceService = InMemoryPersistenceService()
    let personService = PersonService(persistenceService: persistenceService)
    
    // Add sample team (no members)
    let team = Team(name: "Marketing", color: .orange)
    team.teamDescription = "Brand marketing team"
    teamService.addTeam(team)
    
    // Add some available people
    let person1 = Person(firstName: "Carol", lastName: "Davis", currentTitle: "Manager", onboardDate: Date(), onboardTitle: "Manager")
    let person2 = Person(firstName: "David", lastName: "Wilson", currentTitle: "Analyst", onboardDate: Date(), onboardTitle: "Analyst")
    container.mainContext.insert(person1)
    container.mainContext.insert(person2)
    
    return TeamMembershipView(team: team)
        .environmentObject(teamService)
        .environmentObject(personService)
}