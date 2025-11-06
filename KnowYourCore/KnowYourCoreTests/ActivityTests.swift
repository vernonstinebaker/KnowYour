
import XCTest
@testable import KnowYourCore

final class ActivityTests: XCTestCase {

    func testActivityInitialization() {
        let startDate = Date()
        let endDate = startDate.addingTimeInterval(3600)
        let notes = "This is a test activity."
        let activity = Activity(startDate: startDate, endDate: endDate, notes: notes)

        XCTAssertNotNil(activity.id)
        XCTAssertEqual(activity.startDate, startDate)
        XCTAssertEqual(activity.endDate, endDate)
        XCTAssertEqual(activity.notes, notes)
        XCTAssertNil(activity.person)
    }

    func testActivityEncodingAndDecoding() throws {
        let startDate = Date()
        let activity = Activity(startDate: startDate, notes: "Test")
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(activity)
        
        let decoder = JSONDecoder()
        let decodedActivity = try decoder.decode(Activity.self, from: data)
        
        XCTAssertEqual(activity.id, decodedActivity.id)
        XCTAssertEqual(activity.notes, decodedActivity.notes)
    }
}
