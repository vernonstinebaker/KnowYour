import XCTest
@testable import KnowYourCore
import SwiftData
@preconcurrency import Observation
import Foundation

final class TeamAnalyticsTests: XCTestCase {
    private var container: ModelContainer!
    
    override func setUpWithError() throws {
        let schema = Schema([Person.self, Team.self, TeamMembership.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try TestModelContainerFactoryHelper.createContainer(for: schema, configurations: config)
    }
    
    override func tearDownWithError() throws {
        container = nil
    }
    
    @Test func testAverageTenureActiveMembershipsUsesCurrentDate() throws {
        let team = TeamFactoryHelper.createTeam(container: container.mainContext)
        let person1 = PersonFactoryHelper.createPerson(container: container.mainContext, onboardDate: Date().addingTimeInterval(-30*24*3600)) // 30 days ago
        let person2 = PersonFactoryHelper.createPerson(container: container.mainContext, onboardDate: Date().addingTimeInterval(-60*24*3600)) // 60 days ago
        
        let membership1 = TeamMembership(personId: person1.id, teamId: team.id, startDate: person1.onboardDate, endDate: nil)
        let membership2 = TeamMembership(personId: person2.id, teamId: team.id, startDate: person2.onboardDate, endDate: nil)
        container.mainContext.insert(membership1)
        container.mainContext.insert(membership2)
        try container.mainContext.save()
        
        let history = [(membership1, person1), (membership2, person2)]
        let analytics = TeamAnalytics(membershipHistory: history, team: team)
        
        let avgTenure = analytics.averageTenureDescription
        #expect(avgTenure.contains("1.5 months")) // (30+60)/2 = 45 days ~1.5 months
    }
    
    @Test func testAverageTenureNoActiveMembersReturnsNA() {
        let team = TeamFactoryHelper.createTeam(container: container.mainContext)
        let history: [(TeamMembership, Person?)] = [] // No active
        let analytics = TeamAnalytics(membershipHistory: history, team: team)
        #expect(analytics.averageTenureDescription == "N/A")
    }
    
    @Test func testAverageTenureShortTenureDaysFormat() throws {
        let team = TeamFactoryHelper.createTeam(container: container.mainContext)
        let person = PersonFactoryHelper.createPerson(container: container.mainContext, onboardDate: Date().addingTimeInterval(-10*24*3600)) // 10 days
        let membership = TeamMembership(personId: person.id, teamId: team.id, startDate: person.onboardDate, endDate: nil)
        container.mainContext.insert(membership)
        try container.mainContext.save()
        
        let history = [(membership, person)]
        let analytics = TeamAnalytics(membershipHistory: history, team: team)
        #expect(analytics.averageTenureDescription == "10 days")
    }
    
    @Test func testAverageTenureLongTenureYearsFormat() throws {
        let team = TeamFactoryHelper.createTeam(container: container.mainContext)
        let person = PersonFactoryHelper.createPerson(container: container.mainContext, onboardDate: Date().addingTimeInterval(-400*365*24*3600)) // ~400 days >1 year
        let membership = TeamMembership(personId: person.id, teamId: team.id, startDate: person.onboardDate, endDate: nil)
        container.mainContext.insert(membership)
        try container.mainContext.save()
        
        let history = [(membership, person)]
        let analytics = TeamAnalytics(membershipHistory: history, team: team)
        #expect(analytics.averageTenureDescription.hasPrefix("1.1 years")) // Approx
    }
}