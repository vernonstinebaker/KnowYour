import Testing
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

// Import test factories
enum PersonFactory {
    static func make(
        first: String = "Test",
        last: String = "User",
        title: String = "Engineer",
        onboard: Date = Date(timeIntervalSince1970: 0),
        preferred: String? = nil,
        teamId: UUID? = nil,
        imageData: Data? = nil
    ) -> Person {
        Person(
            firstName: first,
            lastName: last,
            currentTitle: title,
            onboardDate: onboard,
            onboardTitle: title,
            teamId: teamId,
            profileImageData: imageData
        )
    }
}

enum TeamFactory {
    static func make(name: String = "Team", color: TeamColor = .blue, members: [UUID] = []) -> Team {
        let team = Team(name: name, color: color)
        for id in members { team.addMember(id) }
        return team
    }
}

@MainActor
struct CrossPlatformConsistencyTests {

    // Helper to create services for testing
    private func makeServices() async throws -> (PersonService, TeamService, SettingsService) {
        let container = try await TestModelContainerFactory.make()
        let persistence = await SwiftDataPersistenceService(container: container)
        let personService = await PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = await SettingsService(persistenceService: persistence)

        return (personService, teamService, settingsService)
    }

    @Test func testPersonCardInstantiation() async throws {
        let (personService, _, _) = try await makeServices()
        let person = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        try await personService.savePerson(person)

        // Smoke test: ensure view can be created
        _ = PersonCard(person: person, isSelected: false, onTap: {})
        #expect(true)
    }

    @Test func testTeamPillViewInstantiation() async throws {
        let (_, teamService, _) = try await makeServices()
        let team = TeamFactory.make(name: "Engineering", color: .blue)
        teamService.addTeam(team)

        // Smoke test: ensure view can be created
        _ = TeamPillView(team: team, isSelected: false, onTap: {})
        #expect(true)
    }

    @Test func testLiquidGlassButtonInstantiation() async throws {
        // Updated API: no style parameter
        _ = LiquidGlassButton(
            title: "Test Button",
            systemImage: "plus",
            action: {}
        )
        #expect(true)
    }

    @Test func testShareViewsSmoke() async throws {
        let (personService, teamService, settingsService) = try await makeServices()

        let person = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        try await personService.savePerson(person)

        let team = TeamFactory.make(name: "Engineering", color: .blue, members: [person.id])
        teamService.addTeam(team)

        let exportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
        let export = try await exportService.buildExport(options: .init(scope: .all))
        let shareContent = try exportService.createShareContent(export: export)

        #if os(iOS)
        _ = IOSShareView(shareContent: shareContent)
        #else
        _ = MacShareView(shareContent: shareContent)
        #endif

        #expect(shareContent.fileName.contains("KnowYourTeam"))
    }

    @Test func testMaterialHelpersCompile() async throws {
        let view = Rectangle()
        _ = view.toolbarMaterial()
        _ = view.backgroundMaterial()
        _ = view.cardMaterial()
        #expect(true)
    }

    @Test func testDesignTokensNumericSanity() async throws {
        // spacing tokens
        #expect(DesignTokens.Spacing.xs == 4)
        #expect(DesignTokens.Spacing.s == 8)
        #expect(DesignTokens.Spacing.m == 12)
        #expect(DesignTokens.Spacing.l == 16)

        // corner radius tokens
        #expect(DesignTokens.CornerRadius.standard > DesignTokens.CornerRadius.small)

        // opacity range sanity
        #expect(DesignTokens.Opacity.strokeSecondary >= 0.0)
        #expect(DesignTokens.Opacity.strokeSecondary <= 1.0)
    }

    @Test func testDynamicTypeAccess() async throws {
        // Access typography tokens to ensure availability
        _ = DesignTokens.Typography.body
        _ = DesignTokens.Typography.headline
        #expect(true)
    }

    @Test func testDataPersistenceConsistency() async throws {
        let (personService, teamService, _) = try await makeServices()

        let person = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        try await personService.savePerson(person)

        let team = TeamFactory.make(name: "Engineering", color: .blue, members: [person.id])
        teamService.addTeam(team)

        #expect(personService.people.count == 1)
        #expect(teamService.teams.count == 1)

        let savedPerson = personService.people.first
        let savedTeam = teamService.teams.first

        #expect(savedPerson?.firstName == "Alice")
        #expect(savedTeam?.name == "Engineering")
        #expect(savedTeam?.memberIds.contains(person.id) == true)
    }
}
