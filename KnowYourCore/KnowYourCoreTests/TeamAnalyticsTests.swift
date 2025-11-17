import XCTest
import SwiftData
@testable import KnowYourCore

final class TeamAnalyticsTests: XCTestCase {

    var container: ModelContainer!
    var teamService: TeamService!

    @MainActor
    override func setUp() {
        super.setUp()
        let schema = Schema([
            Person.self,
            Team.self,
            AppSettings.self,
            Relationship.self,
            Interest.self,
            EmploymentCompany.self,
            EmploymentRole.self,
            TeamMembership.self
        ] as [any PersistentModel.Type])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)

        do {
            container = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            XCTFail("Failed to create in-memory ModelContainer for TeamAnalyticsTests: \(error)")
            return
        }

        teamService = TeamService(container: container)
    }

    override func tearDown() {
        container = nil
        teamService = nil
        super.tearDown()
    }

    @MainActor
    func testCurrentMemberCount() throws {
        // Create team and people
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person1 = Person(firstName: "Alice", lastName: "Smith", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
        let person2 = Person(firstName: "Bob", lastName: "Jones", currentTitle: "Designer", onboardDate: Date(), onboardTitle: "Designer")
        let person3 = Person(firstName: "Charlie", lastName: "Brown", currentTitle: "Manager", onboardDate: Date(), onboardTitle: "Manager")
        container.mainContext.insert(person1)
        container.mainContext.insert(person2)
        container.mainContext.insert(person3)

        // Create memberships - 2 active, 1 inactive
        let activeMembership1 = TeamMembership(personId: person1.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 30))
        let activeMembership2 = TeamMembership(personId: person2.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 15))
        let inactiveMembership = TeamMembership(personId: person3.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 60), endDate: Date().addingTimeInterval(-86400 * 30))
        container.mainContext.insert(activeMembership1)
        container.mainContext.insert(activeMembership2)
        container.mainContext.insert(inactiveMembership)

        let membershipHistory = [
            (membership: activeMembership1, person: person1),
            (membership: activeMembership2, person: person2),
            (membership: inactiveMembership, person: person3)
        ]

        let analytics = TeamAnalytics(membershipHistory: membershipHistory, team: team)

        XCTAssertEqual(analytics.currentMemberCount, 2, "Should count only active memberships")
    }

    @MainActor
    func testTotalUniqueMembers() throws {
        // Create team and people
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person1 = Person(firstName: "Alice", lastName: "Smith", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
        let person2 = Person(firstName: "Bob", lastName: "Jones", currentTitle: "Designer", onboardDate: Date(), onboardTitle: "Designer")
        let membership1 = TeamMembership(personId: person1.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 100), endDate: Date().addingTimeInterval(-86400 * 50))
        let membership2 = TeamMembership(personId: person1.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 30))
        let membership3 = TeamMembership(personId: person2.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 20))
        container.mainContext.insert(membership1)
        container.mainContext.insert(membership2)
        container.mainContext.insert(membership3)

        let membershipHistory = [
            (membership: membership1, person: person1),
            (membership: membership2, person: person1),
            (membership: membership3, person: person2)
        ]

        let analytics = TeamAnalytics(membershipHistory: membershipHistory, team: team)

        XCTAssertEqual(analytics.totalUniqueMembers, 2, "Should count unique people, not membership records")
    }

    @MainActor
    func testAverageTenureDescription() throws {
        // Create team and people
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person1 = Person(firstName: "Alice", lastName: "Smith", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
        let person2 = Person(firstName: "Bob", lastName: "Jones", currentTitle: "Designer", onboardDate: Date(), onboardTitle: "Designer")
        container.mainContext.insert(person1)
        container.mainContext.insert(person2)

        // Create active memberships
        let membership1 = TeamMembership(personId: person1.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 30)) // 30 days active
        let membership2 = TeamMembership(personId: person2.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 30)) // 30 days active
        container.mainContext.insert(membership1)
        container.mainContext.insert(membership2)

        let membershipHistory = [
            (membership: membership1, person: person1),
            (membership: membership2, person: person2)
        ]

        let analytics = TeamAnalytics(membershipHistory: membershipHistory, team: team)
        
        XCTAssertTrue(analytics.averageTenureDescription.contains("30 days") || analytics.averageTenureDescription.contains("1.0 months"), "30-day active tenure shows days or 1.0 months")
    }

    @MainActor
    func testAverageTenureDescriptionWithNoCompletedMemberships() throws {
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person = Person(firstName: "Alice", lastName: "Smith", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
        container.mainContext.insert(person)

        // Only active membership
        let membership = TeamMembership(personId: person.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 30))
        container.mainContext.insert(membership)

        let membershipHistory = [(membership: membership, person: person)]

        let analytics = TeamAnalytics(membershipHistory: membershipHistory, team: team)
        
        XCTAssertTrue(analytics.averageTenureDescription.contains("30 days") || analytics.averageTenureDescription.contains("1.0 months"), "30-day active tenure shows days or 1.0 months")
    }

    @MainActor
    func testTurnoverRateDescription() throws {
        // Create team and people
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person1 = Person(firstName: "Alice", lastName: "Smith", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
        let person2 = Person(firstName: "Bob", lastName: "Jones", currentTitle: "Designer", onboardDate: Date(), onboardTitle: "Designer")
        let person3 = Person(firstName: "Charlie", lastName: "Brown", currentTitle: "Manager", onboardDate: Date(), onboardTitle: "Manager")
        container.mainContext.insert(person1)
        container.mainContext.insert(person2)
        container.mainContext.insert(person3)

        // Create memberships - 2 active, 1 inactive (33% turnover)
        let activeMembership1 = TeamMembership(personId: person1.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 30))
        let activeMembership2 = TeamMembership(personId: person2.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 15))
        let inactiveMembership = TeamMembership(personId: person3.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 60), endDate: Date().addingTimeInterval(-86400 * 30))
        container.mainContext.insert(activeMembership1)
        container.mainContext.insert(activeMembership2)
        container.mainContext.insert(inactiveMembership)

        let membershipHistory = [
            (membership: activeMembership1, person: person1),
            (membership: activeMembership2, person: person2),
            (membership: inactiveMembership, person: person3)
        ]

        let analytics = TeamAnalytics(membershipHistory: membershipHistory, team: team)

        XCTAssertEqual(analytics.turnoverRateDescription, "33.3%", "1 departed out of 3 total unique members = 33.3% turnover")
    }

    @MainActor
    func testTurnoverRateWithNoMembers() throws {
        let team = Team(name: "Empty Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let analytics = TeamAnalytics(membershipHistory: [], team: team)

        XCTAssertEqual(analytics.turnoverRateDescription, "N/A", "Should return N/A when no members")
    }

    @MainActor
    func testAverageTenureWithMixedOpenAndClosedMemberships() throws {
        let team = Team(name: "Test Team", teamDescription: "Test", color: .blue)
        container.mainContext.insert(team)

        let person1 = Person(firstName: "Alice", lastName: "Smith", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer")
        let person2 = Person(firstName: "Bob", lastName: "Jones", currentTitle: "Designer", onboardDate: Date(), onboardTitle: "Designer")
        container.mainContext.insert(person1)
        container.mainContext.insert(person2)

        let closedMembership = TeamMembership(personId: person1.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 30), endDate: Date().addingTimeInterval(-86400 * 0))
        let openMembership = TeamMembership(personId: person2.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 60))
        container.mainContext.insert(closedMembership)
        container.mainContext.insert(openMembership)

        let membershipHistory = [
            (membership: closedMembership, person: person1),
            (membership: openMembership, person: person2)
        ]

        let analytics = TeamAnalytics(membershipHistory: membershipHistory, team: team)
        
        print("Mixed Average Tenure Description: \(analytics.averageTenureDescription)")

        XCTAssertTrue(analytics.averageTenureDescription.contains("45 days") || analytics.averageTenureDescription.contains("1.5 months"), "Mixed open/closed memberships should average to 45 days (1.5 months)")
    }
}
