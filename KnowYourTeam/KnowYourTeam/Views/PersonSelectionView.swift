import KnowYourCore
import SwiftData
import SwiftUI

/// View for selecting an existing person to add to a team
struct PersonSelectionView: View {
    let onPersonSelected: (Person) -> Void
    /// Optional team context; when provided, exclude people already in that team
    var teamId: UUID?

    @Environment(\.dismiss) private var dismiss
    @Environment(PersonService.self) private var personService
    @Environment(TeamService.self) private var teamService

    @State private var searchText = ""
    @State private var isLoading = false
    @State private var people: [Person] = []

    private var filteredPeople: [Person] {
        // Exclude existing members if teamId provided
        let base: [Person]
        if let teamId {
            let existingIds = Set(teamService.getTeamMembers(teamId: teamId))
            base = people.filter { !existingIds.contains($0.id) }
        } else {
            base = people
        }

        if searchText.isEmpty {
            return base
        } else {
            return base.filter { person in
                person.fullName.localizedCaseInsensitiveContains(searchText) ||
                    person.currentTitle.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if isLoading {
                    ProgressView("Loading people...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if filteredPeople.isEmpty {
                    emptyStateView
                } else {
                    peopleList
                }
            }
            .navigationTitle("Select Person")
            #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
            #endif
                .searchable(text: $searchText, prompt: "Search by name or title...")
                .toolbar {
                    #if os(iOS)
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button("Cancel") { dismiss() }
                        }
                    #else
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { dismiss() }
                        }
                    #endif
                }
        }
        .onAppear {
            loadPeople()
        }
    }

    private var emptyStateView: some View {
        EmptyStateComponent(configuration: .personSearchEmpty(
            searchText: searchText,
            isSearching: !searchText.isEmpty
        ))
        .padding()
    }

    private var peopleList: some View {
        ScrollView {
            LazyVStack(spacing: DesignTokens.Spacing.s) {
                ForEach(filteredPeople) { person in
                    PersonView(
                        person: person,
                        style: .row,
                        isSelected: false,
                        showSelectionIndicator: false,
                        onTap: {
                            onPersonSelected(person)
                        }
                    )
                }
            }
            .padding()
        }
    }

    private func loadPeople() {
        isLoading = true
        Task {
            do {
                let fetchedPeople = try await personService.getAllPeople()
                await MainActor.run {
                    people = fetchedPeople.sorted { $0.fullName < $1.fullName }
                    isLoading = false
                }
            } catch {
                // Handle error - could show error state
                await MainActor.run {
                    people = []
                    isLoading = false
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    let schema = Schema([
        Person.self,
        Team.self,
        TeamMembership.self,
        AppSettings.self,
        Relationship.self,
        Interest.self,
        EmploymentCompany.self,
        EmploymentRole.self,
        Activity.self
    ])
    if let container = try? ModelContainer(
        for: schema,
        configurations: [ModelConfiguration(isStoredInMemoryOnly: true)]
    ) {
        let personService = PersonService(persistenceService: InMemoryPersistenceService())
        let teamService = TeamService(container: container)
        PersonSelectionView { _ in }
            .environment(personService)
            .environment(teamService)
    } else {
        Text("Preview unavailable")
    }
}
