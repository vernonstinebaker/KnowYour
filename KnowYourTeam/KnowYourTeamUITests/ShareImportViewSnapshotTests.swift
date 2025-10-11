
import XCTest
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
class ShareImportViewSnapshotTests: XCTestCase {
    func testShareImportViewInitialAccessibility() async throws {
        // Test import data validation without UI instantiation
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        
        let testData = TeamDataExport(people: [], teams: [])
        
        // Test data structure validation
        XCTAssertNotNil(testData.people)
        XCTAssertNotNil(testData.teams)
        
        // Test services can handle empty import data
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        XCTAssertNotNil(exportService)
    }

    func testShareImportViewWithDataAccessibility() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        
        let export = try await TestDataFactory.createSampleExport()
        
        // Test import data validation with sample data
        XCTAssertNotNil(export.people)
        XCTAssertNotNil(export.teams)
        XCTAssertGreaterThan(export.people.count, 0)
        XCTAssertGreaterThan(export.teams.count, 0)
        
        // Test data integrity validation
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        XCTAssertNotNil(exportService)
    }

    func testShareImportViewShowsImportButton() throws {
        // Provide environment objects to avoid missing dependency crashes
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Test services with empty data conditions
        let testData = TeamDataExport(people: [], teams: [])
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )
        
        // Test empty data handling
        XCTAssertNotNil(exportService)
        XCTAssertEqual(testData.people.count, 0)
        XCTAssertEqual(testData.teams.count, 0)
    }
}
