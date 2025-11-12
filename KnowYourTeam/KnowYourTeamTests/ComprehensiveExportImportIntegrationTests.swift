import Testing
import SwiftUI
import SwiftData
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
struct ComprehensiveExportImportIntegrationTests {
    
    // Helper to create services with realistic data
    private func makeServicesWithRealisticData() async throws -> (PersonService, TeamService, SettingsService, DataExportService) {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        
        // Create realistic organizational data
        let executives = [
            PersonFactory.make(first: "Sarah", last: "Chen", title: "CEO"),
            PersonFactory.make(first: "Michael", last: "Rodriguez", title: "CTO"),
            PersonFactory.make(first: "Jennifer", last: "Park", title: "VP of Engineering")
        ]
        
        let engineers = [
            PersonFactory.make(first: "Alex", last: "Thompson", title: "Senior Software Engineer"),
            PersonFactory.make(first: "Jamie", last: "Kumar", title: "Full Stack Developer"),
            PersonFactory.make(first: "Taylor", last: "Wilson", title: "Backend Engineer"),
            PersonFactory.make(first: "Morgan", last: "Davis", title: "Frontend Engineer")
        ]
        
        let designers = [
            PersonFactory.make(first: "Jordan", last: "Smith", title: "Senior UX Designer"),
            PersonFactory.make(first: "Casey", last: "Brown", title: "Product Designer"),
            PersonFactory.make(first: "Riley", last: "Johnson", title: "Visual Designer")
        ]
        
        let allPeople = executives + engineers + designers
        for person in allPeople {
            try await personService.savePerson(person)
        }
        
        // Create realistic team structure
        let executiveTeam = TeamFactory.make(
            name: "Executive Team",
            color: .purple
        )
        
        let engineeringTeam = TeamFactory.make(
            name: "Engineering",
            color: .blue
        )
        
        let designTeam = TeamFactory.make(
            name: "Design",
            color: .green
        )
        
        let crossFunctionalTeam = TeamFactory.make(
            name: "Product Development",
            color: .orange
        )
        
        let allTeams = [executiveTeam, engineeringTeam, designTeam, crossFunctionalTeam]
        for team in allTeams {
            let _ = teamService.addTeam(team)
        }

        // Create membership records for all team members
        for person in executives {
            try teamService.addPersonToTeam(personId: person.id, teamId: executiveTeam.id)
        }
        for person in engineers {
            try teamService.addPersonToTeam(personId: person.id, teamId: engineeringTeam.id)
        }
        try teamService.addPersonToTeam(personId: executives[1].id, teamId: engineeringTeam.id) // CTO in engineering too
        for person in designers {
            try teamService.addPersonToTeam(personId: person.id, teamId: designTeam.id)
        }
        try teamService.addPersonToTeam(personId: executives[2].id, teamId: crossFunctionalTeam.id) // VP
        try teamService.addPersonToTeam(personId: engineers[0].id, teamId: crossFunctionalTeam.id)
        try teamService.addPersonToTeam(personId: engineers[1].id, teamId: crossFunctionalTeam.id)
        try teamService.addPersonToTeam(personId: designers[0].id, teamId: crossFunctionalTeam.id)
        
        // Configure realistic settings
        try await settingsService.toggleNotificationsEnabled(true)
        try await settingsService.updateReminderDays(for: .birthdays, days: 3)
        try await settingsService.updateReminderDays(for: .workAnniversaries, days: 7)
        
        return (personService, teamService, settingsService, exportService)
    }
    
    // MARK: - Full Organization Export/Import Tests
    
    @Test func testFullOrganizationExportImportCycle() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithRealisticData()
        
        // Capture initial state
        let initialPeopleCount = personService.people.count
        let initialTeamsCount = teamService.teams.count
        let _ = teamService.selectedTeamId
        
        #expect(initialPeopleCount == 10) // 3 executives + 4 engineers + 3 designers
        #expect(initialTeamsCount == 4) // Executive, Engineering, Design, Product Development
        
        // Export full organization
        let fullExport = try await exportService.buildExport(options: .init(scope: .all))
        
        #expect(fullExport.people.count == initialPeopleCount)
        #expect(fullExport.teams.count == initialTeamsCount)
        #expect(fullExport.validateIntegrity())
        #expect(fullExport.settings != nil)
        
        // Verify team membership integrity in export
        let engineeringTeamExport = fullExport.teams.first { $0.name == "Engineering" }
        #expect(engineeringTeamExport?.memberIds.count == 5) // 4 engineers + CTO
        
        let productTeamExport = fullExport.teams.first { $0.name == "Product Development" }
        #expect(productTeamExport?.memberIds.count == 4) // VP + 2 engineers + 1 designer
        
        // Create JSON export
        let jsonData = try exportService.exportAsJSON(fullExport)
        #expect(jsonData.count > 1000) // Should be substantial JSON
        
        // Clear existing data to simulate fresh import
        for person in personService.people {
            try await personService.deletePerson(withId: person.id)
        }
        for team in teamService.teams {
            teamService.deleteTeam(id: team.id)
        }
        
        #expect(personService.people.isEmpty)
        #expect(teamService.teams.isEmpty)
        
        // Import from JSON
        let importedExport = try await exportService.importFromJSON(jsonData)
        #expect(importedExport.validateIntegrity())
        #expect(importedExport.people.count == initialPeopleCount)
        #expect(importedExport.teams.count == initialTeamsCount)
        
        // Apply imported data
        try await exportService.importAndApplyData(importedExport, mergeStrategy: .replace)
        
        // Verify full restoration
        #expect(personService.people.count == initialPeopleCount)
        #expect(teamService.teams.count == initialTeamsCount)
        
        // Verify specific people were restored
        let sarahChen = personService.people.first { $0.firstName == "Sarah" && $0.lastName == "Chen" }
        #expect(sarahChen != nil)
        #expect(sarahChen?.currentTitle == "CEO")
        
        // Verify team structures were restored
        let restoredEngineering = teamService.teams.first { $0.name == "Engineering" }
        #expect(restoredEngineering != nil)
        #expect(teamService.getTeamMembers(teamId: restoredEngineering!.id).count == 5)
        #expect(restoredEngineering?.color == .blue)
        
        // Verify cross-team memberships were preserved
        let cto = personService.people.first { $0.currentTitle == "CTO" }
        #expect(cto != nil)
        
        let executiveTeam = teamService.teams.first { $0.name == "Executive Team" }
        let engineeringTeam = teamService.teams.first { $0.name == "Engineering" }
        
        #expect(teamService.getTeamMembers(teamId: executiveTeam!.id).contains(cto!.id))
        #expect(teamService.getTeamMembers(teamId: engineeringTeam!.id).contains(cto!.id))
    }
    
    // MARK: - Team-Scoped Export/Import Tests
    
    @Test func testTeamScopedExportImportWithDependencies() async throws {
        let (_, teamService, _, exportService) = try await makeServicesWithRealisticData()
        
        let engineeringTeam = try #require(teamService.teams.first { $0.name == "Engineering" })
        
        // Export only engineering team
        let teamExport = try await exportService.buildExport(options: .init(scope: .team(engineeringTeam.id)))
        
        #expect(teamExport.teams.count == 1)
        #expect(teamExport.people.count == 5) // 4 engineers + CTO
        #expect(teamExport.validateIntegrity())
        
        // Verify only engineering team members are included
        let engineeringTeamExport = teamExport.teams.first!
        #expect(engineeringTeamExport.name == "Engineering")
        #expect(engineeringTeamExport.memberIds.count == 5)
        
        // Verify all team members are in the people export
        for memberId in engineeringTeamExport.memberIds {
            let memberInExport = teamExport.people.contains { $0.id == memberId }
            #expect(memberInExport)
        }
        
        // Create fresh services for import testing
        let newContainer = try TestModelContainerFactory.make()
        let newPersistence = SwiftDataPersistenceService(container: newContainer)
        let newPersonService = PersonService(persistenceService: newPersistence)
        let newTeamService = TeamService(container: newContainer)
        let newSettingsService = SettingsService(persistenceService: newPersistence)
        let newExportService = DataExportService(
            personService: newPersonService,
            teamService: newTeamService,
            settingsService: newSettingsService
        )
        
        // Import team-scoped data into fresh environment
        let jsonData = try exportService.exportAsJSON(teamExport)
        let importedExport = try await newExportService.importFromJSON(jsonData)
        
        try await newExportService.importAndApplyData(importedExport, mergeStrategy: .replace)
        
        // Verify only engineering team data was imported
        #expect(newPersonService.people.count == 5)
        #expect(newTeamService.teams.count == 1)
        #expect(newTeamService.teams.first?.name == "Engineering")
        
        // Verify team membership is intact
        let importedTeam = newTeamService.teams.first!
        #expect(teamService.getTeamMembers(teamId: importedTeam.id).count == 5)
        
        for memberId in teamService.getTeamMembers(teamId: importedTeam.id) {
            let memberExists = newPersonService.people.contains { $0.id == memberId }
            #expect(memberExists)
        }
    }
    
    // MARK: - Merge Strategy Integration Tests
    
    @Test func testMergeStrategyWithConflictResolution() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithRealisticData()
        
        // Create initial export
        let initialExport = try await exportService.buildExport(options: .init(scope: .all))
        let initialJsonData = try exportService.exportAsJSON(initialExport)
        
        // Modify data in current system
        let sarah = try #require(personService.people.first { $0.firstName == "Sarah" })
        sarah.currentTitle = "Chief Executive Officer" // Changed from "CEO"
        sarah.updateLastModified()
        try await personService.savePerson(sarah)
        
        // Add a new person
        let newPerson = PersonFactory.make(first: "David", last: "Kim", title: "DevOps Engineer")
        try await personService.savePerson(newPerson)
        
        // Add a new team
        let devopsTeam = TeamFactory.make(name: "DevOps", color: .red)
        let _ = teamService.addTeam(devopsTeam)
        try teamService.addPersonToTeam(personId: newPerson.id, teamId: devopsTeam.id)
        
        // Current state: 11 people, 5 teams
        #expect(personService.people.count == 11)
        #expect(teamService.teams.count == 5)
        
        // Import original data with merge strategy
        let importedExport = try await exportService.importFromJSON(initialJsonData)
        try await exportService.importAndApplyData(importedExport, mergeStrategy: .merge)
        
        // Verify merge behavior
        #expect(personService.people.count == 11) // No duplicates, new person preserved
        #expect(teamService.teams.count == 5) // No duplicates, new team preserved
        
        // Verify conflicting person was updated with imported version
        let mergedSarah = try #require(personService.people.first { $0.firstName == "Sarah" })
        #expect(mergedSarah.currentTitle == "CEO") // Imported version takes precedence
        
        // Verify new data was preserved
        let preservedDavid = personService.people.first { $0.firstName == "David" }
        #expect(preservedDavid != nil)
        
        let preservedDevopsTeam = teamService.teams.first { $0.name == "DevOps" }
        #expect(preservedDevopsTeam != nil)
    }
    
    @Test func testReplaceStrategyCompleteOverwrite() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithRealisticData()
        
        // Create export of current state
        let originalExport = try await exportService.buildExport(options: .init(scope: .all))
        let originalJsonData = try exportService.exportAsJSON(originalExport)
        
        // Significantly modify current data
        // Remove half the people
        let peopleToRemove = Array(personService.people.prefix(5))
        for person in peopleToRemove {
            try await personService.deletePerson(withId: person.id)
        }
        
        // Remove half the teams
        let teamsToRemove = Array(teamService.teams.prefix(2))
        for team in teamsToRemove {
            teamService.deleteTeam(id: team.id)
        }
        
        // Add completely new data
        let alienPeople = [
            PersonFactory.make(first: "Zara", last: "Xenon", title: "Alien Ambassador"),
            PersonFactory.make(first: "Quin", last: "Quasar", title: "Space Explorer")
        ]
        
        for person in alienPeople {
            try await personService.savePerson(person)
        }
        
        let alienTeam = TeamFactory.make(name: "Galactic Exploration", color: .pink)
        let _ = teamService.addTeam(alienTeam)
        
        // Current state is completely different
        #expect(personService.people.count == 7) // 5 removed + 2 alien = 7 total
        #expect(teamService.teams.count == 3) // 2 removed + 1 alien = 3 total
        
        let hasAliens = personService.people.contains { $0.firstName == "Zara" }
        #expect(hasAliens)
        
        // Import original data with replace strategy
        let importedExport = try await exportService.importFromJSON(originalJsonData)
        try await exportService.importAndApplyData(importedExport, mergeStrategy: .replace)
        
        // Verify complete restoration to original state
        #expect(personService.people.count == 10) // Back to original 10
        #expect(teamService.teams.count == 4) // Back to original 4
        
        // Verify alien data was removed
        let noAliens = !personService.people.contains { $0.firstName == "Zara" }
        #expect(noAliens)
        
        let noAlienTeam = !teamService.teams.contains { $0.name == "Galactic Exploration" }
        #expect(noAlienTeam)
        
        // Verify original data was restored
        let restoredSarah = personService.people.first { $0.firstName == "Sarah" }
        #expect(restoredSarah != nil)
        #expect(restoredSarah?.currentTitle == "CEO")
        
        let restoredEngineering = teamService.teams.first { $0.name == "Engineering" }
        #expect(restoredEngineering != nil)
    }
    
    // MARK: - Large Dataset Integration Tests
    
    @Test func testLargeDatasetExportImportIntegration() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        
        // Create large realistic dataset
        let departments = ["Engineering", "Design", "Product", "Marketing", "Sales", "HR", "Finance", "Operations"]
        let roles = ["Manager", "Senior", "Lead", "Principal", "Director", "VP", "Specialist", "Analyst"]
        let names = ["Alex", "Blake", "Casey", "Dana", "Ellis", "Finley", "Gray", "Harper", "Indigo", "Jules"]
        
        var allPeople: [Person] = []
        var departmentTeams: [Team] = []
        
        // Create 8 departments with 12-15 people each (96-120 total people)
        for (deptIndex, dept) in departments.enumerated() {
            let peopleInDept = (12...15).randomElement()!
            var deptPeople: [Person] = []
            
            for personIndex in 0..<peopleInDept {
                let firstName = names.randomElement()!
                let lastName = "\(dept)Person\(personIndex)"
                let title = "\(roles.randomElement()!) \(dept) \(roles.randomElement()!)"
                
                let person = PersonFactory.make(first: firstName, last: lastName, title: title)
                try await personService.savePerson(person)
                allPeople.append(person)
                deptPeople.append(person)
            }
            
            // Create department team
            let teamColor: TeamColor = [.blue, .green, .red, .orange, .purple, .pink, .yellow, .indigo][deptIndex]
            let deptTeam = TeamFactory.make(
                name: dept,
                color: teamColor
            )
            let _ = teamService.addTeam(deptTeam)
            departmentTeams.append(deptTeam)
            
            // Add members to department team
            for person in deptPeople {
                try teamService.addPersonToTeam(personId: person.id, teamId: deptTeam.id)
            }
        }
        
        // Create cross-functional teams
        let crossFunctionalTeams = [
            ("Product Development", [0, 1, 2]), // Engineering, Design, Product
            ("Go-to-Market", [3, 4, 5]), // Marketing, Sales, HR
            ("Operations", [6, 7]) // Finance, Operations
        ]
        
        for (teamName, deptIndices) in crossFunctionalTeams {
            var crossFunctionalMembers: [UUID] = []
            for deptIndex in deptIndices {
                let deptTeam = departmentTeams[deptIndex]
                let teamMembers = teamService.getTeamMembers(teamId: deptTeam.id)
                // Add 3-5 people from each department
                let membersToAdd = Array(teamMembers.prefix((3...5).randomElement()!))
                crossFunctionalMembers.append(contentsOf: membersToAdd)
            }
            
            let crossTeam = TeamFactory.make(
                name: teamName,
                color: .indigo
            )
            let _ = teamService.addTeam(crossTeam)
            
            // Add cross-functional members to the team
            for memberId in crossFunctionalMembers {
                try teamService.addPersonToTeam(personId: memberId, teamId: crossTeam.id)
            }
        }
        
        let totalPeople = personService.people.count
        let totalTeams = teamService.teams.count
        
        #expect(totalPeople >= 96)
        #expect(totalPeople <= 120)
        #expect(totalTeams == 11) // 8 departments + 3 cross-functional
        
        // Test export performance and integrity
        let startTime = Date()
        let largeExport = try await exportService.buildExport(options: .init(scope: .all))
        let exportTime = Date().timeIntervalSince(startTime)
        
        #expect(exportTime < 5.0) // Should export large dataset within 5 seconds
        #expect(largeExport.people.count == totalPeople)
        #expect(largeExport.teams.count == totalTeams)
        #expect(largeExport.validateIntegrity())
        
        // Test JSON serialization performance
        let jsonStartTime = Date()
        let jsonData = try exportService.exportAsJSON(largeExport)
        let jsonTime = Date().timeIntervalSince(jsonStartTime)
        
        #expect(jsonTime < 3.0) // Should serialize within 3 seconds
        #expect(jsonData.count > 30000) // Should be substantial JSON
        
        // Test import performance
        let importStartTime = Date()
        let importedExport = try await exportService.importFromJSON(jsonData)
        let importTime = Date().timeIntervalSince(importStartTime)
        
        #expect(importTime < 5.0) // Should import within 5 seconds
        #expect(importedExport.validateIntegrity())
        #expect(importedExport.people.count == largeExport.people.count)
        #expect(importedExport.teams.count == largeExport.teams.count)
        
        // Verify complex team memberships were preserved
        for originalTeam in largeExport.teams {
            let importedTeam = try #require(importedExport.teams.first { $0.id == originalTeam.id })
            let importedTeamMembers = teamService.getTeamMembers(teamId: importedTeam.id)
            #expect(importedTeamMembers.count == originalTeam.memberIds.count)
            #expect(Set(importedTeamMembers) == Set(originalTeam.memberIds))
        }
    }
    
    // MARK: - Error Recovery Integration Tests
    
    @Test func testPartialImportRecovery() async throws {
        let (personService, teamService, _, exportService) = try await makeServicesWithRealisticData()
        
        // Create valid export
        let validExport = try await exportService.buildExport(options: .init(scope: .all))
        let validJsonData = try exportService.exportAsJSON(validExport)
        
        // Create partially corrupted import (remove some people but keep team references)
        var jsonString = String(data: validJsonData, encoding: .utf8)!
        
        // Find and remove one person from the JSON while keeping team references
        // This should test the system's ability to handle missing references
        let originalLength = jsonString.count
        if let range = jsonString.range(of: "\"firstName\":\\s*\"Sarah\"[^}]*}[,]?", options: .regularExpression) {
            jsonString.removeSubrange(range)
        }
        // Verify corruption actually occurred
        let corruptionOccurred = jsonString.count < originalLength
        
        let corruptedJsonData = jsonString.data(using: .utf8)!
        
        // Clear current data
        for person in personService.people {
            try await personService.deletePerson(withId: person.id)
        }
        for team in teamService.teams {
            teamService.deleteTeam(id: team.id)
        }
        
        // Import corrupted data - this should either succeed with warnings or fail gracefully
        do {
            let importedExport = try await exportService.importFromJSON(corruptedJsonData)
            try await exportService.importAndApplyData(importedExport, mergeStrategy: .replace)
            
            // If import succeeded, verify data integrity
            #expect(personService.people.count >= 8) // Should be less than original 10
            #expect(teamService.teams.count == 4) // Teams should still be imported
            
            // Verify partial import succeeded (some people may be missing due to corruption)
            if corruptionOccurred {
                #expect(personService.people.count < validExport.people.count)
            } else {
                // If corruption didn't occur, we should get all people back
                #expect(personService.people.count == validExport.people.count)
            }
            
        } catch {
            // If import failed, that's also acceptable behavior for corrupted data
            #expect(error is DecodingError)
        }
    }
}
