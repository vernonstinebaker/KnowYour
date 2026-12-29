import Foundation
@testable import KnowYourCore
import Testing

@MainActor
struct PersonEditSessionDraftsApplyTests {
    @Test func validationFailsForEmptyNamesAndDateInversions() {
        let basePerson = Person(
            firstName: "Jane", lastName: "Doe", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer"
        )
        var session = PersonEditSession(person: basePerson)
        // Add invalid relationship (empty name)
        session.relationshipDrafts.append(.init(type: .spouse, name: "", isNew: true))
        // Add invalid interest
        session.interestDrafts.append(.init(name: " ", isNew: true))
        // Add employment with inverted dates
        let start = Date()
        let end = start.addingTimeInterval(-3600)
        session.employmentDrafts.append(.init(
            companyName: "Acme",
            startDate: start,
            endDate: end,
            isCurrent: true,
            isNew: true
        ))
        // Add role with empty title and inverted dates
        let roleStart = Date()
        let roleEnd = roleStart.addingTimeInterval(-10)
        session.employmentDrafts[0].roles.append(.init(title: "", startDate: roleStart, endDate: roleEnd, isNew: true))
        let issues = session.validate()
        #expect(issues.contains { if case .relationshipEmptyName = $0 { true } else { false } })
        #expect(issues.contains { if case .interestEmptyName = $0 { true } else { false } })
        #expect(issues.contains { if case .employmentCompanyDateInversion = $0 { true } else { false } })
        #expect(issues.contains { if case .employmentRoleEmptyTitle = $0 { true } else { false } })
        #expect(issues.contains { if case .employmentRoleDateInversion = $0 { true } else { false } })
    }

    @Test func validationDetectsMultipleCurrentCompanies() {
        let basePerson = Person(
            firstName: "Jane", lastName: "Doe", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer"
        )
        var session = PersonEditSession(person: basePerson)
        let now = Date()
        session.employmentDrafts.append(.init(
            companyName: "CompanyA",
            startDate: now.addingTimeInterval(-10000),
            isCurrent: true,
            isNew: true
        ))
        session.employmentDrafts.append(.init(
            companyName: "CompanyB",
            startDate: now.addingTimeInterval(-20000),
            isCurrent: true,
            isNew: true
        ))
        let issues = session.validate()
        #expect(issues.contains { if case .multipleCurrentCompanies = $0 { true } else { false } })
    }

    @Test func applyAddsAndUpdatesAndDeletesEntities() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let service = PersonService(persistenceService: persistence)
        let base = Person(
            firstName: "Ann",
            lastName: "Lee",
            currentTitle: "Dev",
            onboardDate: Date(),
            onboardTitle: "Dev"
        )
        try await service.savePerson(base)
        var session = PersonEditSession(person: base)
        // Add relationship & interest & company & activity
        let activityStart = Date().addingTimeInterval(-1000)
        session.activityDrafts.append(.init(startDate: activityStart, endDate: nil, notes: "Kickoff", isNew: true))
        session.relationshipDrafts.append(.init(type: .son, name: "Kid", isNew: true))
        session.interestDrafts.append(.init(name: "Cycling", detail: "Road", isNew: true))
        let companyStart = Date().addingTimeInterval(-5000)
        session.employmentDrafts.append(.init(
            companyName: "StartCo",
            startDate: companyStart,
            isCurrent: true,
            roles: [.init(title: "Junior Dev", startDate: companyStart, isNew: true)],
            isNew: true
        ))
        try await service.updatePerson(from: session)
        let fetched = try #require(try await service.getPerson(withId: base.id))
        #expect(fetched.relationships.count == 1)
        #expect(fetched.relationships.first?.name == "Kid")
        #expect(fetched.interests.count == 1)
        #expect(fetched.interests.first?.name == "Cycling")
        #expect(fetched.employmentHistory.count == 1)
        #expect(fetched.employmentHistory.first?.roles.count == 1)
        #expect(fetched.activities.count == 1)
        #expect(fetched.activities.first?.notes == "Kickoff")
        // Modify
        session = PersonEditSession(person: fetched)
        session.relationshipDrafts[0].name = "Child Updated"
        session.interestDrafts[0].detail = "MTB"
        session.employmentDrafts[0].roles[0].title = "Senior Dev"
        session.activityDrafts[0].notes = "Kickoff Updated"
        try await service.updatePerson(from: session)
        let fetched2 = try #require(try await service.getPerson(withId: base.id))
        #expect(fetched2.relationships.first?.name == "Child Updated")
        #expect(fetched2.interests.first?.detail == "MTB")
        #expect(fetched2.employmentHistory.first?.roles.first?.title == "Senior Dev")
        #expect(fetched2.activities.first?.notes == "Kickoff Updated")
        // Delete
        session = PersonEditSession(person: fetched2)
        session.relationshipDrafts[0].isDeleted = true
        session.interestDrafts[0].isDeleted = true
        session.employmentDrafts[0].isDeleted = true
        session.activityDrafts[0].isDeleted = true
        try await service.updatePerson(from: session)
        let fetched3 = try #require(try await service.getPerson(withId: base.id))
        #expect(fetched3.relationships.isEmpty)
        #expect(fetched3.interests.isEmpty)
        #expect(fetched3.employmentHistory.isEmpty)
        #expect(fetched3.activities.isEmpty)
    }
}
