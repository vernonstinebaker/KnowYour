import XCTest
import SwiftUI
@testable import KnowYourTeam
import KnowYourCore

final class AddTeamShortcutSheetTests: XCTestCase {
    
    func testTeamCreationWithColor() {
        // Test that a team can be created with a selected color
        let teamName = "Test Team"
        let selectedColor = TeamColor.green
        
        let team = Team(name: teamName, color: selectedColor)
        
        XCTAssertEqual(team.name, teamName)
        XCTAssertEqual(team.color, selectedColor)
    }
    
    func testTeamColorEnum() {
        // Test that all team colors are available
        XCTAssertEqual(TeamColor.allCases.count, 12) // Based on the enum definition
        
        // Test a specific color
        let blueColor = TeamColor.blue
        XCTAssertEqual(blueColor.color, Color.blue)
        XCTAssertEqual(blueColor.displayName, "Blue")
    }
}