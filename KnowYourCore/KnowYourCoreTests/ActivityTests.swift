import Foundation
@testable import KnowYourCore
import Testing

struct ActivityTests {
    @Test func activityInitialization() {
        let startDate = Date()
        let endDate = startDate.addingTimeInterval(3600)
        let notes = "This is a test activity."
        let activity = Activity(startDate: startDate, endDate: endDate, notes: notes)

        #expect(activity.startDate == startDate)
        #expect(activity.endDate == endDate)
        #expect(activity.notes == notes)
        #expect(activity.person == nil)
    }

    @Test func activityEncodingAndDecoding() throws {
        let startDate = Date()
        let activity = Activity(startDate: startDate, notes: "Test")

        let data = try JSONEncoder().encode(activity)
        let decodedActivity = try JSONDecoder().decode(Activity.self, from: data)

        #expect(activity.id == decodedActivity.id)
        #expect(activity.notes == decodedActivity.notes)
    }
}
