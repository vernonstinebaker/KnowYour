import Foundation
import Observation
import UserNotifications

/// Service for managing local notifications and reminders
@MainActor
@Observable
public class NotificationService: NSObject {
    public var authorizationStatus: UNAuthorizationStatus = .notDetermined
    public var isAuthorized: Bool = false

    @ObservationIgnored private var notificationCenter: UNUserNotificationCenter?

    public override init() {
        super.init()
        let args = ProcessInfo.processInfo.arguments
        let env = ProcessInfo.processInfo.environment
        let isRunningTests = env["XCTestConfigurationFilePath"] != nil || env["XCTestBundlePath"] != nil
        if !(args.contains("-UITesting") || isRunningTests) {
            notificationCenter = UNUserNotificationCenter.current()
            notificationCenter?.delegate = self
        }
    }

    /// Request notification authorization from the user
    public func requestAuthorization(options: UNAuthorizationOptions = [.alert, .badge, .sound]) async throws -> Bool {
        guard let notificationCenter else { return false }
        let granted = try await notificationCenter.requestAuthorization(options: options)
        await refreshAuthorizationStatus()
        return granted
    }

    /// Request notification authorization if not already authorized
    public func ensureAuthorization() async throws -> Bool {
        await refreshAuthorizationStatus()
        if isAuthorized { return true }
        return try await requestAuthorization()
    }

    /// Schedule a local notification
    public func scheduleNotification(
        identifier: String,
        title: String,
        body: String,
        date: Date,
        sound: UNNotificationSound = .default
    ) async throws {
        await refreshAuthorizationStatus()
        guard isAuthorized else {
            throw NotificationError.notAuthorized
        }
        guard let notificationCenter else { return }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = sound

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        try await notificationCenter.add(request)
    }

    /// Cancel a specific notification
    public func cancelNotification(identifier: String) {
        guard let notificationCenter else { return }
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [identifier])
        notificationCenter.removeDeliveredNotifications(withIdentifiers: [identifier])
    }

    /// Cancel all notifications
    public func cancelAllNotifications() {
        guard let notificationCenter else { return }
        notificationCenter.removeAllPendingNotificationRequests()
        notificationCenter.removeAllDeliveredNotifications()
    }

    /// Get pending notification requests
    public func getPendingNotifications() async -> [UNNotificationRequest] {
        guard let notificationCenter else { return [] }
        return await notificationCenter.pendingNotificationRequests()
    }

    /// Refresh authorization status
    @MainActor
    public func refreshAuthorizationStatus() async {
        guard let notificationCenter else { return }
        let settings = await notificationCenter.notificationSettings()
        authorizationStatus = settings.authorizationStatus
        isAuthorized = (authorizationStatus == .authorized || authorizationStatus == .provisional)
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationService: UNUserNotificationCenterDelegate {
    public nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Handle notification presentation when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }

    public nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // Handle notification response (user tapped notification)
        completionHandler()
    }
}

// MARK: - Error Handling

public enum NotificationError: LocalizedError {
    case notAuthorized

    public var errorDescription: String? {
        switch self {
        case .notAuthorized:
            "Notification authorization is required to schedule reminders"
        }
    }
}
