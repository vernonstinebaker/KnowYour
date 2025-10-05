import XCTest
@testable import KnowYourCore

@MainActor
final class ReminderServiceTests: XCTestCase {
    
    var notificationService: NotificationService!
    var personService: PersonService!
    var settingsService: SettingsService!
    var reminderService: ReminderService!
    var persistenceService: InMemoryPersistenceService!
    
    override func setUp() async throws {
        persistenceService = InMemoryPersistenceService()
        personService = PersonService(persistenceService: persistenceService)
        settingsService = SettingsService(persistenceService: persistenceService)
        notificationService = NotificationService()
        reminderService = ReminderService(
            notificationService: notificationService,
            personService: personService,
            settingsService: settingsService
        )
    }
    
    override func tearDown() async throws {
        await notificationService.cancelAllNotifications()
        reminderService = nil
        notificationService = nil
        settingsService = nil
        personService = nil
        persistenceService = nil
    }
    
    func testInitialState() {
        XCTAssertTrue(reminderService.upcomingReminders.isEmpty)
    }
    
    func testRefreshRemindersWithDisabledNotifications() async throws {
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
        XCTAssertTrue(reminderService.upcomingReminders.isEmpty)
    }
    
    func testRefreshRemindersWithEnabledNotifications() async throws {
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
        XCTAssertEqual(reminderService.upcomingReminders.count, 1)
        let reminder = reminderService.upcomingReminders[0]
        XCTAssertEqual(reminder.type, .birthday)
        XCTAssertEqual(reminder.personName, "John Doe")
        XCTAssertTrue(reminder.body.contains("7 days"))
    }
    
    func testBirthdayReminderCalculation() async throws {
        // Test birthday reminder calculation
        let birthday = Calendar.current.date(byAdding: .day, value: 3, to: Date())!
        let person = Person(
            firstName: "Jane",
            lastName: "Smith",
            birthday: birthday,
            onboardDate: Date()
        )
        
        let reminders = reminderService.calculateReminders(for: person)
        
        XCTAssertEqual(reminders.count, 1)
        let reminder = reminders[0]
        XCTAssertEqual(reminder.type, .birthday)
        XCTAssertEqual(reminder.personName, "Jane Smith")
        XCTAssertTrue(reminder.body.contains("3 days"))
    }
    
    func testWorkAnniversaryReminderCalculation() async throws {
        // Test work anniversary reminder calculation
        let onboardDate = Calendar.current.date(byAdding: .year, value: -2, to: Date())!
        let person = Person(
            firstName: "Bob",
            lastName: "Johnson",
            birthday: nil,
            onboardDate: onboardDate
        )
        
        let reminders = reminderService.calculateReminders(for: person)
        
        XCTAssertEqual(reminders.count, 1)
        let reminder = reminders[0]
        XCTAssertEqual(reminder.type, .workAnniversary)
        XCTAssertEqual(reminder.personName, "Bob Johnson")
        XCTAssertTrue(reminder.body.contains("2 years"))
    }
    
    func testCustomEventReminderCalculation() async throws {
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
        
        XCTAssertEqual(reminders.count, 1)
        let reminder = reminders[0]
        XCTAssertEqual(reminder.type, .customEvent)
        XCTAssertEqual(reminder.personName, "Alice Brown")
        XCTAssertTrue(reminder.body.contains("5 days"))
    }
    
    func testReminderDateCalculation() {
        // Test reminder date calculation for birthday
        let birthday = Date() // Today
        let daysInAdvance = 1
        
        let reminderDate = reminderService.calculateReminderDate(for: birthday, daysInAdvance: daysInAdvance)
        
        // Should be 1 day before next year's birthday
        XCTAssertNotNil(reminderDate)
        if let reminderDate = reminderDate {
            let calendar = Calendar.current
            let components = calendar.dateComponents([.year], from: reminderDate, to: Date())
            XCTAssertEqual(components.year, 0) // Same year
        }
    }
    
    func testDisabledCategory() async throws {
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
        XCTAssertTrue(reminders.isEmpty)
    }
    
    func testPerPersonOverride() async throws {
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
        XCTAssertTrue(reminders.isEmpty)
    }
}