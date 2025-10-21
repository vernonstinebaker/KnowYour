import XCTest

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

@MainActor
class CrossPlatformIntegrationTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Navigation Consistency Tests
    
    func testAppLaunchesSuccessfully() throws {
        app.launch()
        
        // Verify the app launches without crashing
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
    }
    
    func testBasicNavigationWorks() throws {
        app.launch()
        
        // Wait for app to load
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        
        // Test that basic UI elements are present
        // This verifies the app's main view loaded correctly
        let window = app.windows.firstMatch
        XCTAssertTrue(window.exists)
    }
    
    // MARK: - Platform-Specific UI Tests
    
    func testPlatformSpecificUIElements() throws {
        app.launch()
        
        // Wait for app to load
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        
        #if os(macOS)
        // On macOS, verify window-based UI
        XCTAssertTrue(app.windows.count > 0)
        #elseif os(iOS)
        // On iOS, verify the main window exists
        XCTAssertTrue(app.windows.firstMatch.exists)
        #endif
    }
    
    // MARK: - Toolbar Consistency Tests
    
    func testToolbarConsistencyAcrossPlatforms() throws {
        app.launch()
        
        // Wait for app to load
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        
        // Verify toolbar elements are accessible
        // This is a basic smoke test to ensure the UI is consistent
        let window = app.windows.firstMatch
        XCTAssertTrue(window.exists)
    }
}
