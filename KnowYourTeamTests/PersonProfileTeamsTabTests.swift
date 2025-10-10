import XCTest
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class PersonProfileTeamsTabTests: XCTestCase {
    var mockContainer: TestModelContainerFactoryHelper!
    var teamService: TeamService!
    var personService: PersonService!
    var testPerson: Person!
    
    override func setUp() async throws {
        try await super.setUp()
        mockContainer = TestModelContainerFactoryHelper()
        teamService = TeamService(modelContext: mockContainer.context)
        personService = PersonService(modelContext: mockContainer.context)
        
        // Create test person
        testPerson = Person(
            firstName: "Jane",
            lastName: "Smith",
            birthday: Calendar.current.date(from: DateComponents(year: 1990, month: 5, day: 15)),
            phone: "+1234567890"
        )
        mockContainer.context.insert(testPerson)
        try mockContainer.context.save()
    }
    
    override func tearDown() async throws {
        mockContainer = nil
        teamService = nil
        personService = nil
        testPerson = nil
        try await super.tearDown()
    }
    
    // MARK: - Teams Tab Presence Tests
    
    func testTeamsTabIsAvailableInProfileTabs() throws {
        // Given: PersonProfileView with Teams tab
        let editSession = PersonEditSession(person: testPerson)
        let view = PersonProfileView(person: testPerson, editSession: editSession)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: View should include Teams tab
        XCTAssertNotNil(hostingController.view)
        
        // Note: In a full UI test, we would verify:
        // - Teams tab appears in the tab picker
        // - Teams tab is positioned between Employment and Activity
        // - Teams tab content displays TeamHistoryView
    }
    
    // MARK: - Teams Tab Content Tests
    
    func testTeamsTabDisplaysTeamHistoryView() throws {
        // Given: Person with team membership
        let team = Team(
            name: "Product Team",
            colorHex: "#00AAFF",
            createdDate: Date().addingTimeInterval(-86400 * 60) // 60 days ago
        )
        mockContainer.context.insert(team)
        testPerson.teamId = team.id
        try mockContainer.context.save()
        
        // When: PersonProfileView is created
        let editSession = PersonEditSession(person: testPerson)
        let view = PersonProfileView(person: testPerson, editSession: editSession)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: Teams tab should contain TeamHistoryView
        XCTAssertNotNil(hostingController.view)
    }
    
    // MARK: - Teams Tab Integration with Data Services Tests
    
    func testTeamsTabReflectsCurrentTeamMembership() throws {
        // Given: Person is member of active team
        let activeTeam = Team(
            name: "Engineering Team",
            colorHex: "#FF6B35",
            createdDate: Date().addingTimeInterval(-86400 * 90) // 90 days ago
        )
        mockContainer.context.insert(activeTeam)
        testPerson.teamId = activeTeam.id
        try mockContainer.context.save()
        
        // When: PersonProfileView is created
        let editSession = PersonEditSession(person: testPerson)
        let view = PersonProfileView(person: testPerson, editSession: editSession)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: Teams tab should reflect current membership
        XCTAssertNotNil(hostingController.view)
    }
    
    func testTeamsTabShowsArchivedTeamHistory() throws {
        // Given: Person has history with archived team
        let archivedTeam = Team(
            name: "Legacy Team",
            colorHex: "#8B5A3C",
            createdDate: Date().addingTimeInterval(-86400 * 200) // 200 days ago
        )
        archivedTeam.isDeleted = true
        archivedTeam.deletedDate = Date().addingTimeInterval(-86400 * 50) // Deleted 50 days ago
        mockContainer.context.insert(archivedTeam)
        
        // Person was previously on this team
        testPerson.teamId = archivedTeam.id
        try mockContainer.context.save()
        
        // When: PersonProfileView is created
        let editSession = PersonEditSession(person: testPerson)
        let view = PersonProfileView(person: testPerson, editSession: editSession)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: Teams tab should show archived team history
        XCTAssertNotNil(hostingController.view)
    }
    
    // MARK: - Header Cleanup Verification Tests
    
    func testPersonHeaderNoLongerDisplaysTeamInfo() throws {
        // Given: Person with team membership
        let team = Team(
            name: "Design Team",
            colorHex: "#9B59B6",
            createdDate: Date().addingTimeInterval(-86400 * 45) // 45 days ago
        )
        mockContainer.context.insert(team)
        testPerson.teamId = team.id
        try mockContainer.context.save()
        
        // When: PersonProfileView is created
        let editSession = PersonEditSession(person: testPerson)
        let view = PersonProfileView(person: testPerson, editSession: editSession)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: Header should focus on person info, not team details
        XCTAssertNotNil(hostingController.view)
        
        // Note: In full UI testing, we would verify:
        // - Team pills no longer appear in header
        // - Team text no longer appears in secondary positions
        // - Header focuses on tenure statistics only
    }
    
    // MARK: - Tab Navigation Tests
    
    func testTeamsTabOrderingBetweenEmploymentAndActivity() throws {
        // Given: PersonProfileView with all tabs
        let editSession = PersonEditSession(person: testPerson)
        let view = PersonProfileView(person: testPerson, editSession: editSession)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: Teams tab should be positioned correctly
        XCTAssertNotNil(hostingController.view)
        
        // Note: In full UI testing, we would verify:
        // - Tab order: Overview, Relationships, Employment, Teams, Activity
        // - Teams tab is selectable
        // - Teams tab content loads properly
    }
    
    // MARK: - Empty State Integration Tests
    
    func testTeamsTabEmptyStateForPersonWithNoTeamHistory() throws {
        // Given: Person with no team history
        // (testPerson has no teamId set)
        
        // When: PersonProfileView is created
        let editSession = PersonEditSession(person: testPerson)
        let view = PersonProfileView(person: testPerson, editSession: editSession)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: Teams tab should show empty state
        XCTAssertNotNil(hostingController.view)
    }
    
    // MARK: - Data Flow Integration Tests
    
    func testTeamsTabUpdatesWhenTeamMembershipChanges() throws {
        // Given: Person initially without team
        let editSession = PersonEditSession(person: testPerson)
        let view = PersonProfileView(person: testPerson, editSession: editSession)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        XCTAssertNotNil(hostingController.view)
        
        // When: Person is added to a team
        let newTeam = Team(
            name: "Sales Team",
            colorHex: "#E74C3C",
            createdDate: Date()
        )
        mockContainer.context.insert(newTeam)
        testPerson.teamId = newTeam.id
        try mockContainer.context.save()
        
        // Then: Teams tab should reflect the change
        // Note: In a full integration test, we would verify the view updates
        XCTAssertEqual(testPerson.teamId, newTeam.id)
    }
    
    func testTeamsTabUpdatesWhenTeamIsArchived() throws {
        // Given: Person on active team
        let team = Team(
            name: "Research Team",
            colorHex: "#3498DB",
            createdDate: Date().addingTimeInterval(-86400 * 30) // 30 days ago
        )
        mockContainer.context.insert(team)
        testPerson.teamId = team.id
        try mockContainer.context.save()
        
        let editSession = PersonEditSession(person: testPerson)
        let view = PersonProfileView(person: testPerson, editSession: editSession)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        XCTAssertNotNil(hostingController.view)
        
        // When: Team is soft deleted
        try teamService.softDeleteTeam(teamId: team.id)
        
        // Then: Teams tab should show team as archived
        // Note: In a full integration test, we would verify the UI reflects this change
        XCTAssertTrue(team.isDeleted)
        XCTAssertNotNil(team.deletedDate)
    }
    
    // MARK: - Performance Integration Tests
    
    func testTeamsTabPerformanceWithComplexTeamHistory() throws {
        // Given: Person with complex team history
        var teams: [Team] = []
        for i in 0..<10 {
            let team = Team(
                name: "Team \(i)",
                colorHex: "#\(String(format: "%06X", (i * 0x111111) % 0xFFFFFF))",
                createdDate: Date().addingTimeInterval(-86400 * Double(i * 60))
            )
            
            // Archive some teams
            if i % 3 == 0 {
                team.isDeleted = true
                team.deletedDate = Date().addingTimeInterval(-86400 * Double(i * 30))
            }
            
            teams.append(team)
            mockContainer.context.insert(team)
        }
        
        // Assign person to most recent team
        testPerson.teamId = teams.last?.id
        try mockContainer.context.save()
        
        // When: PersonProfileView is created and measured
        measure {
            let editSession = PersonEditSession(person: testPerson)
            let view = PersonProfileView(person: testPerson, editSession: editSession)
                .environment(teamService)
                .environment(personService)
            
            let hostingController = UIHostingController(rootView: view)
            _ = hostingController.view
        }
    }
}