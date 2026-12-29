import Foundation
@testable import KnowYourCore
import SwiftData
import Testing

@MainActor
struct PersonEditSessionActivitiesTests {
    private func makePersonWithActivities() -> Person {
        let p = Person(
            firstName: "Alice",
            lastName: "Jones",
            currentTitle: "Engineer",
            onboardDate: Date(timeIntervalSince1970: 1000),
            onboardTitle: "Engineer"
        )
        // Seed two activities
        p.activities.append(Activity(
            startDate: Date(timeIntervalSince1970: 2000),
            endDate: Date(timeIntervalSince1970: 3000),
            notes: "Project Alpha"
        ))
        p.activities.append(Activity(
            startDate: Date(timeIntervalSince1970: 4000),
            endDate: nil,
            notes: "Long Running Initiative"
        ))
        return p
    }

    @Test func draftInitializationCopiesActivitiesChronologically() {
        let person = makePersonWithActivities()
        let session = PersonEditSession(person: person)
        #expect(session.activityDrafts.count == person.activities.count)
        // Drafts should be sorted by start date ascending
        #expect(session.activityDrafts.map(\.startDate) == person.activities.sorted { $0.startDate < $1.startDate }
            .map(\.startDate))
        #expect(!session.isDirty(comparedTo: person))
    }

    @Test func dirtyWhenAddingActivity() {
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        session.activityDrafts.append(.init(startDate: Date(), endDate: nil, notes: "New Activity", isNew: true))
        #expect(session.isDirty(comparedTo: person))
    }

    @Test func dirtyWhenDeletingActivity() throws {
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        try #require(!session.activityDrafts.isEmpty)
        session.activityDrafts[0].isDeleted = true
        #expect(session.isDirty(comparedTo: person))
    }

    @Test func dirtyWhenModifyingActivityNotes() throws {
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        try #require(!session.activityDrafts.isEmpty)
        session.activityDrafts[0].notes = "Updated Notes"
        #expect(session.isDirty(comparedTo: person))
    }

    @Test func dirtyWhenModifyingActivityTime() throws {
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        try #require(!session.activityDrafts.isEmpty)
        // Shift start time by one hour for existing activity
        session.activityDrafts[0].startDate = session.activityDrafts[0].startDate.addingTimeInterval(3600)
        #expect(session.isDirty(comparedTo: person))
    }

    @Test func validationCatchesDateInversion() {
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        let start = Date()
        let end = start.addingTimeInterval(-100) // end before start
        session.activityDrafts.append(.init(startDate: start, endDate: end, notes: "Bad Dates", isNew: true))
        let issues = session.validate()
        #expect(issues.contains { if case .activityDateInversion = $0 { true } else { false } })
    }

    @Test func notDirtyAfterReorderingActivities() {
        // Reordering should not mark dirty because canonicalization ignores ordering.
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        session.activityDrafts.reverse()
        #expect(!session.isDirty(comparedTo: person))
    }

    @Test func disablingTimeDoesNotMarkDirty() throws {
        let person = makePersonWithActivities()
        var session = PersonEditSession(person: person)
        try #require(!session.activityDrafts.isEmpty)
        // Ensure original has time components (seed data uses non-midnight epoch seconds)
        let originalDirty = session.isDirty(comparedTo: person)
        #expect(!originalDirty)
        session.activityDrafts[0].disableTimeComponents()
        // Removing time (normalizing to midnight) should NOT mark dirty
        #expect(!session.isDirty(comparedTo: person))
    }

    @Test func enablingTimeMarksDirtyForMidnightActivity() throws {
        // Create a person whose activity starts at midnight (no time components) then enable time
        let cal = Calendar.current
        let day = cal.startOfDay(for: Date(timeIntervalSince1970: 10000))
        let p = Person(
            firstName: "Mid",
            lastName: "Night",
            currentTitle: "Title",
            onboardDate: day,
            onboardTitle: "Title"
        )
        p.activities.append(Activity(startDate: day, endDate: nil, notes: "No Time Initially"))
        var session = PersonEditSession(person: p)
        try #require(!session.activityDrafts.isEmpty)
        #expect(!session.activityDrafts[0].includesTime)
        #expect(!session.isDirty(comparedTo: p))
        session.activityDrafts[0].enableTimeComponents(reference: Date(timeIntervalSince1970: 20000))
        #expect(session.activityDrafts[0].includesTime)
        #expect(session.isDirty(comparedTo: p))
    }

    @Test func enableThenDisableTimeReturnsToNotDirty() throws {
        let cal = Calendar.current
        let day = cal.startOfDay(for: Date())
        let p = Person(
            firstName: "Cycle",
            lastName: "Toggle",
            currentTitle: "Engineer",
            onboardDate: day,
            onboardTitle: "Engineer"
        )
        p.activities.append(Activity(startDate: day, endDate: nil, notes: "Cycle"))
        var session = PersonEditSession(person: p)
        try #require(!session.activityDrafts.isEmpty)
        #expect(!session.isDirty(comparedTo: p))
        session.activityDrafts[0].enableTimeComponents(reference: Date(timeIntervalSince1970: 30000))
        #expect(session.isDirty(comparedTo: p))
        session.activityDrafts[0].disableTimeComponents()
        // After disabling (normalizing) we should be back to not dirty
        #expect(!session.isDirty(comparedTo: p))
    }

    @Test func activityTimeTogglePersists() async throws {
        // Verify enabling time marks dirty, save persists (with time), disabling time then saving removes time without
        // marking dirty relative to new model
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let service = PersonService(persistenceService: persistence)
        let cal = Calendar.current
        let day = cal.startOfDay(for: Date(timeIntervalSince1970: 50000))
        let person = Person(
            firstName: "Persist",
            lastName: "Time",
            currentTitle: "Engineer",
            onboardDate: day,
            onboardTitle: "Engineer"
        )
        person.activities.append(Activity(startDate: day, endDate: nil, notes: "Baseline"))
        try await service.savePerson(person)
        var session = PersonEditSession(person: person)
        try #require(!session.activityDrafts.isEmpty)
        #expect(!session.activityDrafts[0].includesTime)
        session.activityDrafts[0].enableTimeComponents(reference: Date(timeIntervalSince1970: 60000))
        #expect(session.activityDrafts[0].includesTime)
        #expect(session.isDirty(comparedTo: person))
        try await service.updatePerson(from: session)
        let updated = try #require(try await service.getPerson(withId: person.id))
        // Updated model should now have time components (hour/minute maybe non-zero)
        let comps = try cal.dateComponents(
            [.hour, .minute, .second],
            from: #require(updated.activities.first?.startDate)
        )
        #expect((comps.hour ?? 0) != 0 || (comps.minute ?? 0) != 0 || (comps.second ?? 0) != 0)
        // New session should be clean
        var session2 = PersonEditSession(person: updated)
        #expect(!session2.isDirty(comparedTo: updated))
        // Disable time; should not mark dirty after normalization because comparison strips time
        session2.activityDrafts[0].disableTimeComponents()
        #expect(!session2.isDirty(comparedTo: updated))
        try await service.updatePerson(from: session2)
        let updated2 = try #require(try await service.getPerson(withId: person.id))
        let comps2 = try cal.dateComponents(
            [.hour, .minute, .second],
            from: #require(updated2.activities.first?.startDate)
        )
        #expect((comps2.hour ?? 0) == 0 && (comps2.minute ?? 0) == 0 && (comps2.second ?? 0) == 0)
    }
}
