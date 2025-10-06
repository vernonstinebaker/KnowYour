import SwiftUI
import SwiftData
import KnowYourCore
import os.log

struct ContentView: View {
    @EnvironmentObject private var reminderService: ReminderService
    @EnvironmentObject private var notificationService: NotificationService
    @EnvironmentObject private var settingsService: SettingsService
    
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "ContentView")
    
    var body: some View {
        TeamGridView()
            .onAppear {
                logger.info("👁️ ContentView appeared")
                Task {
                    await handleAppLaunch()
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
