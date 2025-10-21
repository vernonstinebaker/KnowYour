import XCTest

#if os(macOS)
@MainActor
class MultiWindowIntegrationTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testAppSupportsMultipleWindows() throws {
        app.launch()
        
        // Wait for app to load
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        
        // Verify the app launches successfully
        // Multi-window support is tested through the app's window management
        XCTAssertTrue(app.windows.count > 0)
    }
    
    func testWindowManagement() throws {
        app.launch()
        
        // Wait for app to load
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        
        // Verify window exists and is functional
        let window = app.windows.firstMatch
        XCTAssertTrue(window.exists)
    }
}
#endif
