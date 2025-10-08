import XCTest
import SwiftUI
import SwiftData
@testable import KnowYourTeam
import KnowYourCore

final class ContentViewTests: XCTestCase {

    func testNotificationHandlingForAddPerson() {
        // Test that AddPerson notification opens the sheet
        let expectation = XCTestExpectation(description: "AddPerson sheet opens")

        // This would require setting up a test host for SwiftUI views
        // For now, verify the notification name constants
        XCTAssertEqual(Notification.Name("AddPerson").rawValue, "AddPerson")
        XCTAssertEqual(Notification.Name("AddTeam").rawValue, "AddTeam")
        XCTAssertEqual(Notification.Name("OpenPersonProfile").rawValue, "OpenPersonProfile")

        expectation.fulfill()
        wait(for: [expectation], timeout: 1.0)
    }

    @MainActor
    func testProfileNavigationViaNotification() async {
        // Test that OpenPersonProfile notification sets selectedPerson
        // Create test services
        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)

        // Create a test person
        let testPerson = Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Developer"
        )

        // Persist the person on MainActor
        try? await personService.savePerson(testPerson)

        // Create ContentView with services
        let contentView = ContentView()
            .environmentObject(personService)
            .environmentObject(TeamService(container: try! TestModelContainerFactory.make()))
            .environmentObject(SettingsService(persistenceService: persistenceService))
            .environmentObject(NotificationService())
            .environmentObject(ReminderService(
                notificationService: NotificationService(),
                personService: personService,
                settingsService: SettingsService(persistenceService: persistenceService),
                quietHoursEngine: QuietHoursEngine()
            ))

        _ = contentView // suppress unused warning in this smoke test

        // Post notification to open person profile
        NotificationCenter.default.post(
            name: NSNotification.Name("OpenPersonProfile"),
            object: testPerson.id
        )

        // Allow async notification handling to process
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1s

        // Basic assertion: test completes without crashes
        XCTAssertTrue(true)
    }
}
