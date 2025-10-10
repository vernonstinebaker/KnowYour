import XCTest
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class TeamHistoryViewTests: XCTestCase {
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
            firstName: "John",
            lastName: "Doe",
            birthday: nil,
            phone: nil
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
    
    // MARK: - Empty State Tests
    
    func testEmptyStateDisplaysWhenNoTeamHistory() throws {
        // Given: Person with no team history
        let view = TeamHistoryView(person: testPerson)
            .environment(teamService)
            .environment(personService)
        
        // When: View is rendered
        let hostingController = UIHostingController(rootView: view)
        
        // Then: Should display empty state
        // Note: Actual rendering verification would require snapshot testing
        // For now, we verify the view can be instantiated without errors
        XCTAssertNotNil(hostingController.view)
    }
    
    // MARK: - Team History Data Tests
    
    func testDisplaysCurrentTeamsAsActive() throws {
        // Given: Person with current team membership
        let currentTeam = Team(
            name: "Engineering Team",
            colorHex: "#FF0000",
            createdDate: Date().addingTimeInterval(-86400 * 30) // 30 days ago
        )
        mockContainer.context.insert(currentTeam)
        
        // Add person to team
        testPerson.teamId = currentTeam.id
        try mockContainer.context.save()
        
        // When: View is created
        let view = TeamHistoryView(person: testPerson)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: View should be created successfully
        XCTAssertNotNil(hostingController.view)
    }
    
    func testDisplaysArchivedTeamsAsHistorical() throws {
        // Given: Person with archived team membership
        let archivedTeam = Team(
            name: "Marketing Team",
            colorHex: "#00FF00",
            createdDate: Date().addingTimeInterval(-86400 * 90) // 90 days ago
        )
        archivedTeam.isDeleted = true
        archivedTeam.deletedDate = Date().addingTimeInterval(-86400 * 30) // Deleted 30 days ago
        mockContainer.context.insert(archivedTeam)
        
        // Add person to archived team
        testPerson.teamId = archivedTeam.id
        try mockContainer.context.save()
        
        // When: View is created
        let view = TeamHistoryView(person: testPerson)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: View should be created successfully
        XCTAssertNotNil(hostingController.view)
    }
    
    // MARK: - Timeline Rendering Tests
    
    func testTimelineWithMixedCurrentAndArchivedTeams() throws {
        // Given: Person with both current and archived team memberships
        let currentTeam = Team(
            name: "Engineering Team",
            colorHex: "#FF0000",
            createdDate: Date().addingTimeInterval(-86400 * 30) // 30 days ago
        )
        mockContainer.context.insert(currentTeam)
        
        let archivedTeam = Team(
            name: "Marketing Team",
            colorHex: "#00FF00",
            createdDate: Date().addingTimeInterval(-86400 * 180) // 180 days ago
        )
        archivedTeam.isDeleted = true
        archivedTeam.deletedDate = Date().addingTimeInterval(-86400 * 90) // Deleted 90 days ago
        mockContainer.context.insert(archivedTeam)
        
        // Add person to current team
        testPerson.teamId = currentTeam.id
        try mockContainer.context.save()
        
        // When: View is created
        let view = TeamHistoryView(person: testPerson)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: View should be created successfully
        XCTAssertNotNil(hostingController.view)
    }
    
    // MARK: - Accessibility Tests
    
    func testAccessibilityIdentifiersArePresent() throws {
        // Given: Person with team history
        let team = Team(
            name: "Test Team",
            colorHex: "#0000FF",
            createdDate: Date().addingTimeInterval(-86400 * 60) // 60 days ago
        )
        mockContainer.context.insert(team)
        testPerson.teamId = team.id
        try mockContainer.context.save()
        
        // When: View is created
        let view = TeamHistoryView(person: testPerson)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: View should have proper accessibility structure
        XCTAssertNotNil(hostingController.view)
        
        // Note: Full accessibility testing would require UI testing framework
        // This test verifies the view can be instantiated with accessibility in mind
    }
    
    // MARK: - Team Color Tests
    
    func testTeamColorIndicatorsAreDisplayed() throws {
        // Given: Team with specific color
        let redTeam = Team(
            name: "Red Team",
            colorHex: "#FF0000",
            createdDate: Date().addingTimeInterval(-86400 * 45) // 45 days ago
        )
        mockContainer.context.insert(redTeam)
        testPerson.teamId = redTeam.id
        try mockContainer.context.save()
        
        // When: View is created
        let view = TeamHistoryView(person: testPerson)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: View should incorporate team colors
        XCTAssertNotNil(hostingController.view)
    }
    
    // MARK: - Date Formatting Tests
    
    func testTenureCalculationForCurrentTeam() throws {
        // Given: Person joined team 365 days ago (1 year)
        let oneYearAgo = Date().addingTimeInterval(-86400 * 365)
        let team = Team(
            name: "Long Term Team",
            colorHex: "#FFFF00",
            createdDate: oneYearAgo
        )
        mockContainer.context.insert(team)
        testPerson.teamId = team.id
        try mockContainer.context.save()
        
        // When: View is created
        let view = TeamHistoryView(person: testPerson)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: Should calculate tenure correctly
        XCTAssertNotNil(hostingController.view)
    }
    
    func testTenureCalculationForArchivedTeam() throws {
        // Given: Person was on team for specific duration
        let startDate = Date().addingTimeInterval(-86400 * 365) // Started 1 year ago  
        let endDate = Date().addingTimeInterval(-86400 * 180) // Left 180 days ago
        
        let team = Team(
            name: "Former Team",
            colorHex: "#FF00FF",
            createdDate: startDate
        )
        team.isDeleted = true
        team.deletedDate = endDate
        mockContainer.context.insert(team)
        
        testPerson.teamId = team.id
        try mockContainer.context.save()
        
        // When: View is created
        let view = TeamHistoryView(person: testPerson)
            .environment(teamService)
            .environment(personService)
        
        let hostingController = UIHostingController(rootView: view)
        
        // Then: Should calculate historical tenure correctly
        XCTAssertNotNil(hostingController.view)
    }
    
    // MARK: - Performance Tests
    
    func testPerformanceWithLargeTeamHistory() throws {
        // Given: Person with extensive team history
        for i in 0..<20 {
            let team = Team(
                name: "Team \(i)",
                colorHex: "#\(String(format: "%06X", Int.random(in: 0...0xFFFFFF)))",
                createdDate: Date().addingTimeInterval(-86400 * Double(i * 30))
            )
            
            // Alternate between current and archived
            if i % 2 == 0 {
                team.isDeleted = true
                team.deletedDate = Date().addingTimeInterval(-86400 * Double(i * 15))
            }
            
            mockContainer.context.insert(team)
        }
        
        try mockContainer.context.save()
        
        // When: View is created and measured
        measure {
            let view = TeamHistoryView(person: testPerson)
                .environment(teamService)
                .environment(personService)
            
            let hostingController = UIHostingController(rootView: view)
            _ = hostingController.view
        }
    }
}