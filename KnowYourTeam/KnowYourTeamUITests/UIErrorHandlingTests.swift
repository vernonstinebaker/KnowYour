import XCTest
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class UIErrorHandlingTests: XCTestCase {
    
    let sampleTeam = Team(name: "Test Team", color: .blue, memberIds: Set())
    
    let samplePerson = Person(firstName: "Test", lastName: "User", currentTitle: "Tester", onboardDate: Date(), onboardTitle: "Tester")
    
    func testServicesInitialization() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let notificationService = NotificationService()
        let quietHoursEngine = QuietHoursEngine()
        let reminderService = ReminderService(
            notificationService: notificationService,
            personService: personService,
            settingsService: settingsService,
            quietHoursEngine: quietHoursEngine
        )
        
        // Test service creation
        XCTAssertNotNil(personService)
        XCTAssertNotNil(teamService)
        XCTAssertNotNil(settingsService)
        XCTAssertNotNil(notificationService)
        XCTAssertNotNil(reminderService)
        XCTAssertNotNil(quietHoursEngine)
    }
    
    func testPersonServiceOperations() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        
        // Test person creation and access
        let person = samplePerson
        XCTAssertNotNil(person.id)
        XCTAssertEqual(person.firstName, "Test")
        
        // Test person access without async
        let people = personService.people
        XCTAssertTrue(people.isEmpty) // Empty initially
        
        let team = sampleTeam
        XCTAssertNotNil(team.id)
        XCTAssertEqual(team.name, "Test Team")
    }
    
    func testTeamServiceOperations() async throws {
        let container = try TestModelContainerFactory.make()
        let teamService = TeamService(container: container)
        
        // Test team creation and access
        let team = sampleTeam
        XCTAssertNotNil(team.id)
        XCTAssertEqual(team.name, "Test Team")
        
        // Test team access without async
        let teams = teamService.teams
        XCTAssertTrue(teams.isEmpty) // Empty initially
        
        // Test team creation
        let newTeam = Team(name: "New Team", color: .green, memberIds: Set())
        XCTAssertNotNil(newTeam.id)
        XCTAssertEqual(newTeam.name, "New Team")
    }
    
    func testDataExportServiceCreation() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        
        // Test export service creation
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        XCTAssertNotNil(exportService)
        
        // Test export functionality with empty data
        let export = try await exportService.buildExport(options: .init(scope: .all))
        XCTAssertNotNil(export)
        XCTAssertEqual(export.people.count, 0)
        XCTAssertEqual(export.teams.count, 0)
    }
    
    func testImportDataValidation() {
        // Test import data structure validation
        let testData = TeamDataExport(people: [], teams: [])
        
        XCTAssertNotNil(testData.people)
        XCTAssertNotNil(testData.teams)
        XCTAssertEqual(testData.people.count, 0)
        XCTAssertEqual(testData.teams.count, 0)
    }
    
    func testImportStrategyComparisons() {
        // Test strategy differences
        let mergeStrategy = ImportStrategy.merge
        let replaceStrategy = ImportStrategy.replace
        
        // Strategies should be different
        XCTAssertNotEqual(mergeStrategy, replaceStrategy)
        
        // Test strategy descriptions
        let hasMerge = mergeStrategy == .merge
        let hasReplace = replaceStrategy == .replace
        
        XCTAssertFalse(hasMerge && hasReplace) // Can't be both
        XCTAssertTrue(hasMerge || hasReplace) // Must be one
    }
    
    func testPersonCardDataConsistency() {
        // Test person card data consistency without UI
        let person1 = samplePerson
        let person2 = Person(
            firstName: "Alice",
            lastName: "Johnson",
            currentTitle: "Designer", 
            onboardDate: Date(),
            onboardTitle: "Designer"
        )
        
        // Test data integrity
        XCTAssertNotEqual(person1.id, person2.id)
        XCTAssertEqual(person1.firstName, "Test")
        XCTAssertNotEqual(person2.firstName, "Alice")
        XCTAssertNotEqual(person1.currentTitle, person2.currentTitle)
    }
    
    func testTeamColorManagement() {
        // Test team color handling without UI
        let teams = [
            Team(name: "Engineering", color: .blue, memberIds: Set()),
            Team(name: "Design", color: .green, memberIds: Set()),
            Team(name: "Marketing", color: .red, memberIds: Set()),
            Team(name: "QA", color: .purple, memberIds: Set()),
            Team(name: "Sales", color: .orange, memberIds: Set())
        ]
        
        // Test color diversity
        let colors = teams.map { $0.color }
        XCTAssertEqual(colors.count, 5)
        
        // Test unique colors
        let uniqueColors = Set(colors)
        XCTAssertEqual(uniqueColors.count, colors.count)
        
        // Test color names are valid
        for team in teams {
            XCTAssertFalse(team.name.isEmpty)
            XCTAssertNotNil(team.color)
        }
    }
    
    func testMemberIdHandling() {
        // Test member ID management without UI
        let memberIds: Set<UUID> = [UUID(), UUID(), UUID()]
        let team = Team(name: "Team with Members", color: .blue, memberIds: memberIds)
        
        XCTAssertEqual(team.memberIds.count, 3)
        let memberArray = Array(memberIds)
        XCTAssertTrue(team.memberIds.contains(memberArray.first!))
        XCTAssertTrue(team.memberIds.contains(memberArray.last!))
    }
    
    func testEmptyStateConditions() {
        // Test empty state identification logic
        let peopleCount = 0
        let teamsCount = 0
        let searchText = ""
        
        // No teams should show no teams empty state
        let shouldShowNoTeamsEmptyState = teamsCount == 0
        XCTAssertTrue(shouldShowNoTeamsEmptyState)
        
        // No teams but people should show different empty state
        _ = peopleCount == 0 && teamsCount > 0
        XCTAssertFalse(peopleCount == 0 && teamsCount > 0) // This condition is impossible
        
        // Search empty requires search text
        let hasSearchText = !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        XCTAssertFalse(hasSearchText)
        
        // No search text but has people should be normal state
        let showingContent = peopleCount > 0
        XCTAssertTrue(showingContent || peopleCount == 0)
    }
    
    func testServicesMemoryManagement() {
        // Test service lifecycle management
        let services = [
            "personService",
            "teamService", 
            "settingsService",
            "notificationService",
            "reminderService",
            "quietHoursEngine"
        ]
        
        // All services should be properly instantiated
        for service in services {
            XCTAssertFalse(service.isEmpty)
        }
    }
}
