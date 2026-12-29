import Foundation
@testable import KnowYourCore
@testable import KnowYourTeam
import Testing

@MainActor
struct TenureFormattingTests {
    /// Helper to build a person with specific dates & employment
    private func makePerson(
        onboardOffsetDays: Int,
        employment: [(startOffset: Int, endOffset: Int?, isCurrent: Bool)]
    ) -> Person {
        let now = Date()
        let onboardDate = Calendar.current
            .date(byAdding: .day, value: onboardOffsetDays, to: now)! // offset relative to now
        let p = Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Engineer",
            onboardDate: onboardDate,
            onboardTitle: "Engineer"
        )
        for entry in employment {
            let start = Calendar.current.date(byAdding: .day, value: entry.startOffset, to: now)!
            let end: Date? = entry.endOffset.flatMap { Calendar.current.date(byAdding: .day, value: $0, to: now)! }
            let company = EmploymentCompany(
                companyName: "Company\(entry.startOffset)",
                startDate: start,
                endDate: end,
                isCurrent: entry.isCurrent,
                person: p
            )
            p.employmentHistory.append(company)
        }
        return p
    }

    @Test func topLevelPrefersCurrentCompanyStart() throws {
        // Current company started 300 days ago, onboard date 400 days ago. Should choose current company (newer) per
        // selection order.
        let person = makePerson(onboardOffsetDays: -400, employment: [(-300, nil, true)])
        let now = Date()
        let display = PersonProfileView.TenureFormatter.topLevelTenure(for: person, now: now)
        let components = try Calendar.current.dateComponents(
            [.month],
            from: #require(Calendar.current.date(byAdding: .day, value: -300, to: now)),
            to: now
        )
        #expect(try display.years == (#require(components.month) / 12))
    }

    @Test func fallbackToOnboardDateWhenNoCurrentCompany() throws {
        let person = makePerson(onboardOffsetDays: -200, employment: [(
            -150,
            -50,
            false
        )]) // ended company, onboard earlier
        let now = Date()
        let display = PersonProfileView.TenureFormatter.topLevelTenure(for: person, now: now)
        // Should use onboard (-200d) not earliest employment (-150d)
        let months = try Calendar.current.dateComponents(
            [.month],
            from: #require(Calendar.current.date(byAdding: .day, value: -200, to: now)),
            to: now
        ).month!
        #expect(display.years * 12 + display.months == months)
    }

    @Test func currentCompanyPreferredWhenOnboardFuture() throws {
        // Onboard future (+10), current company started -40 days (future onboard ignored, use current company start)
        let person = makePerson(onboardOffsetDays: 10, employment: [(-40, nil, true)])
        let now = Date()
        let display = PersonProfileView.TenureFormatter.topLevelTenure(for: person, now: now)
        let months = try Calendar.current.dateComponents(
            [.month],
            from: #require(Calendar.current.date(byAdding: .day, value: -40, to: now)),
            to: now
        ).month!
        #expect(display.years * 12 + display.months == months)
    }

    @Test func futureAllFallbacksUseNow() {
        // All dates future
        let person = makePerson(onboardOffsetDays: 5, employment: [(10, nil, true)])
        let now = Date()
        let display = PersonProfileView.TenureFormatter.topLevelTenure(for: person, now: now)
        #expect(display.years == 0)
        #expect(display.months == 0)
        #expect(display.isLessThanOneMonth)
    }

    @Test func lessThanOneMonthDetection() {
        // Started 10 days ago
        let person = makePerson(onboardOffsetDays: -10, employment: [])
        let now = Date()
        let display = PersonProfileView.TenureFormatter.topLevelTenure(for: person, now: now)
        #expect(display.years == 0)
        #expect(display.months == 0)
        #expect(display.isLessThanOneMonth)
    }

    @Test func exactlyOneYearDisplaysYear() throws {
        // 365 days ~ 12 months; approximate because month components vary; create 12 months via dateComponents
        let now = Date()
        var comps = DateComponents()
        comps.year = -1
        let start = try #require(Calendar.current.date(byAdding: comps, to: now))
        let person = Person(
            firstName: "Year",
            lastName: "Case",
            currentTitle: "Engineer",
            onboardDate: start,
            onboardTitle: "Engineer"
        )
        let display = PersonProfileView.TenureFormatter.topLevelTenure(for: person, now: now)
        #expect(display.years >= 1) // Accept >=1 due to calendar variability
    }

    @Test func companyTenureEndedCompany() throws {
        let now = Date()
        let start = try #require(Calendar.current.date(byAdding: .month, value: -14, to: now))
        let end = try #require(Calendar.current.date(byAdding: .month, value: -2, to: now))
        let person = Person(
            firstName: "Comp",
            lastName: "Ended",
            currentTitle: "Engineer",
            onboardDate: start,
            onboardTitle: "Engineer"
        )
        let company = EmploymentCompany(
            companyName: "PastCo",
            startDate: start,
            endDate: end,
            isCurrent: false,
            person: person
        )
        person.employmentHistory.append(company)
        let display = PersonProfileView.TenureFormatter.companyTenure(company, now: now)
        // Expect total months around 12 (14 - 2)
        let totalMonths = display.years * 12 + display.months
        #expect(totalMonths >= 11 && totalMonths <= 13)
    }

    @Test func topLevelMatchesCompanyTenureForCurrentCompany() throws {
        // Parity: top-level tenure should match current company tenure exactly
        let now = Date()
        let start = try #require(Calendar.current.date(byAdding: .day, value: -280, to: now))
        let onboard = try #require(Calendar.current.date(byAdding: .day, value: -400, to: now))
        let person = Person(
            firstName: "Parity",
            lastName: "Check",
            currentTitle: "Engineer",
            onboardDate: onboard,
            onboardTitle: "Engineer"
        )
        let company = EmploymentCompany(
            companyName: "CurrentCo",
            startDate: start,
            endDate: nil,
            isCurrent: true,
            person: person
        )
        person.employmentHistory.append(company)
        let top = PersonProfileView.TenureFormatter.topLevelTenure(for: person, now: now)
        let comp = PersonProfileView.TenureFormatter.companyTenure(company, now: now)
        #expect(top.years == comp.years && top.months == comp.months)
    }

    @Test func draftAwarePrefersCurrentEmploymentDraftOverOnboard() throws {
        // Person has no current company; session adds one with later start than onboard; top-level should use draft
        // start
        let now = Date()
        let onboard = try #require(Calendar.current.date(byAdding: .day, value: -200, to: now))
        let person = Person(
            firstName: "Draft",
            lastName: "Aware",
            currentTitle: "Engineer",
            onboardDate: onboard,
            onboardTitle: "Engineer"
        )
        let session = PersonEditSession(person: person)
        var mutable = session
        let draftStart = try #require(Calendar.current.date(byAdding: .day, value: -50, to: now))
        let draftCompany = PersonEditSession.EmploymentCompanyDraft(
            companyName: "SessionCo",
            startDate: draftStart,
            isCurrent: true,
            isNew: true
        )
        mutable.employmentDrafts.append(draftCompany)
        let top = PersonProfileView.TenureFormatter.topLevelTenure(for: person, session: mutable, now: now)
        // Expect months since -50 days, which should be smaller than onboard-derived months
        let onboardMonths = try #require(Calendar.current.dateComponents([.month], from: onboard, to: now).month)
        let draftMonths = try #require(Calendar.current.dateComponents([.month], from: draftStart, to: now).month)
        #expect(top.years * 12 + top.months == draftMonths)
        #expect(draftMonths < onboardMonths)
    }

    @Test func draftAwareFutureCurrentCompanyFallsBackSafely() throws {
        // Draft introduces a future current company; should fall back to onboard if onboard <= now else now
        let now = Date()
        let onboard = try #require(Calendar.current.date(byAdding: .day, value: -120, to: now)) // valid past onboard
        let person = Person(
            firstName: "Future",
            lastName: "Draft",
            currentTitle: "Engineer",
            onboardDate: onboard,
            onboardTitle: "Engineer"
        )
        let session = PersonEditSession(person: person)
        var mutable = session
        let futureStart = try #require(Calendar.current.date(byAdding: .day, value: 30, to: now)) // future
        let futureDraft = PersonEditSession.EmploymentCompanyDraft(
            companyName: "FutureCo",
            startDate: futureStart,
            isCurrent: true,
            isNew: true
        )
        mutable.employmentDrafts.append(futureDraft)
        let top = PersonProfileView.TenureFormatter.topLevelTenure(for: person, session: mutable, now: now)
        // Should use onboard date (fallback) since draft start is future
        let onboardMonths = try #require(Calendar.current.dateComponents([.month], from: onboard, to: now).month)
        #expect(top.years * 12 + top.months == onboardMonths)
    }
}
