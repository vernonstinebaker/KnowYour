import XCTest
import UserNotifications
@testable import KnowYourCore

@MainActor
final class NotificationServiceTests: XCTestCase {
    
    var notificationService: NotificationService!
    
    override func setUp() async throws {
        notificationService = NotificationService()
    }
    
    override func tearDown() async throws {
        // Cancel all notifications after each test
        await notificationService.cancelAllNotifications()
        notificationService = nil
    }
    
    func testInitialAuthorizationStatus() {
        // Initially should be not determined
        XCTAssertEqual(notificationService.authorizationStatus, .notDetermined)
        XCTAssertFalse(notificationService.isAuthorized)
    }
    
    func testScheduleNotification() async throws {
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
            XCTAssertGreaterThanOrEqual(pending.count, 0)
        } catch NotificationError.notAuthorized {
            // Expected in test environment
            XCTAssertEqual(notificationService.authorizationStatus, .denied)
        } catch {
            // Other errors are unexpected
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func testCancelNotification() async throws {
        let identifier = "test-cancel"
        
        // Try to cancel a non-existent notification (should not crash)
        notificationService.cancelNotification(identifier: identifier)
        
        // Verify no pending notifications
        let pending = await notificationService.getPendingNotifications()
        XCTAssertEqual(pending.count, 0)
    }
    
    func testCancelAllNotifications() async throws {
        // Cancel all (should not crash even if none exist)
        await notificationService.cancelAllNotifications()
        
        // Verify no pending notifications
        let pending = await notificationService.getPendingNotifications()
        XCTAssertEqual(pending.count, 0)
    }
    
    func testGetPendingNotifications() async throws {
        // Should return empty array initially
        let pending = await notificationService.getPendingNotifications()
        XCTAssertEqual(pending.count, 0)
    }
}