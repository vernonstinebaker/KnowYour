import XCTest
import KnowYourCore

@MainActor
class ShareExportViewSnapshotTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testShareExportDataStructure() async throws {
        // Test export data structure without UI
        let exportData = TeamDataExport(
            people: [],
            teams: []
        )
        
        XCTAssertNotNil(exportData)
        XCTAssertEqual(exportData.people.count, 0)
        XCTAssertEqual(exportData.teams.count, 0)
    }
}
