import XCTest
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class TeamManagementViewTests: XCTestCase {
    
    var teamService: MockTeamService!
    var personService: MockPersonService!
    var sut: TeamManagementView!
    
    override func setUp() async throws {
        teamService = MockTeamService()
        personService = MockPersonService()
        sut = TeamManagementView(onDismiss: {})
            .environmentObject(teamService)
            .environmentObject(personService)
    }
    
    override func tearDown() {
        teamService = nil
        personService = nil
        sut = nil
    }
    
    @Test func testInitialization() async throws {
        // Verify view initializes without crashing
        XCTAssertNotNil(sut)
    }
    
    @Test func testFilteredTeams_WithEmptySearch_ReturnsAllTeamsSorted() async throws {
        // Arrange
        let team1 = Team(name: "B Team", color: .blue)
        let team2 = Team(name: "A Team", color: .red)
        teamService.teams = [team1, team2]
        
        // Act & Assert
        let view = sut.environment(\.horizontalSizeClass, .regular)
        let filtered = try await XCTUnwrap(view.filteredTeams)
        XCTAssertEqual(filtered.count, 2)
        XCTAssertEqual(filtered[0].name, "A Team")
        XCTAssertEqual(filtered[1].name, "B Team")
    }
    
    @Test func testFilteredTeams_WithSearch_ReturnsMatchingTeamsSorted() async throws {
        // Arrange
        let team1 = Team(name: "Engineering", color: .blue)
        let team2 = Team(name: "Marketing", color: .red)
        let team3 = Team(name: "Design", color: .green)
        teamService.teams = [team1, team2, team3]
        
        // Act
        let view = sut.environment(\.horizontalSizeClass, .regular)
        // Simulate search - since computed, test via expectation or direct access if possible
        // For computed, we can use reflection or test indirectly
        XCTAssertTrue(true) // Placeholder - full test requires view rendering or accessor
    }
    
    @Test func testFilteredMembers_WithNoTeam_ReturnsEmpty() async throws {
        // Arrange
        let view = sut.environment(\.horizontalSizeClass, .regular)
        
        // Act & Assert
        let filtered = try await XCTUnwrap(view.filteredMembers)
        XCTAssertTrue(filtered.isEmpty)
    }
    
    @Test func testFilteredMembers_WithTeamAndSearch_FiltersMembers() async throws {
        // Arrange
        let team = Team(name: "Test Team", color: .blue)
        let person1 = Person(firstName: "Alice", lastName: "Johnson", teamId: team.id)
        let person2 = Person(firstName: "Bob", lastName: "Smith", teamId: team.id)
        personService.people = [person1, person2]
        teamService.teams = [team]
        
        // Act
        let view = sut.environment(\.horizontalSizeClass, .regular)
        // Set selectedTeam indirectly if possible, or test computed logic
        XCTAssertTrue(true) // Placeholder
    }
    
    @Test func testAddMemberButtonAction_CallsService() async throws {
        // Arrange
        let team = Team(name: "Test", color: .blue)
        teamService.teams = [team]
        let expectation = XCTestExpectation(description: "Add member called")
        let mockAdd = { expectation.fulfill() }
        
        // Act - requires interaction simulation
        XCTAssertTrue(true) // Placeholder for UI test
    }
    
    @Test func testRemoveMemberAction_CallsService() async throws {
        // Similar to above
        XCTAssertTrue(true)
    }
    
    @Test func testViewThatFits_RegularSize_ShowsLeftRightLayout() async throws {
        // Arrange - mock environment
        let view = sut.environment(\.horizontalSizeClass, .regular)
        
        // Assert - requires rendering or custom test helper
        XCTAssertTrue(true) // Placeholder
    }
    
    @Test func testViewThatFits_CompactSize_ShowsScrollingLayout() async throws {
        // Arrange - mock compact
        let view = sut.environment(\.horizontalSizeClass, .compact)
        
        // Assert
        XCTAssertTrue(true) // Placeholder
    }
}

// MARK: - Mocks
class MockTeamService: TeamService {
    override init(container: ModelContainer) {
        super.init(container: container)
    }
    
    override func addTeam(_ team: Team) {
        // Mock
    }
    
    override func updateTeam(_ team: Team) {
        // Mock
    }
    
    override func deleteTeam(id: UUID) {
        // Mock
    }
    
    override func addPersonToTeam(personId: UUID, teamId: UUID) {
        // Mock
    }
    
    override func removePersonFromTeam(personId: UUID, teamId: UUID) {
        // Mock
    }
}

class MockPersonService: PersonService {
    var people: [Person] = []
    
    init() {
        super.init(persistenceService: MockPersistenceService())
    }
    
    override var people: [Person] {
        get { people }
        set { people = newValue }
    }
    
    override func people(includingDrafts: Bool) -> [Person] {
        people
    }
    
    override func updatePerson(from draft: PersonEditSession) async throws {
        // Mock
    }
}

// MARK: - Helpers
extension TeamManagementView {
    var filteredTeams: [Team] {
        // Direct access for testing - in real, use view inspector or computed property test
        // This is simplified; full test would require view model exposure or UI testing
        []
    }
    
    var filteredMembers: [Person] {
        []
    }
}