import SwiftUI
import SwiftData
import KnowYourCore
import os.log

#if os(iOS)
import UIKit
#endif

/// Main view displaying the team members in a grid layout
struct TeamGridView: View {
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "TeamGridView")
    
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    
    @State private var selectedPerson: Person?
    @State private var showingAddPerson = false
    @State private var showingSettings = false
    @State private var selectedTeam: Team?
    @State private var searchText = ""
    
    private let columns = [
        GridItem(.adaptive(minimum: 160), spacing: 16)
    ]
    
    // Filtered people based on selected team and search text
    private var filteredPeople: [Person] {
        var people = personService.people
        
        // Filter by selected team
        if let selectedTeam = selectedTeam {
            let teamMemberIds = teamService.getTeamMembers(teamId: selectedTeam.id)
            people = people.filter { teamMemberIds.contains($0.id) }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            people = people.filter { person in
                person.displayName.localizedCaseInsensitiveContains(searchText) ||
                person.currentTitle.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return people
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Team selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        // "All Teams" button
                        Button("All Teams") {
                            selectedTeam = nil
                        }
                        .font(.subheadline)
                        .foregroundColor(selectedTeam == nil ? .white : .primary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(selectedTeam == nil ? Color.accentColor : Color.secondary.opacity(0.2))
                        )
                        
                        // Team buttons
                        ForEach(teamService.teams) { team in
                            Button(team.name) {
                                selectedTeam = team
                            }
                            .font(.subheadline)
                            .foregroundColor(selectedTeam?.id == team.id ? .white : .primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(selectedTeam?.id == team.id ? team.color : Color.secondary.opacity(0.2))
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 8)
                
                if filteredPeople.isEmpty {
                    // Empty state
                    VStack(spacing: 20) {
                        Image(systemName: "person.3.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        
                        VStack(spacing: 8) {
                            Text("No Team Members")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            Text(searchText.isEmpty ? "Add your first team member to get started" : "No members match your search")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        
                        if searchText.isEmpty {
                            Button("Add Team Member") {
                                showingAddPerson = true
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    .padding()
                    Spacer()
                } else {
                    // Team grid
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(filteredPeople) { person in
                                PersonCard(person: person) {
                                    selectedPerson = person
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("KnowYourTeam")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search team members")
            #if os(iOS)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    VStack(spacing: 2) {
                        Button {
                            showingSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .font(.title2)
                                .foregroundColor(.primary)
                        }
                        Text("Settings")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    VStack(spacing: 2) {
                        Button {
                            showingAddPerson = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.title2)
                                .foregroundColor(.primary)
                        }
                        Text("Add")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
#else
            .toolbar {
                ToolbarItem {
                    VStack(spacing: 2) {
                        Button {
                            showingSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .foregroundColor(.primary)
                        }
                        Text("Settings")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                ToolbarItem {
                    VStack(spacing: 2) {
                        Button {
                            showingAddPerson = true
                        } label: {
                            Image(systemName: "plus")
                                .foregroundColor(.primary)
                        }
                        Text("Add")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
#endif
            .sheet(isPresented: $showingAddPerson) {
                AddPersonView { person in
                    Task {
                        try await personService.savePerson(person)
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(item: $selectedPerson) { person in
                PersonDetailView(person: person)
            }
            #if DEBUG
            .task {
                await SampleDataProvider.loadSampleDataIfNeeded(
                    personService: personService,
                    teamService: teamService
                )
            }
            #endif
        }
    }
}

// MARK: - Preview
#Preview {
    let schema = Schema([
        Person.self,
        Team.self,
        AppSettings.self
    ] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    
    let persistenceService = InMemoryPersistenceService()
    let personService = PersonService(persistenceService: persistenceService)
    let teamService = TeamService(container: container)
    let settingsService = SettingsService(persistenceService: persistenceService)
    
    TeamGridView()
        .environmentObject(personService)
        .environmentObject(teamService)
        .environmentObject(settingsService)
}
