import Foundation
@testable import KnowYourCore
import SwiftData
import Testing

@MainActor
struct TeamAnalyticsTests {
    private let container: ModelContainer

    init() throws {
        let schema = Schema([
            Person.self,
            Team.self,
            AppSettings.self,
            Relationship.self,
            Interest.self,
            EmploymentCompany.self,
            EmploymentRole.self,
            TeamMembership.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [configuration])
    }

    @Test func currentMemberCount() {
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person1 = Person(
            firstName: "Alice",
            lastName: "Smith",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        let person2 = Person(
            firstName: "Bob",
            lastName: "Jones",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Designer"
        )
        let person3 = Person(
            firstName: "Charlie",
            lastName: "Brown",
            currentTitle: "Manager",
            onboardDate: Date(),
            onboardTitle: "Manager"
        )
        container.mainContext.insert(person1)
        container.mainContext.insert(person2)
        container.mainContext.insert(person3)

        let activeMembership1 = TeamMembership(
            personId: person1.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 30)
        )
        let activeMembership2 = TeamMembership(
            personId: person2.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 15)
        )
        let inactiveMembership = TeamMembership(
            personId: person3.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 60),
            endDate: Date().addingTimeInterval(-86400 * 30)
        )
        container.mainContext.insert(activeMembership1)
        container.mainContext.insert(activeMembership2)
        container.mainContext.insert(inactiveMembership)

        let analytics = TeamAnalytics(
            membershipHistory: [
                (membership: activeMembership1, person: person1),
                (membership: activeMembership2, person: person2),
                (membership: inactiveMembership, person: person3)
            ],
            team: team
        )

        #expect(analytics.currentMemberCount == 2)
    }

    @Test func totalUniqueMembers() {
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person1 = Person(
            firstName: "Alice",
            lastName: "Smith",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        let person2 = Person(
            firstName: "Bob",
            lastName: "Jones",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Designer"
        )
        let membership1 = TeamMembership(
            personId: person1.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 100),
            endDate: Date().addingTimeInterval(-86400 * 50)
        )
        let membership2 = TeamMembership(
            personId: person1.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 30)
        )
        let membership3 = TeamMembership(
            personId: person2.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 20)
        )
        container.mainContext.insert(membership1)
        container.mainContext.insert(membership2)
        container.mainContext.insert(membership3)

        let analytics = TeamAnalytics(
            membershipHistory: [
                (membership: membership1, person: person1),
                (membership: membership2, person: person1),
                (membership: membership3, person: person2)
            ],
            team: team
        )

        #expect(analytics.totalUniqueMembers == 2)
    }

    @Test func averageTenureDescription() {
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person1 = Person(
            firstName: "Alice",
            lastName: "Smith",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        let person2 = Person(
            firstName: "Bob",
            lastName: "Jones",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Designer"
        )
        container.mainContext.insert(person1)
        container.mainContext.insert(person2)

        let membership1 = TeamMembership(
            personId: person1.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 30)
        )
        let membership2 = TeamMembership(
            personId: person2.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 30)
        )
        container.mainContext.insert(membership1)
        container.mainContext.insert(membership2)

        let analytics = TeamAnalytics(
            membershipHistory: [
                (membership: membership1, person: person1),
                (membership: membership2, person: person2)
            ],
            team: team
        )

        #expect(analytics.averageTenureDescription.contains("30 days") || analytics.averageTenureDescription
            .contains("1.0 months"))
    }

    @Test func averageTenureDescriptionWithNoCompletedMemberships() {
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person = Person(
            firstName: "Alice",
            lastName: "Smith",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        container.mainContext.insert(person)

        let membership = TeamMembership(
            personId: person.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 30)
        )
        container.mainContext.insert(membership)

        let analytics = TeamAnalytics(membershipHistory: [(membership: membership, person: person)], team: team)
        #expect(analytics.averageTenureDescription.contains("30 days") || analytics.averageTenureDescription
            .contains("1.0 months"))
    }

    @Test func turnoverRateDescription() {
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person1 = Person(
            firstName: "Alice",
            lastName: "Smith",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        let person2 = Person(
            firstName: "Bob",
            lastName: "Jones",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Designer"
        )
        let person3 = Person(
            firstName: "Charlie",
            lastName: "Brown",
            currentTitle: "Manager",
            onboardDate: Date(),
            onboardTitle: "Manager"
        )
        container.mainContext.insert(person1)
        container.mainContext.insert(person2)
        container.mainContext.insert(person3)

        let activeMembership1 = TeamMembership(
            personId: person1.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 30)
        )
        let activeMembership2 = TeamMembership(
            personId: person2.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 15)
        )
        let inactiveMembership = TeamMembership(
            personId: person3.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 60),
            endDate: Date().addingTimeInterval(-86400 * 30)
        )
        container.mainContext.insert(activeMembership1)
        container.mainContext.insert(activeMembership2)
        container.mainContext.insert(inactiveMembership)

        let analytics = TeamAnalytics(
            membershipHistory: [
                (membership: activeMembership1, person: person1),
                (membership: activeMembership2, person: person2),
                (membership: inactiveMembership, person: person3)
            ],
            team: team
        )

        #expect(analytics.turnoverRateDescription == "33.3%")
    }

    @Test func turnoverRateWithNoMembers() {
        let team = Team(name: "Empty Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let analytics = TeamAnalytics(membershipHistory: [], team: team)
        #expect(analytics.turnoverRateDescription == "N/A")
    }

    @Test func averageTenureWithMixedOpenAndClosedMemberships() {
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person1 = Person(
            firstName: "Alice",
            lastName: "Smith",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        let person2 = Person(
            firstName: "Bob",
            lastName: "Jones",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Designer"
        )
        container.mainContext.insert(person1)
        container.mainContext.insert(person2)

        let closedMembership = TeamMembership(
            personId: person1.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 30),
            endDate: Date()
        )
        let openMembership = TeamMembership(
            personId: person2.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 60)
        )
        container.mainContext.insert(closedMembership)
        container.mainContext.insert(openMembership)

        let analytics = TeamAnalytics(
            membershipHistory: [
                (membership: closedMembership, person: person1),
                (membership: openMembership, person: person2)
            ],
            team: team
        )

        #expect(analytics.averageTenureDescription.contains("45 days") || analytics.averageTenureDescription
            .contains("1.5 months"))
    }
}
