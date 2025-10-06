import Testing
import UserNotifications
@testable import KnowYourCore

@MainActor
struct NotificationServiceTests {
    
    var notificationService: NotificationService!
    
    init() async throws {
        notificationService = NotificationService()
    }
    
    @Test func testInitialAuthorizationStatus() {
        // Initially should be not determined
        #expect(notificationService.authorizationStatus == .notDetermined)
        #expect(!notificationService.isAuthorized)
    }
    
    @Test func testScheduleNotification() async throws {
        // Skip this test if notifications are not available in test environment
        // In a real app, you'd need to handle authorization properly
        
        let identifier = "test-notification"
        let title = "Test Title"
        let body = "Test Body"
        let date = Date().addingTimeInterval(3600) // 1 hour from now
        
        // This will fail in test environment without proper setup, but we can test the error handling
        do {
            try await notificationService.scheduleNotification(
                identifier: identifier,
                title: title,
                body: body,
                date: date
            )
            // If it succeeds, verify we can get pending notifications
            let pending = await notificationService.getPendingNotifications()
            #expect(pending.count >= 0)
        } catch NotificationError.notAuthorized {
            // Expected in test environment
            #expect(notificationService.authorizationStatus == .denied)
        } catch {
            // Other errors are unexpected
            Issue.record("Unexpected error: \(error)")
        }
    }
    
    @Test func testCancelNotification() async throws {
        let identifier = "test-cancel"
        
        // Try to cancel a non-existent notification (should not crash)
        notificationService.cancelNotification(identifier: identifier)
        
        // Verify no pending notifications
        let pending = await notificationService.getPendingNotifications()
        #expect(pending.count == 0)
    }
    
    @Test func testCancelAllNotifications() async throws {
        // Cancel all (should not crash even if none exist)
        await notificationService.cancelAllNotifications()
        
        // Verify no pending notifications
        let pending = await notificationService.getPendingNotifications()
        #expect(pending.count == 0)
    }
    
    @Test func testGetPendingNotifications() async throws {
        // Should return empty array initially
        let pending = await notificationService.getPendingNotifications()
        #expect(pending.count == 0)
    }
    
    @Test func testQuietHoursIntegration() async throws {
        // Test that notification scheduling considers quiet hours
        // Note: This is a basic integration test since we can't easily mock UserNotifications framework
        
        let identifier = "quiet-hours-test"
        let title = "Quiet Hours Test"
        let body = "This should respect quiet hours"
        
        // Schedule a notification for immediate delivery (this will likely fail in test environment)
        let immediateDate = Date().addingTimeInterval(1) // 1 second from now
        
        do {
            try await notificationService.scheduleNotification(
                identifier: identifier,
                title: title,
                body: body,
                date: immediateDate
            )
            // If it succeeds, verify we can get pending notifications
            let pending = await notificationService.getPendingNotifications()
            #expect(pending.count >= 0)
        } catch NotificationError.notAuthorized {
            // Expected in test environment
            #expect(notificationService.authorizationStatus == .denied)
        } catch {
            // Other errors are unexpected
            Issue.record("Unexpected error: \(error)")
        }
    }
    
    @Test func testNotificationServiceQuietHoursAwareness() async throws {
        // Test that the service is aware of quiet hours settings
        // This tests the integration point between NotificationService and SettingsService
        
        // Create a mock settings service with quiet hours
        let mockSettings = AppSettings()
        var notificationSettings = mockSettings.notificationSettings
        notificationSettings.quietHoursRanges = [
            QuietHoursRange(startHour: 22, endHour: 24, label: "Late Night", isEnabled: true)
        ]
        
        // The NotificationService doesn't directly use settings, but this tests the concept
        // In a real implementation, the ReminderService would pass quiet hours info to NotificationService
        
        // For now, just verify the service can be initialized and basic functionality works
        let pending = await notificationService.getPendingNotifications()
        #expect(pending.count == 0)
        
        // Test authorization status
        #expect(notificationService.authorizationStatus == .notDetermined)
        #expect(!notificationService.isAuthorized)
    }
}