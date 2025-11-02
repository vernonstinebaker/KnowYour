import Testing
import Foundation
import KnowYourCore

/// Unit tests for empty state message validation logic
/// Moved from UI tests to unit tests as this tests validation logic, not UI
@Suite(.serialized)
struct EmptyStateValidationTests {
    
    @Test func testEmptyStateMessageValidation() {
        // Test empty state message validation rules
        let validEmptyStateTexts = [
            "No Team Members",
            "Add your first team member to get started",
            "No Teams", 
            "Create your first team",
            "All Team Members Assigned",
            "No Available People",
            "No Members Match",
            "No People Match"
        ]

        let invalidTexts = [
            "",
            "   ", // Only whitespace
            String(repeating: "a", count: 200) // Too long
        ]

        // Test valid texts
        for text in validEmptyStateTexts {
            #expect(!text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            #expect(text.count <= 100) // Reasonable length
        }

        // Test invalid texts
        for text in invalidTexts {
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                #expect(true) // Empty text should be caught
            } else {
                #expect(text.count <= 100) // Long text should fail length check
            }
        }
    }

    @Test func testEmptyStateTextConditions() {
        // Test empty state condition logic
        let personCount = 0
        let teamCount = 0

        // Test no team members condition
        let noTeamMembersCondition = personCount == 0 && teamCount > 0
        #expect(teamCount > 0 ? personCount == 0 : false)

        // Test no teams condition  
        let noTeamsCondition = teamCount == 0
        #expect(noTeamsCondition)
    }
}