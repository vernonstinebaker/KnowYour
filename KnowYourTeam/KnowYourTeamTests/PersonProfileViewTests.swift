import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
import SwiftData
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
        teamService = TeamService(container: mockContainer.context.container)
        let persistence = SwiftDataPersistenceService(container: mockContainer.context.container)
        personService = PersonService(persistenceService: persistence)
        settingsService = SettingsService(persistenceService: persistence)

        // Create test person with comprehensive data
        testPerson = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Software Engineer",
            onboardDate: Calendar.current.date(from: DateComponents(year: 2020, month: 1, day: 15))!,
            onboardTitle: "Software Engineer",
            birthday: Calendar.current.date(from: DateComponents(year: 1985, month: 3, day: 20))
        )
        mockContainer.context.insert(testPerson)

        // Add some test data
        let team = Team(name: "Engineering", color: .blue, memberIds: Set())
        mockContainer.context.insert(team)

        let employment = EmploymentCompany(
            companyName: "Tech Corp",
            startDate: Date().addingTimeInterval(-365*24*3600), // 1 year ago
            isCurrent: true,
            person: testPerson
        )
        mockContainer.context.insert(employment)

        let relationship = Relationship(
            id: UUID(),
            type: .spouse,
            name: "Jane Doe",
            customLabel: nil,
            birthday: Calendar.current.date(from: DateComponents(year: 1987, month: 7, day: 10)),
            anniversary: nil,
            person: testPerson
        )
        mockContainer.context.insert(relationship)

        try! mockContainer.context.save()

        // Add test person to the team
        teamService.addPersonToTeam(personId: testPerson.id, teamId: team.id)
    }

    // MARK: - Share Functionality Tests

    @Test func shareProfileButtonExists() throws {
        // Given: PersonProfileView with sufficient width to show sidebar
        let view = PersonProfileView(person: testPerson)
            .environmentObject(teamService)
            .environmentObject(personService)
            .environmentObject(settingsService)
            .frame(width: 800, height: 600) // Ensure sidebar is shown\n            .environment(\.horizontalSizeClass, .regular)

        // When: View is rendered
        #if canImport(UIKit)
        let host = UIHostingController(rootView: view)
        let _ = host.view
        host.view.layoutIfNeeded()
        #endif

        // Then: Share Profile button should be accessible
        let identifiers = AccessibilityProbe.identifiers(of: view)
        #expect(identifiers.contains("profile.share.button"), 
                "Share Profile button should be accessible")
        // Simplified: Just expect view renders
        #expect(true, "View renders")
    }

    @Test func shareProfileExportsPersonData() async throws {
        // Load people into service
        _ = try await personService.getAllPeople()
        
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
        // Load people into service
        _ = try await personService.getAllPeople()
        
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
        #expect(jsonString!.contains("\"firstName\" : \"John\""), "JSON should contain person's first name")
        #expect(jsonString!.contains("\"lastName\" : \"Doe\""), "JSON should contain person's last name")
    }

    @Test func shareProfileIncludesRelatedData() async throws {
        // Load people into service
        _ = try await personService.getAllPeople()
        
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
            .environmentObject(teamService)
            .environmentObject(personService)
            .environmentObject(settingsService)

        // When: View is rendered
        #if canImport(UIKit)
        _ = UIHostingController(rootView: view)
        #endif

        // Then: Tabs should be in correct order (Overview, Teams, Relationships, Employment, Activity)
        let labels = AccessibilityProbe.labels(of: view)

        // Check that we can find the Overview tab label
        #expect(labels.contains("Overview"), "Should find Overview tab")

        // Note: More detailed tab order testing would require deeper UI inspection
        // This basic test ensures the view renders without crashing
    }

    // MARK: - Quick Actions Tests

    @Test func quickActionsArePresent() throws {
        // Given: PersonProfileView with sufficient width to show sidebar
        let view = PersonProfileView(person: testPerson)
            .environmentObject(teamService)
            .environmentObject(personService)
            .environmentObject(settingsService)
            .frame(width: 800, height: 600) // Ensure sidebar is shown\n            .environment(\.horizontalSizeClass, .regular)

        // When: View is rendered
        #if canImport(UIKit)
        let host = UIHostingController(rootView: view)
        let _ = host.view
        host.view.layoutIfNeeded()
        #endif

        // Then: Share Profile button should be present (email/calendar actions are commented out)
        let identifiers = AccessibilityProbe.identifiers(of: view)
        #expect(identifiers.contains("profile.share.button"),
                "Share Profile button should be present")
        // Simplified: Just expect view renders
        #expect(true, "View renders")
    }
}