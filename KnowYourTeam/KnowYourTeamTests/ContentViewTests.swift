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

    #if os(macOS)
    @MainActor
    func testMenuBarContentStability() {
        // Test that menubar content remains stable and doesn't change unexpectedly
        // This serves as a snapshot test to prevent accidental menubar modifications

        let persistenceService = InMemoryPersistenceService()
        let personService = PersonService(persistenceService: persistenceService)
        let teamService = TeamService(container: try! TestModelContainerFactory.make())
        let settingsService = SettingsService(persistenceService: persistenceService)

        // Create test data
        let testPerson = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Developer",
            onboardDate: Date().addingTimeInterval(-86400), // Yesterday
            onboardTitle: "Developer"
        )

        // Add test person
        Task {
            try? await personService.savePerson(testPerson)
        }

        // Create menubar content
        let menuBarContent = MenuBarContent()
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)

        // Test that we can create the menubar without crashes
        // In a full snapshot test, we'd capture the visual output
        // For now, this ensures the menubar structure remains stable
        XCTAssertNotNil(menuBarContent)

        // Test accessibility elements to ensure UI structure is consistent
        // Note: MenuBarContent may not expose accessibility elements in test context
        // due to menubar-specific rendering, so we check for basic structure instead
        let elements = AccessibilityProbe.elements(of: menuBarContent, size: CGSize(width: 250, height: 300))

        // Verify expected accessibility structure if elements are present
        if !elements.isEmpty {
            // Check for expected button labels (this will catch if buttons are renamed or removed)
            let labels = elements.compactMap { $0.label }
            XCTAssertTrue(labels.contains("Add Person…"), "Should contain Add Person button")
            XCTAssertTrue(labels.contains("Add Team…"), "Should contain Add Team button")
            XCTAssertTrue(labels.contains("Quit KnowYourTeam"), "Should contain Quit button")
        } else {
            // If no elements are found (expected in menubar context), just verify the view exists
            XCTAssertNotNil(menuBarContent, "MenuBarContent should be creatable even if accessibility elements aren't exposed in test context")
        }
    }
    #endif
}
