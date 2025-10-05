import SwiftUI
import SwiftData
import KnowYourCore
import os.log

struct ContentView: View {
    @EnvironmentObject private var reminderService: ReminderService
    
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "ContentView")
    
    var body: some View {
        TeamGridView()
            .onAppear {
                logger.info("👁️ ContentView appeared")
                Task {
                    await reminderService.refreshReminders()
                }
            }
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
            settingsService: SettingsService(persistenceService: persistenceService)
        ))
}
