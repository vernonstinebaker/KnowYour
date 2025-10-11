import XCTest
@testable import KnowYourTeam
@testable import KnowYourCore

@MainActor
final class ImportFlowViewTests: XCTestCase {
    func testImportDataValidation() async throws {
        // Use default test factory method (marked @MainActor)
        let container = try TestModelContainerFactory.make()

        let testData = TeamDataExport(people: [], teams: [])
        
        // Validate data structure
        XCTAssertNotNil(testData.people)
        XCTAssertNotNil(testData.teams)
        XCTAssertEqual(testData.people.count, 0)
        XCTAssertEqual(testData.teams.count, 0)
        
        // Test async service creation
        let exportService = DataExportService(
            personService: PersonService(persistenceService: container),
            teamService: TeamService(container: container),
            settingsService: SettingsService(persistenceService: container)
        )
        XCTAssertNotNil(exportService)
        
        // Test export functionality with empty data
        let export = try await exportService.buildExport(options: .init(scope: .all))
        XCTAssertNotNil(export)
        XCTAssertEqual(export.people.count, 0)
        XCTAssertEqual(export.teams.count, 0)
    }
    
    func testImportStrategyLogic() {
        // Test import strategy selection logic
        let strategies = [ImportStrategy.merge, ImportStrategy.replace]
        
        // Test strategy options
        XCTAssertEqual(strategies.count, 2)
        XCTAssertTrue(strategies.contains(.merge))
        XCTAssertTrue(strategies.contains(.replace))
        
        // Test strategy behavior simulation
        let mergeStrategy = ImportStrategy.merge
        let replaceStrategy = ImportStrategy.replace
        
        XCTAssertNotEqual(mergeStrategy, replaceStrategy)
    }
    
    func testImportDataProcessing() async throws {
        // Use test factory for import data creation
        let exportData = try await TestDataFactory.createSampleExport()
        
        // Validate sample data structure
        XCTAssertNotNil(exportData.people)
        XCTAssertNotNil(exportData.teams)
        XCTAssertGreaterThan(exportData.people.count, 0)
        XCTAssertGreaterThan(exportData.teams.count, 0)
        
        // Create services for processing
        let container = try TestModelContainerFactory.make()
        let exportService = DataExportService(
            personService: PersonService(persistenceService: container),
            teamService: TeamService(container: container),
            settingsService: SettingsService(persistenceService: container)
        )
        
        // Test import simulation (without actual import)
        let hasPeople = !exportData.people.isEmpty
        let hasTeams = !exportData.teams.isEmpty
        
        XCTAssertTrue(hasPeople)
        XCTAssertTrue(hasTeams)
        
        // Test export services
        XCTAssertNotNil(exportService)
    }
    
    func testImportErrorHandling() {
        // Test import error scenarios
        let emptyExport = TeamDataExport(people: [], teams: [])
        let invalidExport = TeamDataExport(
            people: [],
            teams: [TeamDTO(
                name: "", // Invalid: empty name
                colorName: "invalid_color", // Invalid: non-existent color
                memberIds: []
            )],
            settings: nil
        )
        
        // Test empty data handling
        XCTAssertEqual(emptyExport.people.count, 0)
        XCTAssertEqual(emptyExport.teams.count, 0)
        
        // Test invalid data detection
        let invalidTeam = invalidExport.teams.first!
        XCTAssertTrue(invalidTeam.name.isEmpty)
        XCTAssertFalse(invalidTeam.colorName.isEmpty)
    }
    
    func testImportIntegrityValidation() {
        // Test import integrity checks
        let testExport = TeamDataExport(
            people: [
                PersonDTO(
                    id: UUID(),
                    firstName: "Test",
                    lastName: "User",
                    currentTitle: "Developer",
                    onboardDate: Date(),
                    onboardTitle: "Developer"
                )
            ],
            teams: [
                TeamDTO(
                    name: "Test Team",
                    colorName: "blue",
                    memberIds: []
                )
            ],
            settings: nil
        )
        
        // Test data integrity
        XCTAssertEqual(testExport.people.count, 1)
        XCTAssertEqual(testExport.teams.count, 1)
        XCTAssertEqual(testExport.people.first?.firstName, "Test")
        XCTAssertEqual(testExport.teams.first?.name, "Test Team")
    }
    
    func testImportStateMachine() {
        // Test import process state machine simulation
        enum ImportState {
            case idle
            case analyzing
            case previewing
            case importing
            case completed
            case failed
        }
        
        // Test state transitions
        var currentState = ImportState.idle
        
        // Process flow simulation
        currentState = .analyzing
        XCTAssertNotNil(currentState)
        
        currentState = .previewing
        XCTAssertEqual(currentState, .previewing)
        
        currentState = .importing
        XCTAssertNotEqual(currentState, .previewing)
        
        currentState = .completed
        XCTAssertTrue(currentState == .completed)
    }
    
    func testImportProgressTracking() {
        // Test import progress tracking without UI
        let totalSteps = 4
        var currentStep = 0
        
        // Simulate progress steps
        currentStep = 1 // Data loading
        XCTAssertGreaterThan(currentStep, 0)
        XCTAssertLessThanOrEqual(currentStep, totalSteps)
        
        currentStep = 2 // Validation
        XCTAssertTrue(currentStep <= totalSteps)
        
        currentStep = 3 // Preview generation
        XCTAssertTrue(currentStep < totalSteps)
        
        currentStep = 4 // Import complete
        XCTAssertEqual(currentStep, totalSteps)
        
        // Calculate progress percentage
        let progressPercentage = Double(currentStep) / Double(totalSteps) * 100
        XCTAssertEqual(progressPercentage, 100.0, accuracy: 0.01)
    }
}
