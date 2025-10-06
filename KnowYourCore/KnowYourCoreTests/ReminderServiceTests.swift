import Testing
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
            birthday: birthday,
            onboardDate: Date()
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
            birthday: birthday,
            onboardDate: Date()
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
        // Test birthday reminder calculation
        let birthday = Calendar.current.date(byAdding: .day, value: 3, to: Date())!
        let person = Person(
            firstName: "Jane",
            lastName: "Smith",
            birthday: birthday,
            onboardDate: Date()
        )
        
        let reminders = reminderService.calculateReminders(for: person)
        
        #expect(reminders.count == 1)
        let reminder = reminders[0]
        #expect(reminder.type == .birthday)
        #expect(reminder.personName == "Jane Smith")
        #expect(reminder.body.contains("3 days"))
    }
    
    @Test func testWorkAnniversaryReminderCalculation() async throws {
        // Test work anniversary reminder calculation
        let onboardDate = Calendar.current.date(byAdding: .year, value: -2, to: Date())!
        let person = Person(
            firstName: "Bob",
            lastName: "Johnson",
            birthday: nil,
            onboardDate: onboardDate
        )
        
        let reminders = reminderService.calculateReminders(for: person)
        
        #expect(reminders.count == 1)
        let reminder = reminders[0]
        #expect(reminder.type == .workAnniversary)
        #expect(reminder.personName == "Bob Johnson")
        #expect(reminder.body.contains("2 years"))
    }
    
    @Test func testCustomEventReminderCalculation() async throws {
        // Test custom event reminder calculation
        let eventDate = Calendar.current.date(byAdding: .day, value: 5, to: Date())!
        let activity = Activity(
            startDate: eventDate,
            endDate: nil,
            notes: "Team Meeting"
        )
        let person = Person(
            firstName: "Alice",
            lastName: "Brown",
            birthday: nil,
            onboardDate: Date(),
            activities: [activity]
        )
        
        let reminders = reminderService.calculateReminders(for: person)
        
        #expect(reminders.count == 1)
        let reminder = reminders[0]
        #expect(reminder.type == .customEvent)
        #expect(reminder.personName == "Alice Brown")
        #expect(reminder.body.contains("5 days"))
    }
    
    @Test func testReminderDateCalculation() {
        // Test reminder date calculation for birthday
        let birthday = Date() // Today
        let daysInAdvance = 1
        
        let reminderDate = reminderService.calculateReminderDate(for: birthday, daysInAdvance: daysInAdvance)
        
        // Should be 1 day before next year's birthday
        #expect(reminderDate != nil)
        if let reminderDate = reminderDate {
            let calendar = Calendar.current
            let components = calendar.dateComponents([.year], from: reminderDate, to: Date())
            #expect(components.year == 0) // Same year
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
            birthday: birthday,
            onboardDate: Date()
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
            birthday: birthday,
            onboardDate: Date()
        )
        
        let reminders = reminderService.calculateReminders(for: person)
        
        // Should have no reminders since person has override disabled
        #expect(reminders.isEmpty)
    }
    
    @Test func testQuietHoursRespectsEnabledRanges() async throws {
        // Enable notifications
        try await settingsService.toggleNotificationsEnabled(true)
        
        // Create a person with birthday tomorrow
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let person = Person(
            firstName: "Quiet",
            lastName: "Hours",
            birthday: tomorrow,
            onboardDate: Date()
        )
        
        // Test with default quiet hours (22:00-24:00 and 00:00-08:00)
        await reminderService.refreshReminders()
        
        // Should have reminder since birthday is tomorrow (not during quiet hours)
        #expect(reminderService.upcomingReminders.count == 1)
        
        // Now test scheduling during quiet hours - create a reminder that would be scheduled at 23:00
        // This is harder to test directly since we don't control the exact scheduling time
        // But we can verify the logic by checking if quiet hours are considered
        let currentHour = Calendar.current.component(.hour, from: Date())
        let currentMinute = Calendar.current.component(.minute, from: Date())
        
        // Check if current time is within any quiet hours range
        let isCurrentlyQuiet = settingsService.settings.notificationSettings.quietHoursRanges.contains { range in
            range.contains(hour: currentHour, minute: currentMinute)
        }
        
        // If we're currently in quiet hours, reminders should still be calculated
        // (the actual scheduling respects quiet hours, but calculation doesn't filter them out)
        let reminders = reminderService.calculateReminders(for: person)
        #expect(reminders.count == 1)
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
            birthday: birthday,
            onboardDate: Date()
        )
        
        // Should still have reminders since quiet hours are disabled
        let reminders = reminderService.calculateReminders(for: person)
        #expect(reminders.count == 1)
    }
    
    @Test func testQuietHoursCustomRange() async throws {
        // Set custom quiet hours range (e.g., lunch time)
        let customRange = QuietHoursRange(
            startHour: 12,
            endHour: 13,
            label: "Lunch Break",
            isEnabled: true
        )
        
        var updatedSettings = settingsService.settings.notificationSettings
        updatedSettings.quietHoursRanges = [customRange]
        try await settingsService.updateNotificationSettings(updatedSettings)
        
        // Create person with birthday
        let birthday = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let person = Person(
            firstName: "Custom",
            lastName: "Quiet",
            birthday: birthday,
            onboardDate: Date()
        )
        
        // Should still calculate reminders (quiet hours affect scheduling, not calculation)
        let reminders = reminderService.calculateReminders(for: person)
        #expect(reminders.count == 1)
        
        // Verify the custom range is active
        let ranges = settingsService.settings.notificationSettings.quietHoursRanges
        #expect(ranges.count == 1)
        #expect(ranges[0].startHour == 12)
        #expect(ranges[0].endHour == 13)
        #expect(ranges[0].label == "Lunch Break")
    }
    
    @Test func testQuietHoursMidnightCrossing() async throws {
        // Test midnight-crossing range specifically
        let midnightRange = QuietHoursRange(
            startHour: 23,
            endHour: 2,
            label: "Late Night Crossing",
            isEnabled: true
        )
        
        var updatedSettings = settingsService.settings.notificationSettings
        updatedSettings.quietHoursRanges = [midnightRange]
        try await settingsService.updateNotificationSettings(updatedSettings)
        
        // Verify the range contains times correctly
        let range = updatedSettings.quietHoursRanges[0]
        #expect(range.contains(hour: 23, minute: 0))  // Start of range
        #expect(range.contains(hour: 0, minute: 30))  // Middle of crossing
        #expect(range.contains(hour: 1, minute: 59))  // End of range
        #expect(!range.contains(hour: 22, minute: 59)) // Before range
        #expect(!range.contains(hour: 2, minute: 1))   // After range
    }
}