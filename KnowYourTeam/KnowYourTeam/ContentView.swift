import KnowYourCore
import os.log
import SwiftData
import SwiftUI

public struct ContentView: View {
    @Environment(ReminderService.self) private var reminderService
    @Environment(NotificationService.self) private var notificationService
    @Environment(SettingsService.self) private var settingsService
    @Environment(PersonService.self) private var personService
    @Environment(TeamService.self) private var teamService
    @Environment(Router.self) private var router
    @Environment(CommandCenter.self) private var commandCenter
    @Environment(\.openURL) private var openURL

    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "ContentView")

    public init() {}

    public var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.path) {
            TeamGridView(personService: personService, teamService: teamService, settingsService: settingsService)
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .manageTeams:
                        TeamManagementView()
                        #if os(iOS)
                            .navigationBarTitleDisplayMode(.inline)
                        #endif
                    case let .personProfile(personId):
                        PersonProfileDestination(personId: personId)
                    case .settings:
                        SettingsView()
                    }
                }
        }
        .sheet(item: $router.presentedSheet) { sheet in
            switch sheet {
            case let .addPerson(teamId):
                AddPersonView { person in
                    Task {
                        if let teamId {
                            do {
                                try teamService.addPersonToTeam(personId: person.id, teamId: teamId)
                                teamService.selectTeam(id: teamId)
                            } catch {
                                logger.error("Failed to assign new person to team: \(error.localizedDescription)")
                            }
                        }
                    }
                    router.presentedSheet = nil
                }
            case .addTeam:
                AddTeamView { team in
                    Task {
                        do {
                            try await teamService.saveTeam(team)
                        } catch {
                            logger.error("Failed to save new team: \(error.localizedDescription)")
                        }
                    }
                    router.presentedSheet = nil
                }
            }
        }
        .onOpenURL { url in
            if !router.handleDeepLink(url) {
                logger.warning("Failed to handle deep link: \(url)")
                openURL(url)
            }
        }
        .onChange(of: commandCenter.latestCommand) { _, command in
            guard let command else { return }
            Task { @MainActor in
                switch command {
                case let .openPerson(id):
                    if let person = try? await personService.getPerson(withId: id) {
                        router.showPersonProfile(person)
                    }
                case .addPerson:
                    router.showAddPerson(for: teamService.selectedTeamId)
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
        .task {
            await handleAppLaunch()
        }
    }

    private struct PersonProfileDestination: View {
        let personId: Person.ID
        @Environment(PersonService.self) private var personService
        @State private var person: Person?

        var body: some View {
            if let person {
                PersonProfileView(person: person)
            } else {
                ProgressView("Loading person...")
                    .task {
                        person = try? await personService.getPerson(withId: personId)
                    }
            }
        }
    }

    private func handleAppLaunch() async {
        await reminderService.refreshReminders()

        let isFirstLaunch = !UserDefaults.standard.bool(forKey: "hasLaunchedBefore")
        let env = ProcessInfo.processInfo.environment
        let isAutomatedRun = env["XCTestConfigurationFilePath"] != nil
            || env["XCTestBundlePath"] != nil
            || ProcessInfo.processInfo.arguments.contains("-UITesting")
            || ProcessInfo.processInfo.arguments.contains(GoldenFixtureSeeder.launchArgument)
        if isFirstLaunch, !isAutomatedRun, settingsService.settings.notificationSettings.isEnabled {
            do {
                _ = try await notificationService.ensureAuthorization()
            } catch {
                logger.error("Failed to request notification permission: \(error.localizedDescription)")
            }
        }
        UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
    }
}

#Preview {
    let schema = Schema([
        Person.self,
        Team.self,
        AppSettings.self,
        Relationship.self,
        Interest.self,
        EmploymentCompany.self,
        EmploymentRole.self,
        TeamMembership.self
    ])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    if let container = try? ModelContainer(for: schema, configurations: [configuration]) {
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let notificationService = NotificationService()
        let commandCenter = CommandCenter()
        ContentView()
            .environment(personService)
            .environment(teamService)
            .environment(settingsService)
            .environment(notificationService)
            .environment(ReminderService(
                notificationService: notificationService,
                personService: personService,
                settingsService: settingsService,
                quietHoursEngine: QuietHoursEngine()
            ))
            .environment(Router(commandCenter: commandCenter))
            .environment(commandCenter)
    } else {
        Text("Preview unavailable")
    }
}
