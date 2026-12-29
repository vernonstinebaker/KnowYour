import Foundation
@testable import KnowYourCore
import Testing

struct TeamMembershipTests {
    // MARK: - TeamMembership Model Tests

    @Test func teamMembershipIsActiveComputedProperty() {
        let teamId = UUID()
        let personId = UUID()

        // Test active membership (nil endDate)
        let activeMembership = TeamMembership(
            personId: personId,
            teamId: teamId,
            startDate: Date().addingTimeInterval(-86400)
        )
        #expect(activeMembership.isActive == true, "Membership with nil endDate should be active")

        // Test inactive membership (past endDate)
        let inactiveMembership = TeamMembership(
            personId: personId,
            teamId: teamId,
            startDate: Date().addingTimeInterval(-86400 * 30),
            endDate: Date().addingTimeInterval(-86400 * 15)
        )
        #expect(inactiveMembership.isActive == false, "Membership with past endDate should be inactive")

        // Test inactive membership (future endDate - edge case)
        let futureEndMembership = TeamMembership(
            personId: personId,
            teamId: teamId,
            startDate: Date().addingTimeInterval(-86400),
            endDate: Date().addingTimeInterval(86400)
        )
        #expect(futureEndMembership.isActive == false, "Membership with any endDate should be inactive")
    }

    @Test func teamMembershipCloseMembership() throws {
        let teamId = UUID()
        let personId = UUID()
        let startDate = Date().addingTimeInterval(-86400)

        // Create active membership
        var membership = TeamMembership(personId: personId, teamId: teamId, startDate: startDate)
        #expect(membership.isActive == true, "Membership should start active")
        #expect(membership.endDate == nil, "Membership should have no endDate initially")

        // Close membership
        membership.closeMembership()
        #expect(membership.isActive == false, "Membership should become inactive after closing")
        #expect(membership.endDate != nil, "Membership should have endDate after closing")
        #expect(
            try abs(#require(membership.endDate?.timeIntervalSinceNow)) < 1.0,
            "endDate should be set to current time"
        )

        // Test idempotency - closing again should not change anything
        let firstEndDate = membership.endDate
        membership.closeMembership()
        #expect(membership.endDate == firstEndDate, "Closing membership multiple times should not change endDate")
    }

    @Test func teamMembershipInitialization() {
        let teamId = UUID()
        let personId = UUID()
        let customId = UUID()
        let startDate = Date().addingTimeInterval(-86400)
        let endDate = Date().addingTimeInterval(86400)

        // Test full initialization with all parameters
        let membership = TeamMembership(
            id: customId,
            personId: personId,
            teamId: teamId,
            startDate: startDate,
            endDate: endDate,
            team: nil
        )

        #expect(membership.id == customId)
        #expect(membership.personId == personId)
        #expect(membership.teamId == teamId)
        #expect(membership.startDate == startDate)
        #expect(membership.endDate == endDate)
        #expect(membership.team == nil)

        // Test default initialization
        let defaultMembership = TeamMembership(personId: personId, teamId: teamId)
        #expect(defaultMembership.personId == personId)
        #expect(defaultMembership.teamId == teamId)
        #expect(defaultMembership.endDate == nil)
        #expect(defaultMembership.team == nil)
        #expect(abs(defaultMembership.startDate.timeIntervalSinceNow) < 1.0, "startDate should default to now")
    }

    @Test func teamMembershipEdgeCases() throws {
        let teamId = UUID()
        let personId = UUID()
        let now = Date()

        // Test zero-duration membership (startDate == endDate)
        let zeroDurationMembership = TeamMembership(
            personId: personId,
            teamId: teamId,
            startDate: now,
            endDate: now
        )
        #expect(zeroDurationMembership.isActive == false, "Zero-duration membership should be inactive")

        // Test startDate after endDate (invalid state)
        let invalidMembership = TeamMembership(
            personId: personId,
            teamId: teamId,
            startDate: now.addingTimeInterval(86400), // Tomorrow
            endDate: now // Today
        )
        #expect(invalidMembership.isActive == false, "Invalid membership (start after end) should be inactive")
        #expect(
            try invalidMembership.startDate > #require(invalidMembership.endDate),
            "startDate should be after endDate in this test"
        )
    }
}
