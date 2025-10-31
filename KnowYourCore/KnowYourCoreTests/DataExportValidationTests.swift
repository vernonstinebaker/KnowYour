import Testing
import KnowYourCore

/// Unit tests for data export validation logic
/// Moved from UI tests to unit tests as this tests data structures, not UI
@Suite(.serialized)
struct DataExportValidationTests {
    
    @Test func testShareExportDataStructure() {
        // Test export data structure without UI
        let exportData = TeamDataExport(
            people: [],
            teams: []
        )
        
        #expect(exportData != nil)
        #expect(exportData.people.count == 0)
        #expect(exportData.teams.count == 0)
    }
}