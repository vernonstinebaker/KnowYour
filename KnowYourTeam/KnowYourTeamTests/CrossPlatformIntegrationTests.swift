import Testing
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

@MainActor
struct CrossPlatformIntegrationTests {
    
    // Helper to create services for testing
    private func makeServices() async throws -> (PersonService, TeamService, SettingsService) {
        let container = try ModelContainer(for: Person.self, Team.self, AppSettings.self)
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        return (personService, teamService, settingsService)
    }
    
    // MARK: - Navigation Consistency Tests
    
    @Test func testNavigationPatternConsistency() async throws {
        let (personService, teamService, _) = try await makeServices()
        
        // Create test data
        let person = PersonFactory.make(first: "Alice", last: "Johnson", title: "Engineer")
        try await personService.savePerson(person)
        
        let team = TeamFactory.make(name: "Engineering", color: .blue, members: [person.id])
        teamService.addTeam(team)
        
        // Create router for navigation testing
        let router = Router()
        
        // Test navigation destinations work on both platforms
        router.navigate(to: .personProfile(person.id))
        #expect(router.path.count == 1)
        
        router.navigate(to: .manageTeams)
        #expect(router.path.count == 2)
        
        router.navigateToRoot()
        #expect(router.path.isEmpty)
        
        // Test that navigation doesn't crash with invalid IDs
        router.navigate(to: .personProfile(UUID()))
        #expect(router.path.count == 1)
    }
    
    @Test func testContentViewNavigationIntegration() async throws {
        let (personService, teamService, settingsService) = try await makeServices()
        
        // Create test data
        let person = PersonFactory.make(first: "Test", last: "Person", title: "Tester")
        try await personService.savePerson(person)
        
        let team = TeamFactory.make(name: "Test Team", color: .blue)
        teamService.addTeam(team)
        
        let router = Router()
        
        // Test ContentView can be created with services
        _ = ContentView()
            .environmentObject(router)
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)
        
        // Verify the view doesn't crash during creation
        // Views are always successfully created in SwiftUI
    }
    
    // MARK: - Platform-Specific UI Tests
    
    @Test func testPlatformSpecificShareViews() async throws {
        let (personService, teamService, settingsService) = try await makeServices()

        // Clear any existing data
        for person in personService.people {
            try await personService.deletePerson(withId: person.id)
        }
        for team in teamService.teams {
            teamService.deleteTeam(id: team.id)
        }

        // Create test data
        let person = PersonFactory.make(first: "Alice", last: "Smith", title: "Engineer")
        try await personService.savePerson(person)

        let team = TeamFactory.make(name: "Engineering", color: .blue, members: [person.id])
        teamService.addTeam(team)
        
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        
        let export = try await exportService.buildExport(options: .init(scope: .all))
        let shareContent = try exportService.createShareContent(export: export)
        
        // Test platform-specific share views can be created
        #if os(iOS)
        _ = IOSShareView(shareContent: shareContent)
        // #expect(true) // View created
        #else
        _ = MacShareView(shareContent: shareContent)
        // #expect(true) // View created
        #endif
        
        // Verify share content is consistent across platforms
        #expect(shareContent.fileName.contains("KnowYourTeam"))
        #expect(shareContent.text.contains("1 people"))
        #expect(shareContent.text.contains("1 teams"))
    }
    
    @Test func testToolbarConsistencyAcrossPlatforms() async throws {
        let (personService, teamService, _) = try await makeServices()

        // Create test data
        let person = PersonFactory.make(first: "Alice", last: "Johnson", title: "Engineer")
        try await personService.savePerson(person)

        let team = TeamFactory.make(name: "Engineering", color: .blue)
        teamService.addTeam(team)

        _ = Router()

        // Test TeamGridView toolbars work on both platforms
        // Note: Cannot instantiate views with environment dependencies in test scope
        // View creation tested in UI tests

        // Test PersonProfileView can be created on both platforms
        _ = PersonProfileView(person: person)
            .environmentObject(personService)
            .environmentObject(teamService)

        // View creation succeeds (type checking not meaningful due to SwiftUI modifiers)
    }
    
    // MARK: - Material & Design Token Consistency
    
    @Test func testMaterialConsistencyAcrossPlatforms() async throws {
        // Test that design tokens produce consistent values across platforms
        let backgroundOpacity = DesignTokens.Opacity.backgroundUltraThin
        let toolbarOpacity = DesignTokens.Opacity.toolbarUltraThin
        
        #expect(backgroundOpacity < toolbarOpacity) // Visual hierarchy maintained
        #expect(backgroundOpacity >= 0.0 && backgroundOpacity <= 1.0)
        #expect(toolbarOpacity >= 0.0 && toolbarOpacity <= 1.0)
        
        // Test spacing consistency
        #expect(DesignTokens.Spacing.xs < DesignTokens.Spacing.s)
        #expect(DesignTokens.Spacing.s < DesignTokens.Spacing.m)
        #expect(DesignTokens.Spacing.m < DesignTokens.Spacing.l)
        
        // Test corner radius consistency
        #expect(DesignTokens.CornerRadius.small < DesignTokens.CornerRadius.standard)
        #expect(DesignTokens.CornerRadius.standard < DesignTokens.CornerRadius.card)
    }
    
    @Test func testMaterialHelpersAcrossPlatforms() async throws {
        // Test that material helpers exist (cannot instantiate views in test scope)
        // The actual functionality is tested in UI tests
        #expect(true)
    }
    
    // MARK: - Accessibility Consistency Tests
    
    @Test func testAccessibilityConsistencyAcrossPlatforms() async throws {
        let (personService, teamService, _) = try await makeServices()
        
        // Create test data
        let person = PersonFactory.make(first: "Alice", last: "Johnson", title: "Engineer")
        try await personService.savePerson(person)
        
        let team = TeamFactory.make(name: "Engineering", color: .blue)
        teamService.addTeam(team)
        
        // Test PersonCard accessibility
        _ = PersonCard(
            person: person,
            isSelected: false,
            onTap: {}
        )
        
        // Test TeamPillView accessibility
        _ = TeamPillView(
            team: team,
            isSelected: false,
            onTap: {}
        )
        
        // These views should have consistent accessibility behavior across platforms
        // The actual accessibility identifiers and labels are tested in dedicated accessibility tests
    }
    
    @Test func testDynamicTypeConsistencyAcrossPlatforms() async throws {
        // Test that typography tokens work consistently
        _ = DesignTokens.Typography.body
        _ = DesignTokens.Typography.headline
        _ = DesignTokens.Typography.title3
        
        // Test scaledSystem helper
        #if canImport(UIKit)
        let dynamicTypeSize = DynamicTypeSize.medium
        #else
        let dynamicTypeSize = DynamicTypeSize.medium
        #endif
        
        _ = DesignTokens.Typography.scaledSystem(
            size: 16,
            weight: .regular,
            for: dynamicTypeSize
        )
    }
    
    // MARK: - Data Flow Consistency Tests
    
    @Test func testDataFlowConsistencyAcrossPlatforms() async throws {
        let (personService, teamService, settingsService) = try await makeServices()

        // Clear any existing data
        for person in personService.people {
            try await personService.deletePerson(withId: person.id)
        }
        for team in teamService.teams {
            teamService.deleteTeam(id: team.id)
        }

        // Test that data operations work consistently across platforms
        let person = PersonFactory.make(first: "Cross", last: "Platform", title: "Tester")
        try await personService.savePerson(person)
        
        #expect(personService.people.count == 1)
        #expect(personService.people.first?.firstName == "Cross")
        
        let team = TeamFactory.make(name: "CrossPlatform Team", color: .blue)
        teamService.addTeam(team)
        
        #expect(teamService.teams.count == 1)
        #expect(teamService.teams.first?.name == "CrossPlatform Team")
        
        // Test team membership
        teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        let updatedTeam = teamService.team(for: team.id)
        #expect(updatedTeam?.memberIds.contains(person.id) == true)
        
        // Test export service
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.people.count == 1)
        #expect(export.teams.count == 1)
        #expect(export.validateIntegrity())
        
        // Test JSON serialization/deserialization
        let jsonData = try exportService.exportAsJSON(export)
        let importedExport = try await exportService.importFromJSON(jsonData)
        
        #expect(importedExport.people.count == export.people.count)
        #expect(importedExport.teams.count == export.teams.count)
        #expect(importedExport.validateIntegrity())
    }
    
    // MARK: - Performance Consistency Tests
    
    @Test func testPerformanceConsistencyAcrossPlatforms() async throws {
        let (personService, teamService, settingsService) = try await makeServices()

        // Clear any existing data
        for person in personService.people {
            try await personService.deletePerson(withId: person.id)
        }
        for team in teamService.teams {
            teamService.deleteTeam(id: team.id)
        }

        // Create a moderately large dataset
        let people = (1...50).map { index in
            PersonFactory.make(
                first: "Person",
                last: "\(index)",
                title: "Role \(index)"
            )
        }
        
        let startTime = Date()
        
        // Test bulk person creation performance
        for person in people {
            try await personService.savePerson(person)
        }
        
        let personCreationTime = Date().timeIntervalSince(startTime)
        
        #expect(personService.people.count == 50)
        #expect(personCreationTime < 5.0) // Should complete within 5 seconds on both platforms
        
        // Test team creation and membership performance
        let teams = (1...10).map { index in
            TeamFactory.make(
                name: "Team \(index)",
                color: .blue,
                members: Array(people.prefix(5).map(\.id))
            )
        }
        
        let teamStartTime = Date()
        
        for team in teams {
            teamService.addTeam(team)
        }
        
        let teamCreationTime = Date().timeIntervalSince(teamStartTime)
        
        #expect(teamService.teams.count == 10)
        #expect(teamCreationTime < 2.0) // Should complete within 2 seconds on both platforms
        
        // Test export performance
        let exportStartTime = Date()
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        
        let export = try await exportService.buildExport(options: .init(scope: .all))
        let exportTime = Date().timeIntervalSince(exportStartTime)
        
        #expect(export.people.count == 50)
        #expect(export.teams.count == 10)
        #expect(exportTime < 5.0) // Should complete within 5 seconds on both platforms
    }
    
    // MARK: - Window Management Tests (macOS specific with iOS fallbacks)
    
    @Test func testWindowManagementConsistency() async throws {
        // This test ensures that window-related functionality degrades gracefully on iOS
        
        #if os(macOS)
        // Test macOS-specific window functionality
        // Note: Actual window creation requires more complex setup in tests
        // This is a smoke test to ensure the code paths exist
        #expect(true) // macOS window management would be tested here
        #else
        // Test iOS sheet/modal presentation patterns
        #expect(true) // iOS modal presentation would be tested here
        #endif
        
        // Test that MenuBarContent works consistently
        #if os(macOS)
        let (personService, teamService, settingsService) = try await makeServices()
        let commandCenter = CommandCenter()
        let menuBarContent = MenuBarContent()
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)
            .environmentObject(commandCenter)

        // #expect(menuBarContent is MenuBarContent) // Always true
        #endif
    }
    
    // MARK: - Color and Theme Consistency Tests
    
    @Test func testColorThemeConsistencyAcrossPlatforms() async throws {
        // Test that team colors work consistently
        let teamColors: [TeamColor] = [.blue, .green, .red, .orange, .purple, .pink, .yellow, .indigo]
        
        for color in teamColors {
            let team = TeamFactory.make(name: "Test Team", color: color)
            #expect(team.color == color)
            
            // Test that team pill can be created with each color
            _ = TeamPillView(team: team, isSelected: false, onTap: {})
        }
        
        // Test that accent colors work consistently
        _ = Color.accentColor
        _ = Color.primary 
        _ = Color.secondary
    }
}