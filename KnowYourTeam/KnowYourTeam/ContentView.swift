import SwiftUI
import SwiftData
import KnowYourCore
import os.log

public 

struct ContentView: View {
    @EnvironmentObject private var reminderService: ReminderService
    @EnvironmentObject private var notificationService: NotificationService
    @EnvironmentObject private var settingsService: SettingsService
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var commandCenter: CommandCenter
    @Environment(\.openURL) private var openURL

    @SceneStorage("navigationPath") private var storedPathData: Data?

    @State private var showingAddPerson = false
    @State private var showingAddTeam = false

    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "ContentView")

    public var body: some View {
        NavigationStack(path: $router.path) {
            TeamGridView(personService: personService, teamService: teamService, settingsService: settingsService)
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .manageTeams:
                        TeamManagementView()
                            .environmentObject(teamService)
                            .environmentObject(personService)
                        #if os(iOS)
                            .navigationBarTitleDisplayMode(.inline)
                        #endif
                     case .personProfile(let personId):
                         PersonProfileDestination(personId: personId)
                    case .settings:
                        SettingsView()
                    }
                }
        }
        .sheet(isPresented: $showingAddPerson) {
            AddPersonView { person in
                Task { try await personService.savePerson(person) }
                showingAddPerson = false
            }
        }
        .sheet(isPresented: $showingAddTeam) {
            AddTeamView { team in
                Task { try await teamService.saveTeam(team) }
                showingAddTeam = false
            }
        }
        .onOpenURL { url in
            logger.info("🔗 Received openURL: \(url)")
            if router.handleDeepLink(url) {
                logger.info("✅ Deep link handled successfully")
            } else {
                logger.warning("❌ Failed to handle deep link: \(url)")
                // Fall back to default behavior
                openURL(url)
            }
        }
        .onReceive(commandCenter.$latestCommand) { command in
            guard let command = command else { return }
            Task { @MainActor in
                switch command {
                case .openPerson(let id):
                    if let person = try? await personService.getPerson(withId: id) {
                        router.showPersonProfile(person)
                    }
                case .addPerson:
                    showingAddPerson = true
                case .addTeam:
                    showingAddTeam = true
                case .manageTeams:
                    router.showTeamManagement()
                case .settings:
                    router.showSettings()
                }
                }
        }
        .onReceive(commandCenter.$latestCommand) { command in
            guard let command = command else { return }
            Task { @MainActor in
                switch command {
                case .openPerson(let id):
                    if let person = try? await personService.getPerson(withId: id) {
                        router.showPersonProfile(person)
                    }
                case .addPerson:
                    router.showAddPerson()
                case .addTeam:
                    router.showAddTeam()
                case .manageTeams:
                    router.showTeamManagement()
                case .settings:
                    router.showSettings()
                }
                commandCenter.clear()
            }
        }
        .onAppear {
            logger.info("👁️ ContentView appeared")
            // Restore navigation state from SceneStorage
            if let data = storedPathData,
               let codable = try? JSONDecoder().decode(NavigationPath.CodableRepresentation.self, from: data) {
                router.path = NavigationPath(codable)
            }
            Task {
                await handleAppLaunch()
            }
        }
        .onChange(of: router.path) { _, newPath in
            // Save navigation state to SceneStorage
            storedPathData = try? JSONEncoder().encode(newPath.codable)
        }
    }

    /// Async destination view for person profile that loads the person
    private struct PersonProfileDestination: View {
        let personId: Person.ID
        @EnvironmentObject private var personService: PersonService

        @State private var person: Person?

        var body: some View {
            if let person = person {
                PersonProfileView(person: person)
            } else {
                ProgressView("Loading person...")
                    .task {
                        person = try? await personService.getPerson(withId: personId)
                    }
            }
        }
    }

    /// Handle app launch tasks including first-launch permission request
    private func handleAppLaunch() async {
        // Refresh reminders on every launch
        await reminderService.refreshReminders()

        // Request notification permission on first launch if notifications are enabled
        let isFirstLaunch = !UserDefaults.standard.bool(forKey: "hasLaunchedBefore")
        if isFirstLaunch && settingsService.settings.notificationSettings.isEnabled {
            logger.info("📱 First launch detected, requesting notification permission")
            do {
                let granted = try await notificationService.ensureAuthorization()
                logger.info("📱 Notification permission request result: \(granted)")
            } catch {
                logger.error("📱 Failed to request notification permission: \(error.localizedDescription)")
            }
        }

        // Mark as launched
        UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
    }
    
}

#Preview {
    // Create preview container
    let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])

    // Create persistence service and services
    let persistenceService = InMemoryPersistenceService()

    ContentView()
        .environmentObject(PersonService(persistenceService: persistenceService))
        .environmentObject(TeamService(container: container))
        .environmentObject(SettingsService(persistenceService: persistenceService))
        .environmentObject(NotificationService())
        .environmentObject(ReminderService(
            notificationService: NotificationService(),
            personService: PersonService(persistenceService: persistenceService),
            settingsService: SettingsService(persistenceService: persistenceService),
            quietHoursEngine: QuietHoursEngine()
        ))
        .environmentObject(Router())
}
