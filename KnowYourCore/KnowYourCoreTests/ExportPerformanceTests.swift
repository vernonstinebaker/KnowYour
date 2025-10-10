import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@MainActor
struct ExportPerformanceTests {
    // Helper to build service graph with empty state
    private func makeServices() async throws -> (PersonService, TeamService, SettingsService, DataExportService) {
        let container = try await TestModelContainerFactory.make()
        let persistence = await SwiftDataPersistenceService(container: container)
        let personService = await PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = await SettingsService(persistenceService: persistence)
        let exportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
        return (personService, teamService, settingsService, exportService)
    }

    // Helper to create large dataset
    private func createLargeDataset(personService: PersonService, teamService: TeamService, peopleCount: Int = 1000) async throws {
        var people: [Person] = []
        for i in 0..<peopleCount {
            let person = PersonFactory.make(
                first: "First\(i)",
                last: "Last\(i)",
                title: "Title\(i)"
            )
            people.append(person)
            try await personService.savePerson(person)
        }

        // Create teams
        let teamSize = 50
        for i in stride(from: 0, to: peopleCount, by: teamSize) {
            let endIndex = min(i + teamSize, peopleCount)
            let memberIds = people[i..<endIndex].map { $0.id }
            let team = TeamFactory.make(
                name: "Team\(i / teamSize)",
                color: TeamColor.allCases[i / teamSize % TeamColor.allCases.count],
                members: memberIds
            )
            teamService.addTeam(team)
        }
    }

    @Test func testLargeExportPerformance() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()

        // Create large dataset
        try await createLargeDataset(personService: personService, teamService: teamService, peopleCount: 1000)

        // Measure export time
        let startTime = Date()
        let export = try await exportService.buildExport(options: .init(scope: .all))
        let exportTime = Date().timeIntervalSince(startTime)

        #expect(export.people.count == 1000, "Should export all people")
        #expect(export.teams.count == 20, "Should export all teams") // 1000/50 = 20 teams
        #expect(exportTime < 5.0, "Export should complete in under 5 seconds for 1000 people")
    }

    @Test func testLargeJSONSerializationPerformance() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()

        // Create large dataset
        try await createLargeDataset(personService: personService, teamService: teamService, peopleCount: 1000)

        let export = try await exportService.buildExport(options: .init(scope: .all))

        // Measure JSON serialization time
        let startTime = Date()
        let jsonData = try exportService.exportAsJSON(export, prettyPrinted: false)
        let serializationTime = Date().timeIntervalSince(startTime)

        #expect(jsonData.count > 0, "JSON should be generated")
        #expect(serializationTime < 2.0, "JSON serialization should complete in under 2 seconds")
    }

    @Test func testLargeImportPerformance() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()

        // Create and export large dataset
        try await createLargeDataset(personService: personService, teamService: teamService, peopleCount: 500)
        let export = try await exportService.buildExport(options: .init(scope: .all))
        let jsonData = try exportService.exportAsJSON(export, prettyPrinted: false)

        // Clear data
        // Note: In a real test, we'd need to reset the container or use a new one

        // Measure import time
        let startTime = Date()
        let importResult = try await exportService.importFromJSON(jsonData)
        let importTime = Date().timeIntervalSince(startTime)

        #expect(importResult.peopleCount == 500, "Should import all people")
        #expect(importTime < 3.0, "Import should complete in under 3 seconds for 500 people")
    }

    @Test func testBackgroundExportPerformance() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()

        // Create dataset
        try await createLargeDataset(personService: personService, teamService: teamService, peopleCount: 200)

        // Measure background export
        let startTime = Date()
        let export = try await Task.detached {
            try await exportService.buildExport(options: .init(scope: .all))
        }.value
        let exportTime = Date().timeIntervalSince(startTime)

        #expect(export.people.count == 200, "Background export should work")
        #expect(exportTime < 2.0, "Background export should be fast")
    }

    @Test func testMemoryUsageDuringLargeExport() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()

        // Create large dataset
        try await createLargeDataset(personService: personService, teamService: teamService, peopleCount: 1000)

        // Export and check memory (in practice, we'd use Instruments, but here we just ensure it completes)
        let export = try await exportService.buildExport(options: .init(scope: .all))
        let jsonData = try exportService.exportAsJSON(export, prettyPrinted: false)

        #expect(jsonData.count > 100000, "Large JSON should be generated without memory issues")
    }
    
    @Test func testBackgroundExportWithProgress() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()
        try await createLargeDataset(personService: personService, teamService: teamService, peopleCount: 100)
        
        var progressValues: [Double] = []
        let progressCallback: DataExportService.ProgressCallback = { progress in
            progressValues.append(progress)
        }
        
        let options = DataExportService.ExportOptions(scope: .all, includeSettings: true)
        let export = try await exportService.buildExport(options: options, progress: progressCallback)
        
        // Verify progress was tracked
        #expect(progressValues.count > 0, "Progress callback should be called")
        #expect(progressValues.first == 0.1, "Progress should start at 10%")
        #expect(progressValues.last == 1.0, "Progress should end at 100%")
        
        // Verify export integrity
        #expect(export.people.count == 100)
        #expect(export.teams.count >= 0)
    }
    
    @Test func testConcurrentDataIntegrity() async throws {
        let (personService, teamService, _, exportService) = try await makeServices()
        try await createLargeDataset(personService: personService, teamService: teamService, peopleCount: 50)
        
        let options = DataExportService.ExportOptions(scope: .all, includeSettings: true)
        
        // Start multiple concurrent exports
        async let export1 = exportService.buildExport(options: options)
        async let export2 = exportService.buildExport(options: options)
        async let export3 = exportService.buildExport(options: options)
        
        let (result1, result2, result3) = try await (export1, export2, export3)
        
        // All exports should have same data
        #expect(result1.people.count == result2.people.count)
        #expect(result2.people.count == result3.people.count)
        #expect(result1.checksum == result2.checksum)
        #expect(result2.checksum == result3.checksum)
    }
}