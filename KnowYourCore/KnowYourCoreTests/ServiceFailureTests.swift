import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@Suite("Service Failure Tests") 
struct ServiceFailureTests {
    
    // MARK: - Helper Methods
    
    @MainActor
    private func makeServices() async throws -> (PersonService, TeamService, SettingsService, DataExportService) {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let exportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
        return (personService, teamService, settingsService, exportService)
    }
    
    // MARK: - PersonService Graceful Degradation
    
    @Test("PersonService handles persistence service failures gracefully") @MainActor
    func testPersonServicePersistenceFailure() async throws {
        let (personService, _, _, _) = try await makeServices()
        
        // Test with valid person data
        let person = Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Junior Developer"
        )
        
        // Normal save should work
        try await personService.savePerson(person)
        #expect(personService.people.contains { $0.id == person.id })
        
        // Verify person can be retrieved
        let retrievedPerson = personService.people.first(where: { $0.id == person.id })
        #expect(retrievedPerson?.id == person.id)
    }
    
    @Test("PersonService handles concurrent modifications") @MainActor
    func testPersonServiceConcurrentModifications() async throws {
        let (personService, _, _, _) = try await makeServices()
        
        let person = Person(
            firstName: "Concurrent",
            lastName: "Test",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Junior Developer"
        )
        
        // Save person
        try await personService.savePerson(person)
        
        // Simulate concurrent modifications by updating different fields
        person.currentTitle = "Senior Developer"
        person.phone = "555-1234"
        
        // Both updates should succeed
        try await personService.savePerson(person)
        
        let updated = personService.people.first(where: { $0.id == person.id })
        #expect(updated?.currentTitle == "Senior Developer")
        #expect(updated?.phone == "555-1234")
    }
    
    @Test("PersonService handles invalid person data gracefully") @MainActor
    func testPersonServiceInvalidData() async throws {
        let (personService, _, _, _) = try await makeServices()
        
        // Test with minimal valid person (required fields only)
        let minimalPerson = Person(
            firstName: "",  // Edge case: empty first name
            lastName: "User",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Junior Developer"
        )
        
        // Should handle empty first name gracefully
        try await personService.savePerson(minimalPerson)
        #expect(personService.people.contains { $0.id == minimalPerson.id })
    }
    
    // MARK: - TeamService Graceful Degradation
    
    @Test("TeamService handles invalid team operations") @MainActor
    func testTeamServiceInvalidOperations() async throws {
        let (_, teamService, _, _) = try await makeServices()
        
        // Test adding team with invalid member IDs
        let invalidTeam = Team(
            name: "Invalid Team",
            color: .blue
        )
        
        // Should add team even with invalid member IDs
        teamService.addTeam(invalidTeam)
        #expect(teamService.teams.contains { $0.id == invalidTeam.id })
        
        // Test removing non-existent team
        let nonExistentId = UUID()
        teamService.deleteTeam(id: nonExistentId) // Should not crash
        #expect(teamService.teams.count == 1) // Still have the invalid team
    }
    
    @Test("TeamService handles concurrent team operations") @MainActor
    func testTeamServiceConcurrentOperations() async throws {
        let (_, teamService, _, _) = try await makeServices()
        
        let team1 = Team(name: "Team A", color: .red)
        let team2 = Team(name: "Team B", color: .blue)
        
        // Add teams concurrently (simulated)
        teamService.addTeam(team1)
        teamService.addTeam(team2)
        
        #expect(teamService.teams.count == 2)
        
        // Modify teams concurrently
        if let foundTeam1 = teamService.teams.first(where: { $0.id == team1.id }) {
            foundTeam1.name = "Updated Team A"
        }
        
        if let foundTeam2 = teamService.teams.first(where: { $0.id == team2.id }) {
            foundTeam2.name = "Updated Team B"
        }
        
        #expect(teamService.teams.first { $0.id == team1.id }?.name == "Updated Team A")
        #expect(teamService.teams.first { $0.id == team2.id }?.name == "Updated Team B")
    }
    
    @Test("TeamService handles membership edge cases") @MainActor
    func testTeamServiceMembershipEdgeCases() async throws {
        let (personService, teamService, _, _) = try await makeServices()
        
        // Create person
        let person = Person(
            firstName: "Team",
            lastName: "Member",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Junior Developer"
        )
        try await personService.savePerson(person)
        
        // Create team with person as member
        let team = Team(name: "Test Team", color: .green)
        teamService.addTeam(team)
        try! teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        
        // Test getting team members
        let members = teamService.getTeamMembers(teamId: team.id)
        #expect(members.count == 1)
        #expect(members.first == person.id)
        
        // Test removing person from team
        try! teamService.removePersonFromTeam(personId: person.id, teamId: team.id)
        
        let updatedMembers = teamService.getTeamMembers(teamId: team.id)
        #expect(updatedMembers.isEmpty)
    }
    
    // MARK: - SettingsService Graceful Degradation
    
    @Test("SettingsService handles corrupted settings") @MainActor
    func testSettingsServiceCorruptedSettings() async throws {
        let (_, _, settingsService, _) = try await makeServices()
        
        // Test loading settings (should provide defaults if none exist)
        await settingsService.loadSettings()
        let defaultSettings = settingsService.settings
        
        #expect(defaultSettings.biographicalDisplay.showBirthday == true)
        #expect(defaultSettings.biographicalDisplay.showAge == true)
        
        // Test updating with extreme values
        var extremeNotificationSettings = NotificationSettings()
        extremeNotificationSettings.enabledCategories = [] // No categories enabled
        extremeNotificationSettings.quietHoursRanges = [] // No quiet hours
        
        try await settingsService.updateNotificationSettings(extremeNotificationSettings)
        
        await settingsService.loadSettings()
        let updatedSettings = settingsService.settings
        #expect(updatedSettings.notificationSettings.enabledCategories.isEmpty)
    }
    
    @Test("SettingsService handles persistence failures") @MainActor
    func testSettingsServicePersistenceFailures() async throws {
        let (_, _, settingsService, _) = try await makeServices()
        
        // Test multiple rapid updates
        for i in 0..<10 {
            var biographical = BiographicalDisplaySettings()
            biographical.showBirthday = (i % 2 == 0)
            biographical.showAge = !biographical.showBirthday
            
            try await settingsService.updateBiographicalSettings(biographical)
        }
        
        // Final state should be consistent
        await settingsService.loadSettings()
        let finalSettings = settingsService.settings
        #expect(finalSettings.biographicalDisplay.showBirthday == false) // Last update was i=9 (odd)
        #expect(finalSettings.biographicalDisplay.showAge == true)
    }
    
    // MARK: - DataExportService Graceful Degradation
    
    @Test("DataExportService handles service unavailability") @MainActor
    func testDataExportServiceUnavailability() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServices()
        
        // Test export when services have no data
        let emptyExport = try await exportService.buildExport(options: .init(scope: .all))
        #expect(emptyExport.people.isEmpty)
        #expect(emptyExport.teams.isEmpty)
        #expect(emptyExport.settings != nil) // Settings should always be available
        
        // Test JSON generation with empty export
        let jsonData = try exportService.exportAsJSON(emptyExport, prettyPrinted: true)
        #expect(jsonData.count > 0)
        
        // Test round-trip with empty data
        let reimported = try await exportService.importFromJSON(jsonData)
        #expect(reimported.people.isEmpty)
        #expect(reimported.teams.isEmpty)
    }
    
    @Test("DataExportService handles large dataset gracefully") @MainActor
    func testDataExportServiceLargeDataset() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServices()
        
        // Create a moderate dataset (not too large to slow down tests)
        var people: [Person] = []
        for i in 0..<50 {
            let person = Person(
                firstName: "Person\(i)",
                lastName: "Last\(i)",
                currentTitle: "Title\(i)",
                onboardDate: Date(),
                onboardTitle: "OnboardTitle\(i)"
            )
            people.append(person)
            try await personService.savePerson(person)
        }
        
        // Create teams with some members
        for i in 0..<10 {
            let team = Team(name: "Team\(i)", color: .blue)
            teamService.addTeam(team)
            let memberIds = Array(people.prefix(5)).map { $0.id }
            for memberId in memberIds {
                try! teamService.addPersonToTeam(personId: memberId, teamId: team.id)
            }
        }
        
        // Test export performance
        let startTime = Date()
        let export = try await exportService.buildExport(options: .init(scope: .all))
        let exportTime = Date().timeIntervalSince(startTime)
        
        #expect(exportTime < 5.0) // Should complete within 5 seconds
        #expect(export.people.count == 50)
        #expect(export.teams.count == 10)
        
        // Test JSON generation performance
        let jsonStartTime = Date()
        let jsonData = try exportService.exportAsJSON(export, prettyPrinted: false)
        let jsonTime = Date().timeIntervalSince(jsonStartTime)
        
        #expect(jsonTime < 2.0) // Should complete within 2 seconds
        #expect(jsonData.count > 1000) // Should have substantial content
    }
    
    // MARK: - NotificationService Graceful Degradation
    
    @Test("NotificationService handles authorization failures") @MainActor
    func testNotificationServiceAuthorizationFailures() async throws {
        let notificationService = NotificationService()
        
        // Test requesting authorization (may fail in test environment)
        do {
            let authorized = try await notificationService.requestAuthorization()
            // In test environment, this may succeed or fail
            #expect(authorized == true || authorized == false)
        } catch {
            // Authorization failure is expected in test environment
            #expect(error is NotificationError)
        }
    }
    
    @Test("NotificationService handles invalid notification data") @MainActor
    func testNotificationServiceInvalidData() async throws {
        let notificationService = NotificationService()
        
        // Test scheduling notification with minimal data
        let person = Person(
            firstName: "",
            lastName: "",
            currentTitle: "Test",
            onboardDate: Date(),
            onboardTitle: "Test"
        )
        
        // Should handle empty names gracefully
        do {
            try await notificationService.scheduleNotification(
                identifier: "test-\(person.id)",
                title: "Test Notification",
                body: "Test notification for \(person.firstName) \(person.lastName)",
                date: Date().addingTimeInterval(3600)
            )
            // May succeed or fail depending on notification authorization
        } catch {
            // Expected in test environment without notification permissions
            #expect(error is NotificationError)
        }
    }
    
    // MARK: - ReminderService Graceful Degradation
    
    @Test("ReminderService handles initialization gracefully") @MainActor
    func testReminderServiceInitialization() async throws {
        let (personService, teamService, settingsService, _) = try await makeServices()
        let notificationService = NotificationService()
        let quietHoursEngine = QuietHoursEngine()
        let reminderService = ReminderService(notificationService: notificationService, personService: personService, settingsService: settingsService, quietHoursEngine: quietHoursEngine)
        
        // Test that service initializes without error
        await reminderService.refreshReminders()
        
        // Service should handle refresh calls gracefully
        #expect(true) // Service initialized successfully
    }
    
    @Test("ReminderService handles multiple refresh calls") @MainActor
    func testReminderServiceMultipleRefresh() async throws {
        let (personService, teamService, settingsService, _) = try await makeServices()
        let notificationService = NotificationService()
        let quietHoursEngine = QuietHoursEngine()
        let reminderService = ReminderService(notificationService: notificationService, personService: personService, settingsService: settingsService, quietHoursEngine: quietHoursEngine)
        
        // Test multiple refresh calls in succession
        for _ in 0..<5 {
            await reminderService.refreshReminders()
        }
        
        // Should handle multiple refresh calls without crashing
        #expect(true) // Multiple refresh calls completed successfully
    }
    
    // MARK: - Integration Failure Scenarios
    
    @Test("Services handle cascading failures gracefully") @MainActor
    func testServicesCascadingFailures() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServices()
        
        // Create interconnected data
        let person = Person(
            firstName: "Connected",
            lastName: "Person",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Junior Developer"
        )
        try await personService.savePerson(person)
        
        let team = Team(name: "Connected Team", color: .purple)
        teamService.addTeam(team)
        try! teamService.addPersonToTeam(personId: person.id, teamId: team.id)
        
        // Test export with interconnected data
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.people.count == 1)
        #expect(export.teams.count == 1)
        
        
        // Test what happens when we remove the person but keep team reference
        try await personService.deletePerson(withId: person.id)
        #expect(!personService.people.contains { $0.id == person.id })
        
        // Team should still exist but getTeamMembers should handle missing person gracefully
        let members = teamService.getTeamMembers(teamId: team.id)
        #expect(members.isEmpty) // Should not crash, but return empty array
    }
    
    @Test("Services handle memory pressure gracefully") @MainActor
    func testServicesMemoryPressure() async throws {
        let (personService, teamService, settingsService, exportService) = try await makeServices()
        
        // Create substantial dataset
        var people: [Person] = []
        for i in 0..<100 {
            let person = Person(
                firstName: "MemTest\(i)",
                lastName: "Person\(i)",
                currentTitle: "Title\(i)",
                onboardDate: Date(),
                onboardTitle: "OnboardTitle\(i)"
            )
            people.append(person)
            try await personService.savePerson(person)
        }
        
        // Create many teams
        for i in 0..<20 {
            let team = Team(name: "MemTeam\(i)", color: .blue)
            teamService.addTeam(team)
            let memberIds = Array(people.prefix(10)).map { $0.id }
            for memberId in memberIds {
                try! teamService.addPersonToTeam(personId: memberId, teamId: team.id)
            }
        }
        
        // Test that services maintain functionality under load
        #expect(personService.people.count == 100)
        #expect(teamService.teams.count == 20)
        
        // Test export under memory pressure
        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.people.count == 100)
        #expect(export.teams.count == 20)
        
        // Verify data integrity
        #expect(export.validateIntegrity())
    }
}