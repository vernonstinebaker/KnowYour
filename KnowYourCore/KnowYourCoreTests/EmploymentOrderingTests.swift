import Foundation
@testable import KnowYourCore
import Testing

struct EmploymentOrderingTests {
    @Test func orderedEmploymentHistoryCurrentFirstThenByEndDateDescending() throws {
        let now = Date()
        let earlier = try #require(Calendar.current.date(byAdding: .month, value: -6, to: now))
        let earlier2 = try #require(Calendar.current.date(byAdding: .month, value: -12, to: now))
        let endRecent = try #require(Calendar.current.date(byAdding: .day, value: -10, to: now))
        let endOlder = try #require(Calendar.current.date(byAdding: .month, value: -2, to: now))

        // Non-current companies (with end dates)
        let pastRecent = EmploymentCompany(
            companyName: "PastRecent",
            startDate: earlier2,
            endDate: endRecent,
            isCurrent: false
        )
        let pastOlder = EmploymentCompany(
            companyName: "PastOlder",
            startDate: earlier2,
            endDate: endOlder,
            isCurrent: false
        )

        // Current companies (no end date)
        let currentA = EmploymentCompany(companyName: "CurrentA", startDate: earlier, isCurrent: true)
        let currentB = EmploymentCompany(companyName: "CurrentB", startDate: earlier2, isCurrent: true)

        let person = Person(
            firstName: "First",
            lastName: "Last",
            currentTitle: "Engineer",
            onboardDate: earlier2,
            onboardTitle: "Engineer",
            employmentHistory: [pastOlder, currentB, pastRecent, currentA]
        )

        let ordered = person.orderedEmploymentHistory

        // Expect current companies first; within currents, newer startDate first (earlier > earlier2)
        #expect(ordered[0].id == currentA.id)
        #expect(ordered[1].id == currentB.id)
        // Then non-current by endDate descending (more recent end date first)
        #expect(ordered[2].id == pastRecent.id)
        #expect(ordered[3].id == pastOlder.id)
    }

    @Test func orderedEmploymentHistoryTieBreakingUsesStartDateThenName() {
        let now = Date()
        // Two current companies same endDate (nil) and same startDate
        let company1 = EmploymentCompany(companyName: "Alpha", startDate: now, isCurrent: true)
        let company2 = EmploymentCompany(companyName: "Beta", startDate: now, isCurrent: true)

        let person = Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Engineer",
            onboardDate: now,
            onboardTitle: "Engineer",
            employmentHistory: [company2, company1]
        )
        let ordered = person.orderedEmploymentHistory
        // Alphabetical by name for stable ordering
        #expect(ordered[0].id == company1.id)
        #expect(ordered[1].id == company2.id)
    }
}
