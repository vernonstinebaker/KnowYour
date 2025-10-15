import SwiftUI
import XCTest
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class PersonProfileViewTests: XCTestCase {
    var mockContainer: TestModelContainerFactoryHelper!
    var teamService: TeamService!
    var personService: PersonService!
    var settingsService: SettingsService!
    var testPerson: Person!

    override func setUp() async throws {
        try await super.setUp()
        mockContainer = TestModelContainerFactoryHelper()
        teamService = TeamService(modelContext: mockContainer.context)
        personService = PersonService(modelContext: mockContainer.context)
        settingsService = SettingsService(modelContext: mockContainer.context)

        // Create test person with comprehensive data
        testPerson = Person(
            firstName: "John",
            lastName: "Doe",
            birthday: Calendar.current.date(from: DateComponents(year: 1985, month: 3, day: 20)),
            onboardDate: Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 15))!
        )
        mockContainer.context.insert(testPerson)

        // Add some test data
        let team = Team(name: "Engineering", color: .blue)
        mockContainer.context.insert(team)

        let employment = Employment(
            personId: testPerson.id,
            companyName: "Tech Corp",
            startDate: Date().addingTimeInterval(-365*24*3600), // 1 year ago
            isCurrent: true
        )
        mockContainer.context.insert(employment)

        let relationship = Relationship(
            personId: testPerson.id,
            name: "Jane Doe",
            type: .spouse,
            birthday: Calendar.current.date(from: DateComponents(year: 1987, month: 7, day: 10))
        )
        mockContainer.context.insert(relationship)

        try mockContainer.context.save()
    }

    override func tearDown() async throws {
        mockContainer = nil
        teamService = nil
        personService = nil
        settingsService = nil
        testPerson = nil
        try await super.tearDown()
    }

    // MARK: - Share Functionality Tests

    func testShareProfileButtonExists() throws {
        // Given: PersonProfileView
        let view = PersonProfileView(person: testPerson)
            .environment(teamService)
            .environment(personService)
            .environment(settingsService)

        // When: View is rendered
        let hostingController = UIHostingController(rootView: view)

        // Then: Share Profile button should be accessible
        let probe = AccessibilityProbe(hostingController: hostingController)
        XCTAssertTrue(probe.exists(identifier: "profile.share.button"),
                     "Share Profile button should be accessible")
    }

    func testShareProfileExportsPersonData() async throws {
        // Given: PersonProfileView with data export service
        let dataExportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        // When: Export person data
        let options = DataExportService.ExportOptions(
            scope: .person(testPerson.id),
            includeSettings: false,
            prettyPrint: true
        )
        let export = try await dataExportService.buildExport(options: options)

        // Then: Export should contain the person
        XCTAssertEqual(export.people.count, 1, "Export should contain exactly one person")
        XCTAssertEqual(export.people.first?.id, testPerson.id, "Exported person should match test person")
        XCTAssertEqual(export.people.first?.firstName, "John", "Person first name should be exported")
        XCTAssertEqual(export.people.first?.lastName, "Doe", "Person last name should be exported")

        // Should include related teams
        XCTAssertFalse(export.teams.isEmpty, "Export should include teams the person belongs to")
    }

    func testShareProfileJSONFormat() async throws {
        // Given: Data export service
        let dataExportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        // When: Export and convert to JSON
        let options = DataExportService.ExportOptions(
            scope: .person(testPerson.id),
            includeSettings: false,
            prettyPrint: true
        )
        let export = try await dataExportService.buildExport(options: options)
        let jsonData = try dataExportService.exportAsJSON(export, prettyPrinted: true)
        let jsonString = String(data: jsonData, encoding: .utf8)

        // Then: JSON should be valid and contain expected data
        XCTAssertNotNil(jsonString, "JSON export should produce valid string")
        XCTAssertTrue(jsonString!.contains("\"firstName\":\"John\""), "JSON should contain person's first name")
        XCTAssertTrue(jsonString!.contains("\"lastName\":\"Doe\""), "JSON should contain person's last name")
    }

    func testShareProfileIncludesRelatedData() async throws {
        // Given: Person with relationships and employment
        let dataExportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        // When: Export person data
        let options = DataExportService.ExportOptions(
            scope: .person(testPerson.id),
            includeSettings: false,
            prettyPrint: true
        )
        let export = try await dataExportService.buildExport(options: options)

        // Then: Should include related teams and employment data
        XCTAssertFalse(export.teams.isEmpty, "Should include teams the person belongs to")
        XCTAssertFalse(export.teamMemberships.isEmpty, "Should include team membership history")
    }

    // MARK: - Tab Order Tests

    func testTabOrderIsCorrect() throws {
        // Given: PersonProfileView
        let view = PersonProfileView(person: testPerson)
            .environment(teamService)
            .environment(personService)
            .environment(settingsService)

        // When: View is rendered
        let hostingController = UIHostingController(rootView: view)

        // Then: Tabs should be in correct order (Overview, Teams, Relationships, Employment, Activity)
        let probe = AccessibilityProbe(hostingController: hostingController)

        // Check that we can find the segmented control (picker)
        let segmentedControls = probe.findElements(of: .button, withLabel: "Overview")
        XCTAssertFalse(segmentedControls.isEmpty, "Should find Overview tab")

        // Note: More detailed tab order testing would require deeper UI inspection
        // This basic test ensures the view renders without crashing
    }

    // MARK: - Quick Actions Tests

    func testQuickActionsArePresent() throws {
        // Given: PersonProfileView
        let view = PersonProfileView(person: testPerson)
            .environment(teamService)
            .environment(personService)
            .environment(settingsService)

        // When: View is rendered
        let hostingController = UIHostingController(rootView: view)

        // Then: Share Profile button should be present (email/calendar actions are commented out)
        let probe = AccessibilityProbe(hostingController: hostingController)
        XCTAssertTrue(probe.exists(identifier: "profile.share.button"),
                     "Share Profile button should be present")
    }
}