import SwiftUI
import KnowYourCore

/// View for selecting an existing person to add to a team
struct PersonSelectionView: View {
    let onPersonSelected: (Person) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var personService: PersonService
    
    @State private var searchText = ""
    @State private var isLoading = false
    @State private var people: [Person] = []
    
    private var filteredPeople: [Person] {
        if searchText.isEmpty {
            return people
        } else {
            return people.filter { person in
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
                    PersonRowComponent(
                        person: person,
                        style: .row,
                        isSelected: false,
                        showSelectionIndicator: false,
                        onTap: {
                            onPersonSelected(person)
                            dismiss()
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
    let personService = PersonService(persistenceService: InMemoryPersistenceService())
    return PersonSelectionView { _ in }
        .environmentObject(personService)
}
