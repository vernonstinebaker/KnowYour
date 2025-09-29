import SwiftUI
import SwiftData
import KnowYourCore
import os.log

/// Main view displaying the team members in a grid layout
struct TeamGridView: View {
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "TeamGridView")
    
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    
    @State private var selectedPerson: Person?
    @State private var showingAddPerson = false
    @State private var showingSettings = false
    
    private let columns = [
        GridItem(.adaptive(minimum: 160), spacing: 16)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                if personService.people.isEmpty {
                    // Empty state
                    VStack(spacing: 20) {
                        Image(systemName: "person.3.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        
                        VStack(spacing: 8) {
                            Text("No Team Members")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            Text("Add your first team member to get started")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        
                        Button("Add Team Member") {
                            showingAddPerson = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                } else {
                    // Team grid
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(personService.people) { person in
                                PersonCard(person: person) {
                                    selectedPerson = person
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Know Your Team")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Settings") {
                        showingSettings = true
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddPerson = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
#else
            .toolbar {
                ToolbarItem {
                    Button("Settings") {
                        showingSettings = true
                    }
                }
                
                ToolbarItem {
                    Button {
                        showingAddPerson = true
                    } label: {
                        Image(systemName: "plus")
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
            .task {
                await loadSampleDataIfNeeded()
            }
        }
    }
    
    /// Loads sample data only if no people exist yet
    private func loadSampleDataIfNeeded() async {
        if personService.people.isEmpty {
            let samplePeople = [
                Person(firstName: "Alice", lastName: "Johnson", currentTitle: "Product Manager", onboardDate: Date(), onboardTitle: "Product Manager"),
                Person(firstName: "Bob", lastName: "Smith", currentTitle: "Senior Developer", onboardDate: Date(), onboardTitle: "Developer"),
                Person(firstName: "Carol", lastName: "Davis", currentTitle: "UX Designer", onboardDate: Date(), onboardTitle: "Designer"),
                Person(firstName: "David", lastName: "Wilson", currentTitle: "DevOps Engineer", onboardDate: Date(), onboardTitle: "Engineer")
            ]
            
            // Add sample people through PersonService
            for person in samplePeople {
                try? await personService.savePerson(person)
            }
            
            // Create a sample team and add the people to it
            if teamService.teams.count <= 1 {
                let sampleTeam = Team(name: "Engineering Team", teamDescription: "Sample team for development")
                teamService.addTeam(sampleTeam)
                
                // Add the first 3 people to the team
                for person in Array(samplePeople[0...2]) {
                    teamService.addPersonToTeam(personId: person.id, teamId: sampleTeam.id)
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
