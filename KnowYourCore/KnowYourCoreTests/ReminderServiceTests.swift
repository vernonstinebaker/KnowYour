import Foundation
@testable import KnowYourCore
import Testing
import UserNotifications

@MainActor
struct ReminderServiceTests {
    @Test func initialState() {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        #expect(reminderService.upcomingReminders.isEmpty)
    }

    @Test func refreshRemindersWithDisabledNotifications() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        // Disable notifications
        try await settingsService.toggleNotificationsEnabled(false)

        // Create a test person with birthday
        let birthday = try #require(Calendar.current.date(byAdding: .day, value: 7, to: Date()))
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

    @Test func refreshRemindersWithEnabledNotifications() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        // Ensure notifications are enabled
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.updateReminderDays(for: .birthdays, days: 7)

        // Create a test person with birthday
        let birthday = try #require(Calendar.current.date(byAdding: .day, value: 7, to: Date()))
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

    @Test func birthdayReminderCalculation() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        // Test birthday reminder calculation through public interface
        let birthday = try #require(Calendar.current.date(byAdding: .day, value: 3, to: Date()))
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
        try await settingsService.updateReminderDays(for: .birthdays, days: 3)
        await reminderService.refreshReminders()

        // Should have birthday reminder
        #expect(reminderService.upcomingReminders.count == 1)
        let reminder = reminderService.upcomingReminders[0]
        #expect(reminder.type == .birthday)
        #expect(reminder.personName == "Jane Smith")
        #expect(reminder.body.contains("3 days"))
    }

    @Test func workAnniversaryReminderCalculation() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        // Test work anniversary reminder calculation through public interface
        let onboardDate = try #require(Calendar.current.date(byAdding: .year, value: -2, to: Date()))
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

    @Test func customEventReminderCalculation() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        // Test custom event reminder calculation through public interface
        let eventDate = try #require(Calendar.current.date(byAdding: .day, value: 5, to: Date()))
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
        try await settingsService.updateReminderDays(for: .customEvents, days: 5)
        await reminderService.refreshReminders()

        // Should have custom event reminder
        #expect(reminderService.upcomingReminders.count == 1)
        let reminder = reminderService.upcomingReminders[0]
        #expect(reminder.type == .customEvent)
        #expect(reminder.personName == "Alice Brown")
        #expect(reminder.body.contains("5 days"))
    }

    @Test func disabledCategory() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        // Disable birthday reminders
        try await settingsService.toggleNotificationCategory(.birthdays, isEnabled: false)

        // Create person with birthday
        let birthday = try #require(Calendar.current.date(byAdding: .day, value: 2, to: Date()))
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

    @Test func perPersonOverride() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        // Set per-person override to disable reminders
        let personId = UUID()
        var overrides = settingsService.settings.notificationSettings.perPersonOverrides
        overrides[personId] = PersonReminderSettings(isEnabled: false)
        settingsService.settings.notificationSettings.perPersonOverrides = overrides

        // Create person with birthday
        let birthday = try #require(Calendar.current.date(byAdding: .day, value: 2, to: Date()))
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

    @Test func quietHoursRespectsEnabledRanges() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        // Enable notifications
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.updateReminderDays(for: .birthdays, days: 1)

        // Create a person with birthday tomorrow
        let tomorrow = try #require(Calendar.current.date(byAdding: .day, value: 1, to: Date()))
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

    @Test func quietHoursRangeDisabled() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
        // Disable all quiet hours ranges
        var updatedSettings = settingsService.settings.notificationSettings
        updatedSettings.quietHoursRanges = updatedSettings.quietHoursRanges.map { range in
            var disabledRange = range
            disabledRange.isEnabled = false
            return disabledRange
        }
        try await settingsService.updateNotificationSettings(updatedSettings)

        // Create person with birthday
        let birthday = try #require(Calendar.current.date(byAdding: .day, value: 1, to: Date()))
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

    @Test func quietHoursCustomRange() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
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
        let birthday = try #require(Calendar.current.date(byAdding: .day, value: 1, to: Date()))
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

    @Test func quietHoursMidnightCrossing() async throws {
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        let reminderService = ReminderService(
            notificationService: NotificationService(),
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )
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
        let birthday = try #require(Calendar.current.date(byAdding: .day, value: 1, to: Date()))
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

//    @Test func testReminderSchedulingWithQuietHours() async throws {
//        // Set up quiet hours: 22:00-08:00
//        let quietRange = QuietHoursRange(
//            startHour: 22,
//            endHour: 8,
//            isEnabled: true,
//            label: "Night Time"
//        )
//
//        var updatedSettings = settingsService.settings.notificationSettings
//        updatedSettings.quietHoursRanges = [quietRange]
//        try await settingsService.updateNotificationSettings(updatedSettings)
//
//        // Create a person with birthday tomorrow at 9 AM
//        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
//        let birthdayAt9AM = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow)!
//        let person = Person(
//            firstName: "Quiet",
//            lastName: "Test",
//            currentTitle: "Tester",
//            onboardDate: Date(),
//            onboardTitle: "Tester",
//            birthday: birthdayAt9AM
//        )
//        try await personService.savePerson(person)
//
//        // Enable notifications and set 1 day advance
//        try await settingsService.toggleNotificationsEnabled(true)
//        try await settingsService.toggleNotificationCategory(.birthdays, isEnabled: true)
//        try await settingsService.updateReminderDays(for: .birthdays, days: 1)
//
//        await reminderService.refreshReminders()
//
//        // Should have one reminder
//        #expect(reminderService.upcomingReminders.count == 1)
//        let reminder = reminderService.upcomingReminders[0]
//
//        // The reminder should be calculated for today (1 day before birthday)
//        let expectedReminderDate = Calendar.current.date(byAdding: .day, value: -1, to: birthdayAt9AM)!
//
//        // But since 9 AM is not in quiet hours, it should be scheduled at 9 AM
//        #expect(reminder.date == expectedReminderDate)
//
//        // Verify the notification was actually scheduled at the correct time
//        let pendingNotifications = await notificationService.getPendingNotifications()
//        let birthdayNotification = pendingNotifications.first { $0.identifier == reminder.id }
//        #expect(birthdayNotification != nil)
//
//        if let notification = birthdayNotification {
//            let trigger = notification.trigger as? UNCalendarNotificationTrigger
//            #expect(trigger != nil)
//            if let trigger = trigger {
//                // Should be scheduled for 9 AM today (not moved due to quiet hours)
//                #expect(trigger.dateComponents.hour == 9)
//                #expect(trigger.dateComponents.minute == 0)
//            }
//        }
//    }
//
//    @Test func testReminderSchedulingDuringQuietHours() async throws {
//        // Set up quiet hours: 22:00-08:00
//        let quietRange = QuietHoursRange(
//            startHour: 22,
//            endHour: 8,
//            isEnabled: true,
//            label: "Night Time"
//        )
//
//        var updatedSettings = settingsService.settings.notificationSettings
//        updatedSettings.quietHoursRanges = [quietRange]
//        try await settingsService.updateNotificationSettings(updatedSettings)
//
//        // Create a person with birthday tomorrow at 2 AM (during quiet hours)
//        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
//        let birthdayAt2AM = Calendar.current.date(bySettingHour: 2, minute: 0, second: 0, of: tomorrow)!
//        let person = Person(
//            firstName: "Quiet",
//            lastName: "Test",
//            currentTitle: "Tester",
//            onboardDate: Date(),
//            onboardTitle: "Tester",
    //            birthday: birthdayAt2AM
//        )
//        try await personService.savePerson(person)
//
//        // Enable notifications and set 1 day advance
//        try await settingsService.toggleNotificationsEnabled(true)
//        try await settingsService.toggleNotificationCategory(.birthdays, isEnabled: true)
//        try await settingsService.updateReminderDays(for: .birthdays, days: 1)
//
//        await reminderService.refreshReminders()
//
//        // Should have one reminder
//        #expect(reminderService.upcomingReminders.count == 1)
//        let reminder = reminderService.upcomingReminders[0]
//
//        // The reminder should be calculated for today at 2 AM (1 day before birthday)
//        let expectedReminderDate = Calendar.current.date(byAdding: .day, value: -1, to: birthdayAt2AM)!
//
//        // But since 2 AM is during quiet hours, it should be moved to 8 AM
//        let expectedScheduledDate = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of:
//        expectedReminderDate)!
//        #expect(reminder.date == expectedScheduledDate)
//
//        // Verify the.
//        let pendingNotifications = await notificationService.getPendingNotifications()
//        let birthdayNotification = pendingNotifications.first { $0.identifier == reminder.id }
//        #expect(birthdayNotification != nil)
//
//        if let notification = birthdayNotification {
//            let trigger = notification.trigger as? UNCalendarNotificationTrigger
//            #expect(trigger != nil)
//            if let trigger = trigger {
//                // Should be scheduled for 8 AM (moved from 2 AM due to quiet hours)
//                #expect(trigger.dateComponents.hour == 8)
//                #expect(trigger.dateComponents.minute == 0)
//            }
//        }
//    }
}
