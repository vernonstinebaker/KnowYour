import Foundation
import Combine

/// Service for calculating and scheduling reminders for important dates
@MainActor
public class ReminderService: ObservableObject {
    @Published public private(set) var upcomingReminders: [Reminder] = []
    
    private let notificationService: NotificationService
    private let personService: PersonService
    private let settingsService: SettingsService
    private let quietHoursEngine: QuietHoursEvaluating
    
    private var cancellables = Set<AnyCancellable>()
    
    public init(
        notificationService: NotificationService,
        personService: PersonService,
        settingsService: SettingsService,
        quietHoursEngine: QuietHoursEvaluating
    ) {
        self.notificationService = notificationService
        self.personService = personService
        self.settingsService = settingsService
        self.quietHoursEngine = quietHoursEngine
        
        setupObservers()
    }
    
    /// Calculate and schedule reminders for all people
    public func refreshReminders() async {
        guard settingsService.settings.notificationSettings.isEnabled else {
            notificationService.cancelAllNotifications()
            upcomingReminders = []
            print("ReminderService: Notifications disabled, cancelling all reminders")
            return
        }
        
        do {
            let people = try await personService.getAllPeople()
            print("ReminderService: Processing \(people.count) people for reminders")
            
            var reminders: [Reminder] = []
            var processingErrors: [String] = []
            
            for person in people {
                do {
                    let personReminders = try calculateReminders(for: person)
                    reminders.append(contentsOf: personReminders)
                } catch {
                    let errorMsg = "Failed to calculate reminders for \(person.displayName): \(error.localizedDescription)"
                    processingErrors.append(errorMsg)
                    print("ReminderService: \(errorMsg)")
                }
            }
            
            if !processingErrors.isEmpty {
                print("ReminderService: Completed with \(processingErrors.count) processing errors")
            }
            
            // Sort by date and limit to reasonable number
            reminders.sort { $0.date < $1.date }
            upcomingReminders = Array(reminders.prefix(50))
            
            print("ReminderService: Calculated \(reminders.count) total reminders, showing \(upcomingReminders.count) upcoming")
            
            // Schedule notifications
            await scheduleNotifications(for: upcomingReminders)
        } catch {
            print("ReminderService: Critical error refreshing reminders: \(error.localizedDescription)")
            // Keep existing reminders on error to avoid losing them completely
        }
    }
    
    /// Refresh upcoming reminders and schedule notifications with the OS
    public func scheduleReminders() async {
        await refreshReminders()
    }
    
    /// Calculate reminders for a specific person
    private func calculateReminders(for person: Person) throws -> [Reminder] {
        var reminders: [Reminder] = []
        let settings = settingsService.settings.notificationSettings
        
        // Check if this person has custom overrides
        let personOverride = settings.perPersonOverrides[person.id]
        let isEnabled = personOverride?.isEnabled ?? true
        
        guard isEnabled else { return reminders }
        
        // Birthday reminders
        if settings.enabledCategories.contains(.birthdays),
           let birthday = person.birthday {
            let reminderDays = personOverride?.customReminderDays ??
                               settings.reminderDaysInAdvance[.birthdays] ?? 1
            
            if let reminderDate = calculateReminderDate(for: birthday, daysInAdvance: reminderDays) {
                let reminder = Reminder(
                    id: "birthday-\(person.id.uuidString)",
                    personId: person.id,
                    personName: person.displayName,
                    type: .birthday,
                    date: reminderDate,
                    title: "Birthday Reminder",
                    body: "\(person.displayName)'s birthday is in \(reminderDays) day\(reminderDays == 1 ? "" : "s")"
                )
                reminders.append(reminder)
            }
        }
        
        // Work anniversary reminders
        if settings.enabledCategories.contains(.workAnniversaries) {
            let reminderDays = personOverride?.customReminderDays ??
                               settings.reminderDaysInAdvance[.workAnniversaries] ?? 3
            
            if let reminderDate = calculateReminderDate(for: person.onboardDate, daysInAdvance: reminderDays) {
                let years = Calendar.current.dateComponents([.year], from: person.onboardDate, to: Date()).year ?? 0
                let reminder = Reminder(
                    id: "anniversary-\(person.id.uuidString)",
                    personId: person.id,
                    personName: person.displayName,
                    type: .workAnniversary,
                    date: reminderDate,
                    title: "Work Anniversary Reminder",
                    body: "\(person.displayName)'s work anniversary (\(years) year\(years == 1 ? "" : "s")) is in \(reminderDays) day\(reminderDays == 1 ? "" : "s")"
                )
                reminders.append(reminder)
            }
        }
        
        // Custom event reminders (based on activities)
        if settings.enabledCategories.contains(.customEvents) {
            let reminderDays = personOverride?.customReminderDays ??
                               settings.reminderDaysInAdvance[.customEvents] ?? 1
            
            for activity in person.activities where activity.startDate > Date() {
                if let reminderDate = calculateReminderDate(for: activity.startDate, daysInAdvance: reminderDays) {
                    let reminder = Reminder(
                        id: "activity-\(activity.id.uuidString)",
                        personId: person.id,
                        personName: person.displayName,
                        type: .customEvent,
                        date: reminderDate,
                        title: "Upcoming Event",
                        body: "\(activity.notes ?? "Event") for \(person.displayName) in \(reminderDays) day\(reminderDays == 1 ? "" : "s")"
                    )
                    reminders.append(reminder)
                }
            }
        }
        
        return reminders
    }
    
    /// Calculate the reminder date for an event date
    private func calculateReminderDate(for eventDate: Date, daysInAdvance: Int) -> Date? {
        let calendar = Calendar.current
        
        // Get this year's occurrence of the event, preserving time-of-day
        let now = Date()
        var eventComponents = calendar.dateComponents([.month, .day, .hour, .minute, .second, .nanosecond], from: eventDate)
        eventComponents.year = calendar.component(.year, from: now)
        
        guard var thisYearEvent = calendar.date(from: eventComponents) else { return nil }
        
        // If this year's event has passed, use next year's
        if thisYearEvent < now {
            eventComponents.year = calendar.component(.year, from: now) + 1
            guard let nextYearEvent = calendar.date(from: eventComponents) else { return nil }
            thisYearEvent = nextYearEvent
        }
        
        // Calculate reminder date by subtracting whole days, keeping the event time
        guard let reminderDate = calendar.date(byAdding: .day, value: -daysInAdvance, to: thisYearEvent) else {
            return nil
        }
        
        // Apply quiet hours adjustment to the reminder date
        let adjustedReminderDate = quietHoursEngine.nextAllowedDeliveryDate(
            from: reminderDate,
            ranges: settingsService.settings.notificationSettings.quietHoursRanges
        )
        
        // Only return if reminder is in the future and within reasonable bounds
        let daysUntilReminder = calendar.dateComponents([.day], from: now, to: adjustedReminderDate).day ?? 0
        return daysUntilReminder >= 0 && daysUntilReminder <= 365 ? adjustedReminderDate : nil
    }
    
    /// Schedule notifications for reminders
    private func scheduleNotifications(for reminders: [Reminder]) async {
        notificationService.cancelAllNotifications()
        
        for reminder in reminders {
            // Reminder date is already adjusted for quiet hours, so schedule directly
            do {
                try await notificationService.scheduleNotification(
                    identifier: reminder.id,
                    title: reminder.title,
                    body: reminder.body,
                    date: reminder.date
                )
            } catch NotificationError.notAuthorized {
                // Log but don't crash - user hasn't granted notification permissions
                print("ReminderService: Cannot schedule reminder '\(reminder.id)' - notifications not authorized. User needs to grant permission in Settings.")
            } catch {
                // Log other errors but continue with other reminders
                print("ReminderService: Failed to schedule reminder '\(reminder.id)': \(error.localizedDescription)")
            }
        }
    }
    
    /// Set up observers for settings and data changes
    private func setupObservers() {
        // Observe notification settings changes
        settingsService.objectWillChange
            .debounce(for: .seconds(0.5), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { [weak self] in
                    await self?.refreshReminders()
                }
            }
            .store(in: &cancellables)
        
        // Observe person data changes (this would need to be implemented in PersonService)
        // For now, we'll rely on manual refresh calls
    }
}

/// Represents a scheduled reminder
public struct Reminder: Identifiable, Hashable {
    public let id: String
    public let personId: UUID
    public let personName: String
    public let type: ReminderType
    public let date: Date
    public let title: String
    public let body: String
    
    public var isUpcoming: Bool {
        date > Date()
    }
}

/// Types of reminders that can be scheduled
public enum ReminderType {
    case birthday
    case workAnniversary
    case customEvent
}