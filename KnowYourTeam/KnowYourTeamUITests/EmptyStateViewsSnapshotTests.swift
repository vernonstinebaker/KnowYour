import XCTest
import SwiftUI
@testable import KnowYourTeam

@MainActor
final class EmptyStateViewsSnapshotTests: XCTestCase {
    func testNoTeamMembersEmptyStateSnapshot() {
        let showingAddPerson = Binding.constant(false)
        let emptyState = NoTeamMembersEmptyState(showingAddPerson: showingAddPerson, searchText: "")

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No Team Members") })
        XCTAssertTrue(labels.contains { $0.contains("Add your first team member to get started") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("empty.state.no.members"))
        XCTAssertTrue(identifiers.contains("empty.state.add.member.button"))
    }

    func testNoTeamMembersEmptyStateWithSearchSnapshot() {
        let showingAddPerson = Binding.constant(false)
        let emptyState = NoTeamMembersEmptyState(showingAddPerson: showingAddPerson, searchText: "john")

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No Team Members") })
        XCTAssertTrue(labels.contains { $0.contains("No members match your search") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("empty.state.no.members"))
        XCTAssertFalse(identifiers.contains("empty.state.add.member.button"))
    }

    func testCombinedEmptyStateSnapshot() {
        let showingAddPerson = Binding.constant(false)
        let showingAddTeam = Binding.constant(false)
        let emptyState = CombinedNoTeamsAndMembersEmptyState(
            showingAddPerson: showingAddPerson,
            showingAddTeam: showingAddTeam,
            searchText: ""
        )

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No Team Members") })
        XCTAssertTrue(labels.contains { $0.contains("No Teams") })
        XCTAssertTrue(labels.contains { $0.contains("Add your first team member to get started") })
        XCTAssertTrue(labels.contains { $0.contains("Create your first team to organize your team members") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("empty.state.no.members"))
        XCTAssertTrue(identifiers.contains("empty.state.no.teams"))
        XCTAssertTrue(identifiers.contains("empty.state.add.member.button"))
        XCTAssertTrue(identifiers.contains("empty.state.add.team.button"))
    }

    func testCombinedEmptyStateWithSearchSnapshot() {
        let showingAddPerson = Binding.constant(false)
        let showingAddTeam = Binding.constant(false)
        let emptyState = CombinedNoTeamsAndMembersEmptyState(
            showingAddPerson: showingAddPerson,
            showingAddTeam: showingAddTeam,
            searchText: "engineering"
        )

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No Team Members") })
        XCTAssertTrue(labels.contains { $0.contains("No Teams") })
        XCTAssertTrue(labels.contains { $0.contains("No members match your search") })
        XCTAssertTrue(labels.contains { $0.contains("Create your first team to organize your team members") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("empty.state.no.members"))
        XCTAssertTrue(identifiers.contains("empty.state.no.teams"))
        XCTAssertFalse(identifiers.contains("empty.state.add.member.button"))
        XCTAssertTrue(identifiers.contains("empty.state.add.team.button"))
    }

    func testEmptyStateAccessibility() {
        let showingAddPerson = Binding.constant(false)
        let emptyState = NoTeamMembersEmptyState(showingAddPerson: showingAddPerson, searchText: "")

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No Team Members") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("empty.state.no.members"))
    }

    func testCombinedEmptyStateAccessibility() {
        let showingAddPerson = Binding.constant(false)
        let showingAddTeam = Binding.constant(false)
        let emptyState = CombinedNoTeamsAndMembersEmptyState(
            showingAddPerson: showingAddPerson,
            showingAddTeam: showingAddTeam,
            searchText: ""
        )

        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("empty.state.no.members"))
        XCTAssertTrue(identifiers.contains("empty.state.no.teams"))
        XCTAssertTrue(identifiers.contains("empty.state.add.member.button"))
        XCTAssertTrue(identifiers.contains("empty.state.add.team.button"))
    }

    func testPersonActivityEmptyState() {
        let emptyState = EmptyStateComponent(configuration: .personActivityEmpty())

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No Activity") })
        XCTAssertTrue(labels.contains { $0.contains("Add important dates and events for this person") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("profile.activity.empty"))
    }

    func testPersonInterestsEmptyState() {
        let emptyState = EmptyStateComponent(configuration: .personInterestsEmpty())

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No Interests") })
        XCTAssertTrue(labels.contains { $0.contains("Add hobbies and interests to learn more about this person") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("profile.interests.empty"))
    }

    func testPersonRelationshipsEmptyState() {
        let emptyState = EmptyStateComponent(configuration: .personRelationshipsEmpty())

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No Relationships") })
        XCTAssertTrue(labels.contains { $0.contains("Add family members and close relationships") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("profile.relationships.empty"))
    }

    func testPersonEmploymentEmptyState() {
        let emptyState = EmptyStateComponent(configuration: .personEmploymentEmpty())

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No Employment History") })
        XCTAssertTrue(labels.contains { $0.contains("Add current and past employment history") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("profile.employment.empty"))
    }

    func testArchivedTeamsEmptyState() {
        let emptyState = EmptyStateComponent(configuration: .archivedTeamsEmpty())

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No Archived Teams") })
        XCTAssertTrue(labels.contains { $0.contains("When you archive teams, they'll appear here") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("archived.teams.empty.state"))
    }

    func testQuietHoursEmptyState() {
        let emptyState = EmptyStateComponent(configuration: .quietHoursEmpty())

        let labels = AccessibilityProbe.labels(of: emptyState)
        XCTAssertTrue(labels.contains { $0.contains("No quiet hours configured") })
        XCTAssertTrue(labels.contains { $0.contains("Add quiet hours to prevent notifications during specific times") })
        let identifiers = AccessibilityProbe.identifiers(of: emptyState)
        XCTAssertTrue(identifiers.contains("quiet.hours.empty.state"))
    }
}
