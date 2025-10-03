import Testing
import Foundation
@testable import KnowYourCore

@MainActor
@Suite struct PersonEditSessionActivitiesTests {
    private func makePersonWithActivities() -> Person {
        let p = Person(firstName: "Alice", lastName: "Jones", currentTitle: "Engineer", onboardDate: Date(timeIntervalSince1970: 1000), onboardTitle: "Engineer")
        // Seed two activities
        p.activities.append(Activity(startDate: Date(timeIntervalSince1970: 2000), endDate: Date(timeIntervalSince1970: 3000), notes: "Project Alpha"))
        p.activities.append(Activity(startDate: Date(timeIntervalSince1970: 4000), endDate: nil, notes: "Long Running Initiative"))
        return p
    }

    @Test func testDraftInitializationCopiesActivities() async throws {
        let person = makePersonWithActivities()
        let session = PersonEditSession(person: person)
        #expect(session.activityDrafts.count == person.activities.count)
        #expect(!session.isDirty(comparedTo: person))
    }

    @Test func testDirtyWhenAddingActivity() async throws {
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        session.activityDrafts.append(.init(startDate: Date(), endDate: nil, notes: "New Activity", isNew: true))
        #expect(session.isDirty(comparedTo: person))
    }

    @Test func testDirtyWhenDeletingActivity() async throws {
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        try #require(!session.activityDrafts.isEmpty)
        session.activityDrafts[0].isDeleted = true
        #expect(session.isDirty(comparedTo: person))
    }

    @Test func testDirtyWhenModifyingActivityNotes() async throws {
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        try #require(!session.activityDrafts.isEmpty)
        session.activityDrafts[0].notes = "Updated Notes"
        #expect(session.isDirty(comparedTo: person))
    }

    @Test func testValidationCatchesDateInversion() async throws {
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        let start = Date()
        let end = start.addingTimeInterval(-100) // end before start
        session.activityDrafts.append(.init(startDate: start, endDate: end, notes: "Bad Dates", isNew: true))
        let issues = session.validate()
        #expect(issues.contains { if case .activityDateInversion = $0 { return true } else { return false } })
    }

    @Test func testNotDirtyAfterReorderingActivities() async throws {
        // Reordering should not mark dirty because canonicalization ignores ordering.
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        session.activityDrafts.reverse()
        #expect(!session.isDirty(comparedTo: person))
    }
}
