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
            .task {
                await loadSampleDataIfNeeded()
            }
        }
    }
    
    /// Loads sample data only if no people exist yet
    private func loadSampleDataIfNeeded() async {
        if personService.people.isEmpty {
            let samplePeople = createComprehensiveSampleData()
            
            // Add sample people through PersonService
            for person in samplePeople {
                try? await personService.savePerson(person)
            }
            
            // Create 5 sample teams with distributed members
            if teamService.teams.count <= 1 {
                let teams = [
                    Team(name: "Engineering", teamDescription: "Software development and technical innovation", color: .blue),
                    Team(name: "Product", teamDescription: "Product strategy and user experience", color: .green),
                    Team(name: "Design", teamDescription: "Creative design and brand experience", color: .purple),
                    Team(name: "Marketing", teamDescription: "Growth, marketing, and customer acquisition", color: .orange),
                    Team(name: "Operations", teamDescription: "Business operations and support", color: .red)
                ]
                
                // Add teams to service
                for team in teams {
                    teamService.addTeam(team)
                }
                
                // Distribute people across teams (6 people per team)
                for (index, person) in samplePeople.enumerated() {
                    let teamIndex = index % teams.count
                    teamService.addPersonToTeam(personId: person.id, teamId: teams[teamIndex].id)
                }
            }
        }
    }
    
    /// Creates 30 comprehensive sample people with realistic data
    private func createComprehensiveSampleData() -> [Person] {
        let sampleData: [(String, String, String, String, Int, Color)] = [
            // Engineering Team
            ("Sarah", "Chen", "Senior Software Engineer", "Software Engineer", 8, .blue),
            ("Michael", "Rodriguez", "DevOps Manager", "DevOps Engineer", 12, .indigo),
            ("Emily", "Johnson", "Full Stack Developer", "Junior Developer", 3, .teal),
            ("David", "Kim", "Principal Engineer", "Senior Engineer", 15, .cyan),
            ("Rachel", "Thompson", "Frontend Developer", "Developer", 5, .blue),
            ("James", "Wilson", "Backend Developer", "Developer", 6, .indigo),
            
            // Product Team
            ("Lisa", "Anderson", "Senior Product Manager", "Product Manager", 7, .green),
            ("Kevin", "Brown", "Product Owner", "Associate PM", 4, .mint),
            ("Amanda", "Garcia", "Product Analyst", "Business Analyst", 2, .green),
            ("Ryan", "Davis", "VP of Product", "Product Manager", 10, .teal),
            ("Jessica", "Miller", "Technical Product Manager", "PM", 6, .green),
            ("Alex", "Martinez", "Product Designer", "UX Designer", 5, .mint),
            
            // Design Team
            ("Sophie", "Taylor", "Head of Design", "Senior Designer", 11, .purple),
            ("Daniel", "Lee", "UX Designer", "Designer", 4, .pink),
            ("Maya", "Patel", "Visual Designer", "Graphic Designer", 3, .purple),
            ("Chris", "Moore", "Design Systems Lead", "UX Designer", 8, .indigo),
            ("Anna", "White", "User Researcher", "UX Researcher", 6, .pink),
            ("Jordan", "Jackson", "Motion Designer", "Designer", 5, .purple),
            
            // Marketing Team  
            ("Nicole", "Harris", "Marketing Director", "Marketing Manager", 9, .orange),
            ("Tyler", "Clark", "Content Marketing Manager", "Content Writer", 4, .yellow),
            ("Samantha", "Lewis", "Social Media Manager", "Marketing Coordinator", 3, .orange),
            ("Andrew", "Walker", "Growth Marketing Lead", "Marketing Analyst", 6, .red),
            ("Megan", "Hall", "Brand Manager", "Marketing Associate", 5, .orange),
            ("Brandon", "Young", "Performance Marketing Specialist", "Digital Marketer", 4, .yellow),
            
            // Operations Team
            ("Jennifer", "Allen", "Head of Operations", "Operations Manager", 12, .red),
            ("Steven", "King", "HR Business Partner", "HR Coordinator", 7, .brown),
            ("Lauren", "Scott", "Finance Manager", "Financial Analyst", 8, .red),
            ("Matthew", "Green", "Customer Success Manager", "Account Manager", 5, .gray),
            ("Ashley", "Adams", "Executive Assistant", "Assistant", 6, .brown),
            ("Joshua", "Baker", "IT Support Specialist", "IT Technician", 4, .gray)
        ]
        
        return sampleData.map { firstName, lastName, currentTitle, onboardTitle, monthsAgo, color in
            let onboardDate = Calendar.current.date(byAdding: .month, value: -monthsAgo, to: Date()) ?? Date()
            let person = Person(
                firstName: firstName,
                lastName: lastName,
                currentTitle: currentTitle,
                onboardDate: onboardDate,
                onboardTitle: onboardTitle
            )
            
            // Generate a colored placeholder image based on initials
            #if os(iOS)
            if let imageData = createProfilePlaceholder(for: person, color: UIColor(color)) {
                person.profileImageData = imageData
            }
            #endif
            
            return person
        }
    }
    
    #if os(iOS)
    /// Creates a gray square placeholder image with head icon
    private func createProfilePlaceholder(for person: Person, color: UIColor) -> Data? {
        let size = CGSize(width: 120, height: 120)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        let image = renderer.image { context in
            // Draw gray square background
            UIColor.systemGray4.setFill()
            context.cgContext.fill(CGRect(origin: .zero, size: size))
            
            // Draw person head icon using SF Symbol
            let iconSize: CGFloat = 60
            let iconRect = CGRect(
                x: (size.width - iconSize) / 2,
                y: (size.height - iconSize) / 2,
                width: iconSize,
                height: iconSize
            )
            
            // Create person.fill SF Symbol
            let symbolConfig = UIImage.SymbolConfiguration(pointSize: iconSize, weight: .medium)
            if let personIcon = UIImage(systemName: "person.fill", withConfiguration: symbolConfig) {
                UIColor.systemGray2.setFill()
                personIcon.draw(in: iconRect, blendMode: .normal, alpha: 1.0)
            }
        }
        
        return image.pngData()
    }
    #endif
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
