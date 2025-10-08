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
        let (personService, settingsService, notificationService, reminderService) = try await makeServicesWithData()

        // Test initial state
        #expect(reminderService.upcomingReminders.isEmpty)
    }

    @Test func testReminderServiceWithDisabledNotifications() async throws {
        let (personService, settingsService, notificationService, reminderService) = try await makeServicesWithData()

        // Ensure notifications are disabled
        var settings = await settingsService.settings
        settings.notificationSettings.isEnabled = false
        try await settingsService.saveSettings()

        // Refresh reminders
        await reminderService.refreshReminders()

        // Should have no reminders when disabled
        #expect(reminderService.upcomingReminders.isEmpty)
    }

    @Test func testReminderServiceWithEnabledNotifications() async throws {
        let (personService, settingsService, notificationService, reminderService) = try await makeServicesWithData()

        // Enable notifications
        var settings = await settingsService.settings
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
        let (personService, settingsService, notificationService, reminderService) = try await makeServicesWithData()

        // Enable only birthday notifications
        var settings = await settingsService.settings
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
        let (personService, settingsService, notificationService, reminderService) = try await makeServicesWithData()

        // Set custom reminder timing
        var settings = await settingsService.settings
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
            #expect(abs(deltaDays - 7.0) < 0.01) // ~7 days difference accounting for sub-day drift
        }
    }

    @Test func testReminderServiceQuietHoursIntegration() async throws {
        let (personService, settingsService, notificationService, reminderService) = try await makeServicesWithData()

        // Enable notifications and quiet hours
        var settings = await settingsService.settings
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
        let (personService, settingsService, notificationService, reminderService) = try await makeServicesWithData()

        // Get Alice and disable her birthday notifications
        let people = try await personService.getAllPeople()
        let alice = try #require(people.first { $0.firstName == "Alice" })

        var settings = await settingsService.settings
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
        let futureDate = Date().addingTimeInterval(3600) // 1 hour from now

        // Note: In a real test, we'd mock the notification center
        // For now, we test the interface
        #expect(notificationService.authorizationStatus == .notDetermined)

        // Test that we can attempt to schedule (though it may fail without authorization)
        // The actual scheduling logic is tested in NotificationService unit tests
    }

    @Test func testCrossPlatformNotificationSettings() async throws {
        let (personService, settingsService, notificationService, reminderService) = try await makeServicesWithData()

        // Test that settings persist and work across service interactions
        var settings = await settingsService.settings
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
}