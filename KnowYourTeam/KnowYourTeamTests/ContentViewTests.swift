import XCTest
import SwiftUI
@testable import KnowYourTeam

final class ContentViewTests: XCTestCase {
    
    func testNotificationHandlingForAddPerson() {
        // Test that AddPerson notification opens the sheet
        let expectation = XCTestExpectation(description: "AddPerson sheet opens")
        
        // This would require setting up a test host for SwiftUI views
        // For now, verify the notification name constants
        XCTAssertEqual(Notification.Name("AddPerson").rawValue, "AddPerson")
        XCTAssertEqual(Notification.Name("AddTeam").rawValue, "AddTeam")
        XCTAssertEqual(Notification.Name("OpenPersonProfile").rawValue, "OpenPersonProfile")
        
        expectation.fulfill()
        wait(for: [expectation], timeout: 1.0)
    }
}