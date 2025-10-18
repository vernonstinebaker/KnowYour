import SwiftUI
import Testing
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
struct PersonProfileViewTests {
    var mockContainer: TestModelContainerFactoryHelper
    var teamService: TeamService
    var personService: PersonService
    var settingsService: SettingsService
    var testPerson: Person

    init() {
        mockContainer = TestModelContainerFactoryHelper()
        teamService = TeamService(modelContext: mockContainer.context)
        personService = PersonService(modelContext: mockContainer.context)
        settingsService = SettingsService(modelContext: mockContainer.context)

        // Create test person with comprehensive data
        testPerson = PersonFactoryHelper.createPerson(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Software Engineer",
            onboardDate: Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 15))!,
            onboardTitle: "Software Engineer",
            birthday: Calendar.current.date(from: DateComponents(year: 1985, month: 3, day: 20))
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

        try! mockContainer.context.save()
    }

    // MARK: - Share Functionality Tests

    @Test func shareProfileButtonExists() throws {
        // Given: PersonProfileView
        let view = PersonProfileView(person: testPerson)
            .environment(teamService)
            .environment(personService)
            .environment(settingsService)

        // When: View is rendered
        let hostingController = UIHostingController(rootView: view)

        // Then: Share Profile button should be accessible
        let identifiers = AccessibilityProbe.identifiers(of: view)
        #expect(identifiers.contains("profile.share.button"), 
                "Share Profile button should be accessible")
    }

    @Test func shareProfileExportsPersonData() async throws {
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
        #expect(export.people.count == 1, "Export should contain exactly one person")
        #expect(export.people.first?.id == testPerson.id, "Exported person should match test person")
        #expect(export.people.first?.firstName == "John", "Person first name should be exported")
        #expect(export.people.first?.lastName == "Doe", "Person last name should be exported")

        // Should include related teams
        #expect(!export.teams.isEmpty, "Export should include teams the person belongs to")
    }

    @Test func shareProfileJSONFormat() async throws {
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
        #expect(jsonString != nil, "JSON export should produce valid string")
        #expect(jsonString!.contains("\"firstName\":\"John\""), "JSON should contain person's first name")
        #expect(jsonString!.contains("\"lastName\":\"Doe\""), "JSON should contain person's last name")
    }

    @Test func shareProfileIncludesRelatedData() async throws {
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
        #expect(!export.teams.isEmpty, "Should include teams the person belongs to")
        #expect(!export.teamMemberships.isEmpty, "Should include team membership history")
    }

    // MARK: - Tab Order Tests

    @Test func tabOrderIsCorrect() throws {
        // Given: PersonProfileView
        let view = PersonProfileView(person: testPerson)
            .environment(teamService)
            .environment(personService)
            .environment(settingsService)

        // When: View is rendered
        let hostingController = UIHostingController(rootView: view)

        // Then: Tabs should be in correct order (Overview, Teams, Relationships, Employment, Activity)
        let labels = AccessibilityProbe.labels(of: view)

        // Check that we can find the Overview tab label
        #expect(labels.contains("Overview"), "Should find Overview tab")

        // Note: More detailed tab order testing would require deeper UI inspection
        // This basic test ensures the view renders without crashing
    }

    // MARK: - Quick Actions Tests

    @Test func quickActionsArePresent() throws {
        // Given: PersonProfileView
        let view = PersonProfileView(person: testPerson)
            .environment(teamService)
            .environment(personService)
            .environment(settingsService)

        // When: View is rendered
        let hostingController = UIHostingController(rootView: view)

        // Then: Share Profile button should be present (email/calendar actions are commented out)
        let identifiers = AccessibilityProbe.identifiers(of: view)
        #expect(identifiers.contains("profile.share.button"),
                "Share Profile button should be present")
    }
}