import KnowYourCore
import os.log
import SwiftData
import SwiftUI

@main
struct KnowYourTeamApp: App {
    private static let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "App")

    /// Configure SwiftData container
    private static let container: ModelContainer = {
        let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "App")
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

        let args = ProcessInfo.processInfo.arguments
        let env = ProcessInfo.processInfo.environment
        let isRunningTests = env["XCTestConfigurationFilePath"] != nil || env["XCTestBundlePath"] != nil
        let useInMemoryStore = isRunningTests
            || args.contains("-UITesting")
            || args.contains(GoldenFixtureSeeder.launchArgument)
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: useInMemoryStore)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            logger.error("Failed to create SwiftData container: \(error.localizedDescription)")
            fatalError("Failed to create SwiftData container: \(error)")
        }
    }()

    private let persistenceService: SwiftDataPersistenceService
    private let personService: PersonService
    private let teamService: TeamService
    private let settingsService: SettingsService
    private let notificationService: NotificationService
    private let reminderService: ReminderService
    private let profileImageSelector: ProfileImageSelecting
    private let router: Router
    private let commandCenter: CommandCenter

    @MainActor
    init() {
        persistenceService = SwiftDataPersistenceService(container: Self.container)
        personService = PersonService(persistenceService: persistenceService)
        teamService = TeamService(container: Self.container)
        settingsService = SettingsService(persistenceService: persistenceService)
        notificationService = NotificationService()
        reminderService = ReminderService(
            notificationService: notificationService,
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        #if os(iOS)
            profileImageSelector = IOSProfileImageSelector()
        #elseif os(macOS)
            profileImageSelector = MacOSProfileImageSelector()
        #else
            profileImageSelector = MockProfileImageSelector()
        #endif
        commandCenter = CommandCenter()
        router = Router(commandCenter: commandCenter)
    }

    private var forcedColorScheme: ColorScheme? {
        let args = ProcessInfo.processInfo.arguments
        if let idx = args.firstIndex(of: "-ForceAppearance"), idx + 1 < args.count {
            switch args[idx + 1].lowercased() {
            case "dark": return .dark
            case "light": return .light
            default: return nil
            }
        }
        return nil
    }

    var body: some Scene {
        WindowGroup(id: "main") {
            ContentView()
                .accessibilityIdentifier("content.view")
                .modelContainer(Self.container)
                .environment(personService)
                .environment(teamService)
                .environment(settingsService)
                .environment(notificationService)
                .environment(reminderService)
                .environment(router)
                .environment(commandCenter)
                .environment(\.profileImageSelector, profileImageSelector)
                .preferredColorScheme(forcedColorScheme)
                .task {
                    await settingsService.loadSettings()
                    await GoldenFixtureSeeder.seedIfNeeded(
                        container: Self.container,
                        personService: personService,
                        teamService: teamService,
                        settingsService: settingsService
                    )
                    if ProcessInfo.processInfo.arguments.contains("-OpenSettings") {
                        router.showSettings()
                    }
                    if ProcessInfo.processInfo.arguments.contains("-OpenManageTeams") {
                        router.showTeamManagement()
                    }
                    if
                        ProcessInfo.processInfo.arguments.contains("-OpenFirstProfile"),
                        let first = personService.people.first
                    {
                        router.showPersonProfile(first)
                    }
                }
        }
        #if os(macOS)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Person…") {
                    commandCenter.send(.addPerson)
                }
                .keyboardShortcut("n", modifiers: .command)

                Button("New Team…") {
                    commandCenter.send(.addTeam)
                }
                .keyboardShortcut("n", modifiers: [.command, .shift])
            }
            CommandGroup(after: .sidebar) {
                Button("Manage Teams") {
                    commandCenter.send(.manageTeams)
                }
                .keyboardShortcut("t", modifiers: [.command, .shift])
            }
        }
        #endif

        #if os(macOS)
            MenuBarExtra("KnowYourTeam", systemImage: "person.3.sequence") {
                MenuBarContent()
                    .modelContainer(Self.container)
                    .environment(personService)
                    .environment(teamService)
                    .environment(settingsService)
                    .environment(notificationService)
                    .environment(reminderService)
                    .environment(router)
                    .environment(commandCenter)
                    .environment(\.profileImageSelector, profileImageSelector)
            }
            .menuBarExtraStyle(.window)
        #endif
    }
}
