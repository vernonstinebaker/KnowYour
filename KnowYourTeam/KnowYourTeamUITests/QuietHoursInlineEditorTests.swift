import XCTest
import KnowYourCore

@MainActor
class QuietHoursInlineEditorTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testQuietHoursUIAccessibility() throws {
        app.launch()
        
        // Wait for app to load
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        
        // This is a basic smoke test to ensure the app launches
        // Actual quiet hours UI testing would require navigating to settings
        XCTAssertTrue(app.windows.firstMatch.exists)
    }
}
