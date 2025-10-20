import Testing
import SwiftUI
@testable import KnowYourTeam
import KnowYourCore

struct AddTeamShortcutSheetTests {
    
    @Test func testTeamCreationWithColor() {
        // Test that a team can be created with a selected color
        let teamName = "Test Team"
        let selectedColor = TeamColor.green
        
        let team = Team(name: teamName, color: selectedColor, memberIds: Set())
        
        #expect(team.name == teamName)
        #expect(team.color == selectedColor)
    }
    
    @Test func testTeamColorEnum() {
        // Test that all team colors are available
        #expect(TeamColor.allCases.count == 10) // Based on the enum definition
        
        // Test a specific color
        let blueColor = TeamColor.blue
        #expect(blueColor.color == Color.blue)
        #expect(blueColor.displayName == "Blue")
    }
}