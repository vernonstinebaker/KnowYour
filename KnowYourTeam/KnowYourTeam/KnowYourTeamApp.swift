import SwiftUI
import SwiftData
import KnowYourCore
import os.log

@main
struct KnowYourTeamApp: App {
    private static let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "App")
    
    // Configure SwiftData container
    private static let container: ModelContainer = {
        let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "App")
        logger.info("🏗️ Starting ModelContainer creation")

        let schema = Schema([
            Person.self,
            Team.self,
            AppSettings.self,
            Relationship.self,
            Interest.self,
            EmploymentCompany.self,
            EmploymentRole.self,
            TeamMembership.self
        ] as! [any PersistentModel.Type])
        logger.info("📋 Schema created with \(schema.entities.count) entities")

        let isUITesting = ProcessInfo.processInfo.arguments.contains("-UITesting")
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: isUITesting)
        logger.info("⚙️ ModelConfiguration created (isStoredInMemoryOnly: \(isUITesting))")

        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            logger.info("✅ ModelContainer created successfully")
            return container
        } catch {
            logger.error("❌ Failed to create SwiftData container: \(error.localizedDescription)")
            fatalError("Failed to create SwiftData container: \(error)")
        }
    }()
    
    // Create persistence service and other services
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
        Self.logger.info("🚀 KnowYourTeamApp.init() starting")
        
        Self.logger.info("🔧 Creating SwiftDataPersistenceService")
        persistenceService = SwiftDataPersistenceService(container: Self.container)
        Self.logger.info("✅ SwiftDataPersistenceService created")
        
        Self.logger.info("👤 Creating PersonService")
        personService = PersonService(persistenceService: persistenceService)
        Self.logger.info("✅ PersonService created")
        
        Self.logger.info("👥 Creating TeamService")
        teamService = TeamService(container: Self.container)
        Self.logger.info("✅ TeamService created")
        
        Self.logger.info("⚙️ Creating SettingsService")
        settingsService = SettingsService(persistenceService: persistenceService)
        Self.logger.info("✅ SettingsService created")
        
        Self.logger.info("🔔 Creating NotificationService")
        notificationService = NotificationService()
        Self.logger.info("✅ NotificationService created")
        
        Self.logger.info("📅 Creating ReminderService")
        let quietHoursEngine = QuietHoursEngine()
        reminderService = ReminderService(
            notificationService: notificationService,
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: quietHoursEngine
        )
        Self.logger.info("✅ ReminderService created")
        
        Self.logger.info("📸 Creating ProfileImageSelector")
        #if os(iOS)
        profileImageSelector = IOSProfileImageSelector()
        #elseif os(macOS)
        profileImageSelector = MacOSProfileImageSelector()
        #else
        profileImageSelector = MockProfileImageSelector()
        #endif
        Self.logger.info("✅ ProfileImageSelector created")

        Self.logger.info("🎛️ Creating CommandCenter")
        commandCenter = CommandCenter()
        Self.logger.info("✅ CommandCenter created")

        Self.logger.info("🧭 Creating Router")
        router = Router(commandCenter: commandCenter)
        Self.logger.info("✅ Router created")

        Self.logger.info("🎉 KnowYourTeamApp.init() completed successfully")
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .accessibilityIdentifier("content.view")
                .modelContainer(Self.container)
                .environmentObject(personService)
                .environmentObject(teamService)
                .environmentObject(settingsService)
                .environmentObject(notificationService)
                .environmentObject(reminderService)
                .environmentObject(router)
                .environmentObject(commandCenter)
                .environment(\.profileImageSelector, profileImageSelector)
        }
        
#if os(macOS)
        MenuBarExtra("KnowYourTeam", systemImage: "person.3.sequence") {
            MenuBarContent()
                .modelContainer(Self.container)
                .environmentObject(personService)
                .environmentObject(teamService)
                .environmentObject(settingsService)
                .environmentObject(notificationService)
                .environmentObject(reminderService)
                .environmentObject(router)
                .environmentObject(commandCenter)
                .environment(\.profileImageSelector, profileImageSelector)
        }
        .menuBarExtraStyle(.window)
#endif
    }
}
