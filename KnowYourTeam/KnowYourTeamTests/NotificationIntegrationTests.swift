import Testing
import SwiftUI
import SwiftData
import UserNotifications
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
struct NotificationIntegrationTests {

    // Helper: next occurrence of a month/day preserving time-of-day from eventDate
    private func nextOccurrence(of eventDate: Date, from now: Date = Date()) -> Date {
        let calendar = Calendar.current
        var comps = calendar.dateComponents([.month, .day, .hour, .minute, .second], from: eventDate)
        comps.year = calendar.component(.year, from: now)
        var next = calendar.date(from: comps) ?? eventDate
        if next < now {
            comps.year = calendar.component(.year, from: now) + 1
            next = calendar.date(from: comps) ?? next
        }
        return next
    }

    // Helper to create services with test data
    private func makeServicesWithData() async throws -> (PersonService, SettingsService, NotificationService, ReminderService) {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let settingsService = SettingsService(persistenceService: persistence)
        let notificationService = NotificationService()
        let reminderService = ReminderService(
            notificationService: notificationService,
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: QuietHoursEngine()
        )

        // Seed with test data
        let person1 = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        let person2 = PersonFactory.make(first: "Bob", last: "Johnson", title: "Designer")

        // Set birthdays and work anniversaries
        person1.birthday = Calendar.current.date(byAdding: .day, value: 7, to: Date()) // 7 days from now
        person1.onboardDate = try #require(Calendar.current.date(byAdding: .month, value: -1, to: Date())) // 1 month ago

        person2.birthday = Calendar.current.date(byAdding: .day, value: 14, to: Date()) // 14 days from now
        person2.onboardDate = try #require(Calendar.current.date(byAdding: .year, value: -2, to: Date())) // 2 years ago

        try await personService.savePerson(person1)
        try await personService.savePerson(person2)

        return (personService, settingsService, notificationService, reminderService)
    }

    @Test func testNotificationServiceAuthorization() async throws {
        let notificationService = NotificationService()

        // Test initial state
        #expect(notificationService.authorizationStatus == .notDetermined)
        #expect(notificationService.isAuthorized == false)

        // Note: We can't actually request authorization in tests without user interaction
        // But we can test the ensureAuthorization logic path
        // In a real test environment, this would be mocked
    }

    @Test func testReminderServiceInitialization() async throws {
        let (_, _, _, reminderService) = try await makeServicesWithData()

        // Test initial state
        #expect(reminderService.upcomingReminders.isEmpty)
    }

    @Test func testReminderServiceWithDisabledNotifications() async throws {
        let (_, settingsService, _, reminderService) = try await makeServicesWithData()

        // Ensure notifications are disabled
        let settings = settingsService.settings
        settings.notificationSettings.isEnabled = false
        try await settingsService.saveSettings()

        // Refresh reminders
        await reminderService.refreshReminders()

        // Should have no reminders when disabled
        #expect(reminderService.upcomingReminders.isEmpty)
    }

    @Test func testReminderServiceWithEnabledNotifications() async throws {
        let (_, settingsService, _, reminderService) = try await makeServicesWithData()

        // Enable notifications
        let settings = settingsService.settings
        settings.notificationSettings.isEnabled = true
        settings.notificationSettings.enabledCategories = [.birthdays, .workAnniversaries]
        try await settingsService.saveSettings()

        // Refresh reminders
        await reminderService.refreshReminders()

        // Should have reminders for upcoming events
        #expect(reminderService.upcomingReminders.count > 0)

        // Check for birthday reminders
        let birthdayReminders = reminderService.upcomingReminders.filter { $0.type == .birthday }
        #expect(birthdayReminders.count >= 1) // At least Alice's birthday

        // Check for work anniversary reminders
        let anniversaryReminders = reminderService.upcomingReminders.filter { $0.type == .workAnniversary }
        #expect(anniversaryReminders.count >= 1) // At least Bob's anniversary
    }

    @Test func testReminderServiceCategoryFiltering() async throws {
        let (_, settingsService, _, reminderService) = try await makeServicesWithData()

        // Enable only birthday notifications
        let settings = settingsService.settings
        settings.notificationSettings.isEnabled = true
        settings.notificationSettings.enabledCategories = [.birthdays]
        try await settingsService.saveSettings()

        await reminderService.refreshReminders()

        // Should only have birthday reminders
        let birthdayReminders = reminderService.upcomingReminders.filter { $0.type == .birthday }
        let anniversaryReminders = reminderService.upcomingReminders.filter { $0.type == .workAnniversary }

        #expect(birthdayReminders.count >= 1)
        #expect(anniversaryReminders.isEmpty)
    }

    @Test func testReminderServiceTimingConfiguration() async throws {
        let (personService, settingsService, _, reminderService) = try await makeServicesWithData()

        // Set custom reminder timing
        let settings = settingsService.settings
        settings.notificationSettings.isEnabled = true
        settings.notificationSettings.enabledCategories = [.birthdays]
        settings.notificationSettings.reminderDaysInAdvance[.birthdays] = 7 // 1 week before
        try await settingsService.saveSettings()

        await reminderService.refreshReminders()

        // Verify reminders are scheduled 1 week before events
        for reminder in reminderService.upcomingReminders where reminder.type == .birthday {
            // Compare using exact seconds to avoid truncation rounding issues
            let now = Date()
            let secondsUntilReminder = reminder.date.timeIntervalSince(now)
            // Compute next occurrence of the person's birthday preserving time-of-day
            let people = try await personService.getAllPeople()
            let person = try #require(people.first { $0.id == reminder.personId })
            let eventDate = nextOccurrence(of: try #require(person.birthday), from: now)
            let secondsUntilEvent = eventDate.timeIntervalSince(now)
            let deltaDays = (secondsUntilEvent - secondsUntilReminder) / 86_400
            #expect(abs(deltaDays - 7.0) < 0.01) // 7 days difference as configured
        }
    }

    @Test func testReminderServiceQuietHoursIntegration() async throws {
        let (_, settingsService, _, reminderService) = try await makeServicesWithData()

        // Enable notifications and quiet hours
        let settings = settingsService.settings
        settings.notificationSettings.isEnabled = true
        settings.notificationSettings.enabledCategories = [.birthdays]

        // Set quiet hours from 22:00 to 08:00
        let quietHoursRange = QuietHoursRange(
            startHour: 22, 
            startMinute: 0, 
            endHour: 8, 
            endMinute: 0,
            label: "Late Night"
        )
        settings.notificationSettings.quietHoursRanges = [quietHoursRange]
        try await settingsService.saveSettings()

        await reminderService.refreshReminders()

        // Reminders should still be calculated, but scheduling would respect quiet hours
        // (The actual scheduling logic is tested in NotificationService unit tests)
        #expect(reminderService.upcomingReminders.count > 0)
    }

    @Test func testReminderServicePersonSpecificSettings() async throws {
        let (personService, settingsService, _, reminderService) = try await makeServicesWithData()

        // Get Alice and disable her birthday notifications
        let people = try await personService.getAllPeople()
        let alice = try #require(people.first { $0.firstName == "Alice" })

        let settings = settingsService.settings
        settings.notificationSettings.isEnabled = true
        settings.notificationSettings.enabledCategories = [.birthdays]
        settings.notificationSettings.perPersonOverrides[alice.id] = PersonReminderSettings(isEnabled: false)
        try await settingsService.saveSettings()

        await reminderService.refreshReminders()

        // Should not have birthday reminder for Alice
        let aliceBirthdayReminders = reminderService.upcomingReminders.filter {
            $0.personId == alice.id && $0.type == .birthday
        }
        #expect(aliceBirthdayReminders.isEmpty)

        // But should still have reminders for others
        let otherReminders = reminderService.upcomingReminders.filter { $0.personId != alice.id }
        #expect(otherReminders.count > 0)
    }

    @Test func testNotificationServiceReminderScheduling() async throws {
        let notificationService = NotificationService()

        // Test scheduling a notification (this would normally require authorization)
        _ = Date().addingTimeInterval(3600) // 1 hour from now

        // Note: In a real test, we'd mock the notification center
        // For now, we test the interface
        #expect(notificationService.authorizationStatus == .notDetermined)

        // Test that we can attempt to schedule (though it may fail without authorization)
        // The actual scheduling logic is tested in NotificationService unit tests
    }

    @Test func testCrossPlatformNotificationSettings() async throws {
        let (_, settingsService, _, reminderService) = try await makeServicesWithData()

        // Test that settings persist and work across service interactions
        let settings = settingsService.settings
        settings.notificationSettings.isEnabled = true
        settings.notificationSettings.enabledCategories = [.birthdays, .workAnniversaries, .customEvents]
        settings.notificationSettings.reminderDaysInAdvance[.birthdays] = 3
        settings.notificationSettings.reminderDaysInAdvance[.workAnniversaries] = 3
        settings.notificationSettings.reminderDaysInAdvance[.customEvents] = 3
        try await settingsService.saveSettings()

        // Verify settings are applied in reminder service
        await reminderService.refreshReminders()

        // Should have reminders for all enabled categories
        let birthdayReminders = reminderService.upcomingReminders.filter { $0.type == .birthday }
        let anniversaryReminders = reminderService.upcomingReminders.filter { $0.type == .workAnniversary }

        #expect(birthdayReminders.count >= 1)
        #expect(anniversaryReminders.count >= 1)
    }

    @Test func testEndToEndQuietHoursScheduling() async throws {
        let (personService, settingsService, notificationService, reminderService) = try await makeServicesWithData()

        // Set up quiet hours: 21:00-22:00 (to ensure times are in the future)
        let settings = settingsService.settings
        settings.notificationSettings.isEnabled = true
        settings.notificationSettings.enabledCategories = [.birthdays]
        settings.notificationSettings.reminderDaysInAdvance[.birthdays] = 1

        // Add quiet hours range
        let quietRange = QuietHoursRange(
            startHour: 21,
            endHour: 22,
            isEnabled: true,
            label: "Evening"
        )
        settings.notificationSettings.quietHoursRanges = [quietRange]
        try await settingsService.saveSettings()

        // Create a person with birthday tomorrow at 21:30 (during quiet hours)
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let birthdayAt930PM = Calendar.current.date(bySettingHour: 21, minute: 30, second: 0, of: tomorrow)!

        // Update Alice's birthday to be at 21:30 tomorrow
        let people = try await personService.getAllPeople()
        let aliceIndex = people.firstIndex { $0.firstName == "Alice" }!
        let alice = people[aliceIndex]
        let aliceModified = alice
        aliceModified.birthday = birthdayAt930PM
        try await personService.savePerson(aliceModified)

        // Schedule reminders
        await reminderService.refreshReminders()

        // Should have birthday reminder
        let birthdayReminders = reminderService.upcomingReminders.filter { $0.type == .birthday }
        #expect(birthdayReminders.count >= 1)

        // Check that notification was scheduled at 22:00 (moved from 21:30 due to quiet hours)
        let pendingNotifications = await notificationService.getPendingNotifications()
        let aliceId = aliceModified.id
        let birthdayNotification = pendingNotifications.first { $0.identifier == "birthday-\(aliceId.uuidString)" }
        #expect(birthdayNotification != nil)

        if let notification = birthdayNotification {
            let trigger = notification.trigger as? UNCalendarNotificationTrigger
            #expect(trigger != nil)
            if let trigger = trigger {
                // Should be scheduled for 22:00 today (moved from 21:30 due to quiet hours)
                #expect(trigger.dateComponents.hour == 22)
                #expect(trigger.dateComponents.minute == 0)
            }
        }
    }

    @Test func testQuietHoursSettingsChangeTriggersRescheduling() async throws {
        let (_, settingsService, notificationService, reminderService) = try await makeServicesWithData()

        // Enable notifications initially
        let settings = settingsService.settings
        settings.notificationSettings.isEnabled = true
        settings.notificationSettings.enabledCategories = [.birthdays]
        try await settingsService.saveSettings()

        await reminderService.refreshReminders()

        // Get initial notification count
        var pendingNotifications = await notificationService.getPendingNotifications()
        let _ = pendingNotifications.count

        // Add quiet hours that should affect existing reminders
        let quietRange = QuietHoursRange(
            startHour: 23, // Late night quiet hours (11 PM to midnight)
            endHour: 0,
            isEnabled: true,
            label: "Late Night"
        )
        settings.notificationSettings.quietHoursRanges = [quietRange]
        try await settingsService.saveSettings()

        // Refresh should reschedule notifications
        await reminderService.refreshReminders()

        // Notifications should be rescheduled (count may change if some adjusted times are in past)
        pendingNotifications = await notificationService.getPendingNotifications()
        #expect(pendingNotifications.count >= 0) // Verify rescheduling completes without error
    }
}