import SwiftUI
import SwiftData
import KnowYourCore
import os.log

struct ContentView: View {
    @EnvironmentObject private var reminderService: ReminderService
    @EnvironmentObject private var notificationService: NotificationService
    @EnvironmentObject private var settingsService: SettingsService
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService

    @State private var selectedPerson: Person? = nil
    @State private var path = NavigationPath()
    @State private var showingAddTeam = false
    @State private var showingAddPerson = false

    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "ContentView")
    
    var body: some View {
        NavigationStack(path: $path) {
            TeamGridView(selectedPerson: $selectedPerson)
                .navigationDestination(for: String.self) { destination in
                    if destination == "manageTeams" {
                        TeamManagementView()
                    }
                }
                .navigationDestination(item: $selectedPerson) { person in
                    PersonProfileView(person: person)
                }
        }
        .sheet(isPresented: $showingAddPerson) {
            AddPersonView(onSave: { _ in showingAddPerson = false })
                .environmentObject(personService)
                .environmentObject(teamService)
        }
        .sheet(isPresented: $showingAddTeam) {
            AddTeamView(onSave: { team in
                teamService.addTeam(team)
                showingAddTeam = false
            })
                .environmentObject(teamService)
        }
        .onAppear {
            logger.info("👁️ ContentView appeared")
            Task {
                await handleAppLaunch()
            }
            // Listen for notifications from menubar
            NotificationCenter.default.addObserver(forName: NSNotification.Name("OpenPersonProfile"), object: nil, queue: .main) { notification in
                if let personId = notification.object as? UUID {
                    Task { @MainActor in
                        if let person = try? await personService.getPerson(withId: personId) {
                                selectedPerson = person
                        }
                    }
                }
            }
            NotificationCenter.default.addObserver(forName: NSNotification.Name("AddPerson"), object: nil, queue: .main) { _ in
                showingAddPerson = true
            }
            NotificationCenter.default.addObserver(forName: NSNotification.Name("AddTeam"), object: nil, queue: .main) { _ in
                showingAddTeam = true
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
                    .navigationDestination(for: String.self) { destination in
                        if destination == "manageTeams" {
                            TeamManagementView()
                        }
                    }
                    }
            }
                    }
                .navigationDestination(item: $selectedPerson) { person in
                    PersonProfileView(person: person)
                }
        }
        .sheet(isPresented: $showingAddPerson) {
            AddPersonView(onSave: { _ in showingAddPerson = false })
                .environmentObject(personService)
                .environmentObject(teamService)
        }
        .sheet(isPresented: $showingAddTeam) {
            AddTeamView(onSave: { team in
                teamService.addTeam(team)
                showingAddTeam = false
            })
                .environmentObject(teamService)
        }
        .onAppear {
            logger.info("👁️ ContentView appeared")
            Task {
                await handleAppLaunch()
            }
            // Listen for notifications from menubar
            NotificationCenter.default.addObserver(forName: NSNotification.Name("OpenPersonProfile"), object: nil, queue: .main) { notification in
                if let personId = notification.object as? UUID {
                    Task { @MainActor in
                        if let person = try? await personService.getPerson(withId: personId) {
                            selectedPerson = person
                        }
                    }
                }
            }
            NotificationCenter.default.addObserver(forName: NSNotification.Name("AddPerson"), object: nil, queue: .main) { _ in
                showingAddPerson = true
            }
            NotificationCenter.default.addObserver(forName: NSNotification.Name("AddTeam"), object: nil, queue: .main) { _ in
                showingAddTeam = true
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
}
