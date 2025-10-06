import Foundation
import UserNotifications
import Combine

/// Service for managing local notifications and reminders
@MainActor
public class NotificationService: NSObject, ObservableObject {
    @Published public private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @Published public private(set) var isAuthorized = false
    
    private let notificationCenter = UNUserNotificationCenter.current()
    
    public override init() {
        super.init()
        notificationCenter.delegate = self
        Task {
            await updateAuthorizationStatus()
        }
    }
    
    /// Request notification authorization from the user
    public func requestAuthorization() async throws -> Bool {
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        let granted = try await notificationCenter.requestAuthorization(options: options)
        
        await updateAuthorizationStatus()
        return granted
    }
    
    /// Request notification authorization if not already authorized
    public func ensureAuthorization() async throws -> Bool {
        await updateAuthorizationStatus()
        if isAuthorized {
            return true
        }
        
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
        // Ensure authorization status is up to date before checking
        await updateAuthorizationStatus()
        
        guard isAuthorized else {
            throw NotificationError.notAuthorized
        }
        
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
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [identifier])
        notificationCenter.removeDeliveredNotifications(withIdentifiers: [identifier])
    }
    
    /// Cancel all notifications
    public func cancelAllNotifications() {
        notificationCenter.removeAllPendingNotificationRequests()
        notificationCenter.removeAllDeliveredNotifications()
    }
    
    /// Get pending notification requests
    public func getPendingNotifications() async -> [UNNotificationRequest] {
        return await notificationCenter.pendingNotificationRequests()
    }
    
    /// Update authorization status
    private func updateAuthorizationStatus() async {
        let settings = await notificationCenter.notificationSettings()
        authorizationStatus = settings.authorizationStatus
        isAuthorized = settings.authorizationStatus == .authorized
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension NotificationService: UNUserNotificationCenterDelegate {
    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Handle notification presentation when app is in foreground
        completionHandler([.banner, .sound])
    }
    
    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // Handle notification response (user tapped notification)
        // Could be extended to handle deep linking or custom actions
        completionHandler()
    }
}

// MARK: - Errors
public enum NotificationError: LocalizedError {
    case notAuthorized
    
    public var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Notification authorization is required to schedule reminders"
        }
    }
}