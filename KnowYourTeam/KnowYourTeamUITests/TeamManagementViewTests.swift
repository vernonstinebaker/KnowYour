import XCTest
import Combine
import KnowYourCore

class TeamManagementViewTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // Note: TeamManagementView tests focus on basic UI testing.
    // UI layout and interaction testing is handled by TeamManagementViewSnapshotTests.swift
    // which provides comprehensive visual regression testing.
    
    func testTeamManagementUIAccessibility() throws {
        app.launch()
        
        // Wait for app to load
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        
        // Basic smoke test
        XCTAssertTrue(app.windows.firstMatch.exists)
    }
}
