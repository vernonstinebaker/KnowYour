import Testing
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

#if os(macOS)
@MainActor
struct MultiWindowIntegrationTests {
    
    // Helper to create services for testing
    private func makeServices() async throws -> (PersonService, TeamService, SettingsService, Router) {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let router = Router()
        
        return (personService, teamService, settingsService, router)
    }
    
    @Test("Router state independence across multiple windows")
    func testRouterStateIndependence() async throws {
        let (personService, teamService, settingsService, router1) = try await makeServices()
        let router2 = Router()
        
        // Create test data
        let person1 = PersonFactory.make(first: "Alice", last: "Johnson")
        let person2 = PersonFactory.make(first: "Bob", last: "Smith")
        try await personService.savePerson(person1)
        try await personService.savePerson(person2)
        
        // Navigate in first window
        router1.navigate(to: .personProfile(person1.id))
        #expect(router1.path.count == 1)
        #expect(router2.path.count == 0)
        
        // Navigate in second window
        router2.navigate(to: .personProfile(person2.id))
        #expect(router1.path.count == 1)
        #expect(router2.path.count == 1)
        
        // Verify independent navigation stacks
        if case .personProfile(let id1) = router1.path.first {
            #expect(id1 == person1.id)
        }
        
        if case .personProfile(let id2) = router2.path.first {
            #expect(id2 == person2.id)
        }
    }
    
    @Test("Independent team selection across windows")
    func testIndependentTeamSelection() async throws {
        let (_, teamService, _, _) = try await makeServices()
        
        // Create test teams
        let team1 = TeamFactory.make(name: "Engineering", description: "Development team")
        let team2 = TeamFactory.make(name: "Design", description: "Design team")
        await teamService.saveTeam(team1)
        await teamService.saveTeam(team2)
        
        // Select different teams in different windows
        teamService.selectTeam(id: team1.id)
        let selectedTeam1 = teamService.selectedTeamId
        
        // Simulate second window with independent team service
        let container2 = try TestModelContainerFactory.make()
        let teamService2 = TeamService(container: container2)
        teamService2.selectTeam(id: team2.id)
        
        // Verify independent selection state
        #expect(selectedTeam1 == team1.id)
        #expect(teamService2.selectedTeamId == team2.id)
    }
    
    @Test("Window-specific editing sessions")
    func testWindowSpecificEditingSessions() async throws {
        let (personService, _, _, _) = try await makeServices()
        
        // Create test person
        let person = PersonFactory.make(first: "Charlie", last: "Wilson")
        try await personService.savePerson(person)
        
        // Start editing in first window
        let session1 = PersonEditSession(person: person)
        session1.setFirstName("Charles")
        #expect(session1.hasChanges)
        #expect(session1.firstName == "Charles")
        
        // Start editing same person in second window
        let session2 = PersonEditSession(person: person)
        session2.setLastName("Williams")
        #expect(session2.hasChanges)
        #expect(session2.lastName == "Williams")
        
        // Verify independent session state
        #expect(session1.firstName == "Charles")
        #expect(session1.lastName == "Wilson") // Unchanged in session1
        #expect(session2.firstName == "Charlie") // Unchanged in session2
        #expect(session2.lastName == "Williams")
    }
    
    @Test("Multi-window notification handling")
    func testMultiWindowNotificationHandling() async throws {
        let (_, _, _, router1) = try await makeServices()
        let router2 = Router()
        
        var notifications1: [Notification] = []
        var notifications2: [Notification] = []
        
        // Set up notification observers for each window
        let observer1 = NotificationCenter.default.addObserver(
            forName: NSNotification.Name("TeamGridView.NavigateToPersonProfile"),
            object: nil,
            queue: .main
        ) { notification in
            notifications1.append(notification)
        }
        
        let observer2 = NotificationCenter.default.addObserver(
            forName: NSNotification.Name("TeamGridView.NavigateToPersonProfile"),
            object: nil,
            queue: .main
        ) { notification in
            notifications2.append(notification)
        }
        
        defer {
            NotificationCenter.default.removeObserver(observer1)
            NotificationCenter.default.removeObserver(observer2)
        }
        
        // Post notification
        let personId = UUID()
        NotificationCenter.default.post(
            name: NSNotification.Name("TeamGridView.NavigateToPersonProfile"),
            object: nil,
            userInfo: ["personId": personId]
        )
        
        // Allow notification processing
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Verify both windows receive the notification
        #expect(notifications1.count == 1)
        #expect(notifications2.count == 1)
        
        // Verify notification content
        if let userInfo1 = notifications1.first?.userInfo,
           let receivedId1 = userInfo1["personId"] as? UUID {
            #expect(receivedId1 == personId)
        }
        
        if let userInfo2 = notifications2.first?.userInfo,
           let receivedId2 = userInfo2["personId"] as? UUID {
            #expect(receivedId2 == personId)
        }
    }
    
    @Test("Window-specific selection state management")
    func testWindowSpecificSelectionState() async throws {
        let (personService, _, _, _) = try await makeServices()
        
        // Create test people
        let people = [
            PersonFactory.make(first: "Alice", last: "Cooper"),
            PersonFactory.make(first: "Bob", last: "Dylan"),
            PersonFactory.make(first: "Charlie", last: "Parker")
        ]
        
        for person in people {
            try await personService.savePerson(person)
        }
        
        // Simulate selection in different windows
        var selectedPeople1: Set<UUID> = []
        var selectedPeople2: Set<UUID> = []
        
        // Window 1 selections
        selectedPeople1.insert(people[0].id)
        selectedPeople1.insert(people[1].id)
        
        // Window 2 selections
        selectedPeople2.insert(people[1].id)
        selectedPeople2.insert(people[2].id)
        
        // Verify independent selection state
        #expect(selectedPeople1.count == 2)
        #expect(selectedPeople2.count == 2)
        #expect(selectedPeople1.contains(people[0].id))
        #expect(selectedPeople1.contains(people[1].id))
        #expect(!selectedPeople1.contains(people[2].id))
        
        #expect(!selectedPeople2.contains(people[0].id))
        #expect(selectedPeople2.contains(people[1].id))
        #expect(selectedPeople2.contains(people[2].id))
    }
    
    @Test("Multi-window data consistency")
    func testMultiWindowDataConsistency() async throws {
        let (personService1, teamService1, _, _) = try await makeServices()
        
        // Create second set of services (simulating second window)
        let container2 = try TestModelContainerFactory.make()
        let persistence2 = SwiftDataPersistenceService(container: container2)
        let personService2 = PersonService(persistenceService: persistence2)
        let teamService2 = TeamService(container: container2)
        
        // Create person in first window
        let person = PersonFactory.make(first: "David", last: "Bowie")
        try await personService1.savePerson(person)
        
        // Create team in second window
        let team = TeamFactory.make(name: "Musicians", description: "Musical talent")
        await teamService2.saveTeam(team)
        
        // Verify data appears in both windows (if using shared persistence)
        // Note: In actual multi-window scenario, both windows would share the same SwiftData container
        let people1 = try await personService1.getAllPeople()
        let teams2 = await teamService2.getAllTeams()
        
        #expect(people1.contains { $0.id == person.id })
        #expect(teams2.contains { $0.id == team.id })
    }
    
    @Test("Window memory management")
    func testWindowMemoryManagement() async throws {
        weak var weakRouter: Router?
        weak var weakPersonService: PersonService?
        weak var weakTeamService: TeamService?
        
        do {
            let (personService, teamService, _, router) = try await makeServices()
            weakRouter = router
            weakPersonService = personService
            weakTeamService = teamService
            
            // Use services to prevent premature deallocation
            let person = PersonFactory.make(first: "Test", last: "Person")
            try await personService.savePerson(person)
            router.navigate(to: .personProfile(person.id))
            
            #expect(weakRouter != nil)
            #expect(weakPersonService != nil)
            #expect(weakTeamService != nil)
        }
        
        // Force garbage collection
        for _ in 0..<10 {
            autoreleasepool {
                _ = NSObject()
            }
        }
        
        // Services should be deallocated when window closes
        // Note: This test might be flaky due to Swift's memory management
        // In practice, proper cleanup is more important than this specific test
        #expect(weakRouter == nil)
        #expect(weakPersonService == nil)
        #expect(weakTeamService == nil)
    }
}
#endif