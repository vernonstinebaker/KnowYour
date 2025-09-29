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
        let sampleData: [(String, String, String, String, Int, UIColor)] = [
            // Engineering Team
            ("Sarah", "Chen", "Senior Software Engineer", "Software Engineer", 8, .systemBlue),
            ("Michael", "Rodriguez", "DevOps Manager", "DevOps Engineer", 12, .systemIndigo),
            ("Emily", "Johnson", "Full Stack Developer", "Junior Developer", 3, .systemTeal),
            ("David", "Kim", "Principal Engineer", "Senior Engineer", 15, .systemCyan),
            ("Rachel", "Thompson", "Frontend Developer", "Developer", 5, .systemBlue),
            ("James", "Wilson", "Backend Developer", "Developer", 6, .systemIndigo),
            
            // Product Team
            ("Lisa", "Anderson", "Senior Product Manager", "Product Manager", 7, .systemGreen),
            ("Kevin", "Brown", "Product Owner", "Associate PM", 4, .systemMint),
            ("Amanda", "Garcia", "Product Analyst", "Business Analyst", 2, .systemGreen),
            ("Ryan", "Davis", "VP of Product", "Product Manager", 10, .systemTeal),
            ("Jessica", "Miller", "Technical Product Manager", "PM", 6, .systemGreen),
            ("Alex", "Martinez", "Product Designer", "UX Designer", 5, .systemMint),
            
            // Design Team
            ("Sophie", "Taylor", "Head of Design", "Senior Designer", 11, .systemPurple),
            ("Daniel", "Lee", "UX Designer", "Designer", 4, .systemPink),
            ("Maya", "Patel", "Visual Designer", "Graphic Designer", 3, .systemPurple),
            ("Chris", "Moore", "Design Systems Lead", "UX Designer", 8, .systemIndigo),
            ("Anna", "White", "User Researcher", "UX Researcher", 6, .systemPink),
            ("Jordan", "Jackson", "Motion Designer", "Designer", 5, .systemPurple),
            
            // Marketing Team  
            ("Nicole", "Harris", "Marketing Director", "Marketing Manager", 9, .systemOrange),
            ("Tyler", "Clark", "Content Marketing Manager", "Content Writer", 4, .systemYellow),
            ("Samantha", "Lewis", "Social Media Manager", "Marketing Coordinator", 3, .systemOrange),
            ("Andrew", "Walker", "Growth Marketing Lead", "Marketing Analyst", 6, .systemRed),
            ("Megan", "Hall", "Brand Manager", "Marketing Associate", 5, .systemOrange),
            ("Brandon", "Young", "Performance Marketing Specialist", "Digital Marketer", 4, .systemYellow),
            
            // Operations Team
            ("Jennifer", "Allen", "Head of Operations", "Operations Manager", 12, .systemRed),
            ("Steven", "King", "HR Business Partner", "HR Coordinator", 7, .systemBrown),
            ("Lauren", "Scott", "Finance Manager", "Financial Analyst", 8, .systemRed),
            ("Matthew", "Green", "Customer Success Manager", "Account Manager", 5, .systemGray),
            ("Ashley", "Adams", "Executive Assistant", "Assistant", 6, .systemBrown),
            ("Joshua", "Baker", "IT Support Specialist", "IT Technician", 4, .systemGray)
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
            if let imageData = createProfilePlaceholder(for: person, color: color) {
                person.profileImageData = imageData
            }
            
            return person
        }
    }
    
    /// Creates a colored circular placeholder image with initials
    private func createProfilePlaceholder(for person: Person, color: UIColor) -> Data? {
        let size = CGSize(width: 120, height: 120)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        let image = renderer.image { context in
            // Draw colored circle background
            color.setFill()
            context.cgContext.fillEllipse(in: CGRect(origin: .zero, size: size))
            
            // Draw initials
            let initials = "\(person.firstName.prefix(1))\(person.lastName.prefix(1))"
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 48, weight: .semibold),
                .foregroundColor: UIColor.white
            ]
            
            let attributedString = NSAttributedString(string: initials, attributes: attributes)
            let stringSize = attributedString.size()
            let drawingRect = CGRect(
                x: (size.width - stringSize.width) / 2,
                y: (size.height - stringSize.height) / 2,
                width: stringSize.width,
                height: stringSize.height
            )
            
            attributedString.draw(in: drawingRect)
        }
        
        return image.pngData()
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
