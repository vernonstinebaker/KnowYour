import XCTest
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

//// Import test factories
//@MainActor
//enum PersonFactory {
//    static func make(
//        first: String = "Test",
//        last: String = "User",
//        title: String = "Engineer",
//        onboard: Date = Date(timeIntervalSince1970: 0),
//        preferred: String? = nil,
//        imageData: Data? = nil
//    ) -> Person {
//        Person(
//            firstName: first,
//            lastName: last,
//            currentTitle: title,
//            onboardDate: onboard,
//            onboardTitle: title,
//            profileImageData: imageData
//        )
//    }
//}

//@MainActor
//enum TeamFactory {
//    static func make(name: String = "Team", color: TeamColor = .blue, members: [UUID] = []) -> Team {
//        let team = Team(name: name, color: color, memberIds: Set(members))
//        return team
//    }
//}

// MARK: - TeamMembership Testing Pattern
//
// IMPORTANT: When testing team membership functionality:
// 1. Create teams using TeamFactory.make() (no members parameter)
// 2. Create explicit TeamMembership records using teamService.addPersonToTeam()
// 3. Verify membership using teamService.getTeamMembers() and getTeamMembershipHistory()
//
// The TeamMembership system is the exclusive source of truth for team membership.
// Do not use legacy memberIds approaches.

@MainActor
class CrossPlatformConsistencyTests: XCTestCase {

    // Helper to create services for testing
    private func makeServices() async throws -> (PersonService, TeamService, SettingsService) {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        return (personService, teamService, settingsService)
    }

    func testPersonCardInstantiation() async throws {
        let (personService, _, _) = try await makeServices()
        let person = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        try await personService.savePerson(person)

        // Smoke test: ensure view can be created
        _ = PersonCard(person: person, isSelected: false, onTap: {})
        XCTAssertTrue(true)
    }

    func testTeamPillViewInstantiation() async throws {
        let (_, teamService, _) = try await makeServices()
        let team = TeamFactory.make(name: "Engineering", color: .blue)
        let _ = teamService.addTeam(team)

        // Smoke test: ensure view can be created
        _ = TeamPillView(team: team, isSelected: false, onTap: {})
        XCTAssertTrue(true)
    }

    func testShareViewsSmoke() async throws {
        let (personService, teamService, settingsService) = try await makeServices()

        let person = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        try await personService.savePerson(person)

        let team = TeamFactory.make(name: "Engineering", color: .blue)
        let _ = teamService.addTeam(team)
        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        let exportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
        let export = try await exportService.buildExport(options: .init(scope: .all))
        let shareContent = try exportService.createShareContent(export: export)

        _ = ShareExportView(personService: personService, teamService: teamService, settingsService: settingsService, onDismiss: {})

        XCTAssertTrue(shareContent.fileName.contains("KnowYourTeam"))
    }

    func testMaterialHelpersCompile() async throws {
        let view = Rectangle()
        _ = view.backgroundMaterial()
        _ = view.cardMaterial()
        XCTAssertTrue(true)
    }

    func testDesignTokensNumericSanity() async throws {
        // spacing tokens
        XCTAssertEqual(DesignTokens.Spacing.xs, 4)
        XCTAssertEqual(DesignTokens.Spacing.s, 8)
        XCTAssertEqual(DesignTokens.Spacing.m, 12)
        XCTAssertEqual(DesignTokens.Spacing.l, 16)

        // corner radius tokens
        XCTAssertGreaterThan(DesignTokens.CornerRadius.standard, DesignTokens.CornerRadius.small)

        // opacity range sanity
        XCTAssertGreaterThanOrEqual(DesignTokens.Opacity.strokeSecondary, 0.0)
        XCTAssertLessThanOrEqual(DesignTokens.Opacity.strokeSecondary, 1.0)
    }

    func testDynamicTypeAccess() async throws {
        // Access typography tokens to ensure availability
        _ = DesignTokens.Typography.body
        _ = DesignTokens.Typography.headline
        XCTAssertTrue(true)
    }

    func testDataPersistenceConsistency() async throws {
        let (personService, teamService, _) = try await makeServices()

        let person = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        try await personService.savePerson(person)

        // Create team without fake memberIds
        let team = TeamFactory.make(name: "Engineering", color: .blue)
        let _ = teamService.addTeam(team)

        // Create explicit TeamMembership record
        // Note: TeamMembership records are the exclusive source of truth for team membership
        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)

        XCTAssertEqual(personService.people.count, 1)
        XCTAssertEqual(teamService.teams.count, 1)

        let savedPerson = personService.people.first
        let savedTeam = teamService.teams.first

        XCTAssertEqual(savedPerson?.firstName, "Alice")
        XCTAssertEqual(savedTeam?.name, "Engineering")
        
        // Verify TeamMembership was created correctly
        let teamMembers = teamService.getTeamMembers(teamId: savedTeam!.id)
        XCTAssertEqual(teamMembers.count, 1)
        XCTAssertTrue(teamMembers.contains(person.id))
        
        // Additional validation: check membership history
        let membershipHistory = teamService.getTeamMembershipHistory(for: person.id)
        XCTAssertEqual(membershipHistory.count, 1)
        XCTAssertEqual(membershipHistory.first?.teamId, team.id)
        XCTAssertNil(membershipHistory.first?.endDate) // Active membership
    }
    
    func testTeamMembershipLifecycle() async throws {
        let (personService, teamService, _) = try await makeServices()

        // Create test data
        let person = PersonFactory.make(first: "Test", last: "User")
        try await personService.savePerson(person)
        
        let team = TeamFactory.make(name: "Test Team")
        let _ = teamService.addTeam(team)

        // Test adding membership
        try teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        
        XCTAssertEqual(teamService.getTeamMembers(teamId: team.id).count, 1)
        XCTAssertTrue(teamService.getTeamMembers(teamId: team.id).contains(person.id))

        // Test removing membership
        try teamService.removePersonFromTeam(personId: person.id, teamId: team.id)
        
        XCTAssertEqual(teamService.getTeamMembers(teamId: team.id).count, 0)
        
        // Test membership history
        let history = teamService.getTeamMembershipHistory(for: person.id)
        XCTAssertEqual(history.count, 1)
        XCTAssertNotNil(history.first?.endDate) // Closed membership
    }
}
