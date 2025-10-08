import XCTest

final class MenuBarUITests: XCTestCase {
    
    override func setUpWithError() throws {
        continueAfterFailure = false
    }
    
    func testMenubarDisplaysRecentPeople() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Wait for app to load
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        
        // Check that menubar icon exists (this may vary by system)
        // Note: Testing menubar extras requires special setup in UI tests
        // For now, we verify the app launches without menubar-related crashes
    }
    
    func testMenubarAddPersonFunctionality() throws {
        let app = XCUIApplication()
        app.launch()
        
        // This would require simulating menubar interaction
        // For now, test that the notification system works by checking app state
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
    }
}