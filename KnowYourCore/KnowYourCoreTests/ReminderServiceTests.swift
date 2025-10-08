import Testing
import Foundation
@testable import KnowYourCore

@MainActor
struct ReminderServiceTests {
    
    var notificationService: NotificationService!
    var personService: PersonService!
    var settingsService: SettingsService!
    var reminderService: ReminderService!
    var persistenceService: InMemoryPersistenceService!
    
    init() async throws {
        persistenceService = InMemoryPersistenceService()
        personService = PersonService(persistenceService: persistenceService)
        settingsService = SettingsService(persistenceService: persistenceService)
        notificationService = NotificationService()
        reminderService = ReminderService(
            notificationService: notificationService,
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
    }
    
    @Test func testInitialState() {
        #expect(reminderService.upcomingReminders.isEmpty)
    }
    
    @Test func testRefreshRemindersWithDisabledNotifications() async throws {
        // Disable notifications
        try await settingsService.toggleNotificationsEnabled(false)
        
        // Create a test person with birthday
        let birthday = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer",
            birthday: birthday
        )
        try await personService.savePerson(person)
        
        // Refresh reminders
        await reminderService.refreshReminders()
        
        // Should have no reminders since notifications are disabled
        #expect(reminderService.upcomingReminders.isEmpty)
    }
    
    @Test func testRefreshRemindersWithEnabledNotifications() async throws {
        // Ensure notifications are enabled
        try await settingsService.toggleNotificationsEnabled(true)
        
        // Create a test person with birthday
        let birthday = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer",
            birthday: birthday
        )
        try await personService.savePerson(person)
        
        // Refresh reminders
        await reminderService.refreshReminders()
        
        // Should have birthday reminder
        #expect(reminderService.upcomingReminders.count == 1)
        let reminder = reminderService.upcomingReminders[0]
        #expect(reminder.type == .birthday)
        #expect(reminder.personName == "John Doe")
        #expect(reminder.body.contains("7 days"))
    }
    
    @Test func testBirthdayReminderCalculation() async throws {
        // Test birthday reminder calculation through public interface
        let birthday = Calendar.current.date(byAdding: .day, value: 3, to: Date())!
        let person = Person(
            firstName: "Jane",
            lastName: "Smith",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer",
            birthday: birthday
        )
        try await personService.savePerson(person)

        // Enable notifications and refresh
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.toggleNotificationCategory(.birthdays, isEnabled: true)
        await reminderService.refreshReminders()

        // Should have birthday reminder
        #expect(reminderService.upcomingReminders.count == 1)
        let reminder = reminderService.upcomingReminders[0]
        #expect(reminder.type == .birthday)
        #expect(reminder.personName == "Jane Smith")
        #expect(reminder.body.contains("3 days"))
    }
    
    @Test func testWorkAnniversaryReminderCalculation() async throws {
        // Test work anniversary reminder calculation through public interface
        let onboardDate = Calendar.current.date(byAdding: .year, value: -2, to: Date())!
        let person = Person(
            firstName: "Bob",
            lastName: "Johnson",
            currentTitle: "Designer",
            onboardDate: onboardDate,
            onboardTitle: "Designer"
        )
        try await personService.savePerson(person)

        // Enable notifications and refresh
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.toggleNotificationCategory(.workAnniversaries, isEnabled: true)
        await reminderService.refreshReminders()

        // Should have work anniversary reminder
        #expect(reminderService.upcomingReminders.count == 1)
        let reminder = reminderService.upcomingReminders[0]
        #expect(reminder.type == .workAnniversary)
        #expect(reminder.personName == "Bob Johnson")
        #expect(reminder.body.contains("2 years"))
    }
    
    @Test func testCustomEventReminderCalculation() async throws {
        // Test custom event reminder calculation through public interface
        let eventDate = Calendar.current.date(byAdding: .day, value: 5, to: Date())!
        let activity = Activity(
            startDate: eventDate,
            endDate: nil,
            notes: "Team Meeting"
        )
        let person = Person(
            firstName: "Alice",
            lastName: "Brown",
            currentTitle: "Manager",
            onboardDate: Date(),
            onboardTitle: "Manager",
            activities: [activity]
        )
        try await personService.savePerson(person)

        // Enable notifications and refresh
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.toggleNotificationCategory(.customEvents, isEnabled: true)
        await reminderService.refreshReminders()

        // Should have custom event reminder
        #expect(reminderService.upcomingReminders.count == 1)
        let reminder = reminderService.upcomingReminders[0]
        #expect(reminder.type == .customEvent)
        #expect(reminder.personName == "Alice Brown")
        #expect(reminder.body.contains("5 days"))
    }
    
    @Test func testDisabledCategory() async throws {
        // Disable birthday reminders
        try await settingsService.toggleNotificationCategory(.birthdays, isEnabled: false)
        
        // Create person with birthday
        let birthday = Calendar.current.date(byAdding: .day, value: 2, to: Date())!
        let person = Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer",
            birthday: birthday
        )
        try await personService.savePerson(person)
        
        // Refresh reminders
        await reminderService.refreshReminders()
        
        // Should have no reminders since birthdays are disabled
        #expect(reminderService.upcomingReminders.isEmpty)
    }
    }
    
    @Test func testDisabledCategory() async throws {
        // Disable birthday reminders
        try await settingsService.toggleNotificationCategory(.birthdays, isEnabled: false)
        
        // Create person with birthday
        let birthday = Calendar.current.date(byAdding: .day, value: 2, to: Date())!
        let person = Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer",
            birthday: birthday
        )
        
        let reminders = reminderService.calculateReminders(for: person)
        
        // Should have no reminders since birthdays are disabled
        #expect(reminders.isEmpty)
    }
    
    @Test func testPerPersonOverride() async throws {
        // Set per-person override to disable reminders
        let personId = UUID()
        var overrides = settingsService.settings.notificationSettings.perPersonOverrides
        overrides[personId] = PersonReminderSettings(isEnabled: false)
        settingsService.settings.notificationSettings.perPersonOverrides = overrides
        
        // Create person with birthday
        let birthday = Calendar.current.date(byAdding: .day, value: 2, to: Date())!
        let person = Person(
            id: personId,
            firstName: "Test",
            lastName: "User",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer",
            birthday: birthday
        )
        try await personService.savePerson(person)

        // Enable notifications and refresh
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.toggleNotificationCategory(.birthdays, isEnabled: true)
        await reminderService.refreshReminders()
        
        // Should have no reminders since person has override disabled
        #expect(reminderService.upcomingReminders.isEmpty)
    }
    
    @Test func testQuietHoursRespectsEnabledRanges() async throws {
        // Enable notifications
        try await settingsService.toggleNotificationsEnabled(true)
        
        // Create a person with birthday tomorrow
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let person = Person(
            firstName: "Quiet",
            lastName: "Hours",
            currentTitle: "Tester",
            onboardDate: Date(),
            onboardTitle: "Tester",
            birthday: tomorrow
        )
        try await personService.savePerson(person)
        
        // Test with default quiet hours (22:00-24:00 and 00:00-08:00)
        await reminderService.refreshReminders()
        
        // Should have reminder since birthday is tomorrow (not during quiet hours)
        #expect(reminderService.upcomingReminders.count == 1)
    }
    
    @Test func testQuietHoursRangeDisabled() async throws {
        // Disable all quiet hours ranges
        var updatedSettings = settingsService.settings.notificationSettings
        updatedSettings.quietHoursRanges = updatedSettings.quietHoursRanges.map { range in
            var disabledRange = range
            disabledRange.isEnabled = false
            return disabledRange
        }
        try await settingsService.updateNotificationSettings(updatedSettings)
        
        // Create person with birthday
        let birthday = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let person = Person(
            firstName: "No",
            lastName: "Quiet",
            currentTitle: "Tester",
            onboardDate: Date(),
            onboardTitle: "Tester",
            birthday: birthday
        )
        try await personService.savePerson(person)

        // Enable notifications and refresh
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.toggleNotificationCategory(.birthdays, isEnabled: true)
        await reminderService.refreshReminders()
        
        // Should still have reminders since quiet hours are disabled
        #expect(reminderService.upcomingReminders.count == 1)
    }
    
    @Test func testQuietHoursCustomRange() async throws {
        // Set custom quiet hours range (e.g., lunch time)
        let customRange = QuietHoursRange(
            startHour: 12,
            endHour: 13,
            isEnabled: true,
            label: "Lunch Break"
        )
        
        var updatedSettings = settingsService.settings.notificationSettings
        updatedSettings.quietHoursRanges = [customRange]
        try await settingsService.updateNotificationSettings(updatedSettings)
        
        // Create person with birthday
        let birthday = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let person = Person(
            firstName: "Custom",
            lastName: "Quiet",
            currentTitle: "Tester",
            onboardDate: Date(),
            onboardTitle: "Tester",
            birthday: birthday
        )
        try await personService.savePerson(person)

        // Enable notifications and refresh
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.toggleNotificationCategory(.birthdays, isEnabled: true)
        await reminderService.refreshReminders()
        
        // Should still calculate reminders (quiet hours affect scheduling, not calculation)
        #expect(reminderService.upcomingReminders.count == 1)
    }
    
    @Test func testQuietHoursMidnightCrossing() async throws {
        // Test midnight-crossing range specifically
        let midnightRange = QuietHoursRange(
            startHour: 23,
            endHour: 2,
            isEnabled: true,
            label: "Late Night Crossing"
        )
        
        var updatedSettings = settingsService.settings.notificationSettings
        updatedSettings.quietHoursRanges = [midnightRange]
        try await settingsService.updateNotificationSettings(updatedSettings)
        
        // Create person with birthday
        let birthday = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let person = Person(
            firstName: "Midnight",
            lastName: "Test",
            currentTitle: "Tester",
            onboardDate: Date(),
            onboardTitle: "Tester",
            birthday: birthday
        )
        try await personService.savePerson(person)

        // Enable notifications and refresh
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.toggleNotificationCategory(.birthdays, isEnabled: true)
        await reminderService.refreshReminders()
        
        // Should have reminders (quiet hours affect scheduling, not calculation)
        #expect(reminderService.upcomingReminders.count == 1)
    }
}