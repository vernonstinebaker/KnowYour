//
//  TeamCompositionHistoryView.swift
//  KnowYourTeam
//
//  Created by OpenCode on 2025-10-29.
//

import SwiftUI
import SwiftData
import KnowYourCore

/// View showing the historical composition and evolution of a team's membership over time
struct TeamCompositionHistoryView: View {
    let team: Team
    @ObservedObject var teamService: TeamService
    @ObservedObject var personService: PersonService

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    private var membershipHistory: [(membership: TeamMembership, person: Person?)] {
        teamService.getEnrichedTeamMembershipHistory(for: team.id)
    }

    private var timelineEvents: [MembershipEvent] {
        var events: [MembershipEvent] = []

        for (membership, person) in membershipHistory {
            if let person = person {
                // Join event
                events.append(MembershipEvent(
                    date: membership.startDate,
                    type: .joined,
                    person: person,
                    membership: membership
                ))

                // Leave event (if membership ended)
                if let endDate = membership.endDate {
                    events.append(MembershipEvent(
                        date: endDate,
                        type: .left,
                        person: person,
                        membership: membership
                    ))
                }
            }
        }

        return events.sorted { $0.date > $1.date } // Most recent first
    }

    private var teamAnalytics: TeamAnalytics {
        TeamAnalytics(membershipHistory: membershipHistory, team: team)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: DesignTokens.Spacing.l) {
                analyticsSection
                timelineSection
            }
            .padding(DesignTokens.Spacing.m)
        }
        .navigationTitle("Team History")
        .accessibilityIdentifier("team.composition.history.view")
    }

    // MARK: - Analytics Section

    private var analyticsSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            Text("Analytics")
                .font(DesignTokens.Typography.headline)
                .foregroundColor(.primary)
                .accessibilityIdentifier("team.history.analytics.title")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DesignTokens.Spacing.m) {
                analyticsCard(
                    title: "Current Members",
                    value: "\(teamAnalytics.currentMemberCount)",
                    icon: "person.3"
                )

                analyticsCard(
                    title: "Total Members",
                    value: "\(teamAnalytics.totalUniqueMembers)",
                    icon: "person.3.sequence"
                )

                analyticsCard(
                    title: "Average Tenure",
                    value: teamAnalytics.averageTenureDescription,
                    icon: "clock"
                )

                analyticsCard(
                    title: "Turnover Rate",
                    value: teamAnalytics.turnoverRateDescription,
                    icon: "arrow.triangle.2.circlepath"
                )
            }
        }
    }

    private func analyticsCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
            HStack {
                Image.safeSystemName(icon)
                    .foregroundColor(team.color.color)
                    .font(.system(size: 20))

                Text(title)
                    .font(DesignTokens.Typography.caption)
                    .foregroundColor(.secondary)
            }

            Text(value)
                .font(DesignTokens.Typography.title3)
                .foregroundColor(.primary)
        }
        .padding(DesignTokens.Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                .stroke(team.color.color.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 1)
        )
        .cardShadow()
        .accessibilityIdentifier("team.analytics.card.\(title.lowercased().replacingOccurrences(of: " ", with: "."))")
    }

    // MARK: - Timeline Section

    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            Text("Membership Timeline")
                .font(DesignTokens.Typography.headline)
                .foregroundColor(.primary)
                .accessibilityIdentifier("team.history.timeline.title")

            if timelineEvents.isEmpty {
                EmptyStateComponent(configuration: .teamCompositionHistoryEmpty())
            } else {
                LazyVStack(spacing: DesignTokens.Spacing.s) {
                    ForEach(timelineEvents, id: \.id) { event in
                        TimelineEventRow(event: event, teamColor: team.color.color)
                            .accessibilityIdentifier("team.timeline.event.\(event.id)")
                    }
                }
            }
        }
    }
}

// MARK: - Timeline Event Row

private struct TimelineEventRow: View {
    let event: MembershipEvent
    let teamColor: Color

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var eventIcon: String {
        switch event.type {
        case .joined: return "person.badge.plus"
        case .left: return "person.badge.minus"
        }
    }

    private var eventColor: Color {
        switch event.type {
        case .joined: return .green
        case .left: return .red
        }
    }

    private var eventDescription: String {
        let personName = event.person.fullName
        let formattedDate = event.date.formatted(date: .abbreviated, time: .omitted)

        switch event.type {
        case .joined:
            return "\(personName) joined on \(formattedDate)"
        case .left:
            return "\(personName) left on \(formattedDate)"
        }
    }

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.m) {
            // Timeline indicator
            VStack {
                ZStack {
                    Circle()
                        .fill(eventColor.opacity(0.2))
                        .frame(width: 32, height: 32)

                    Image.safeSystemName(eventIcon)
                        .foregroundColor(eventColor)
                        .font(.system(size: 16))
                }

                if event.membership.isActive && event.type == .joined {
                    Rectangle()
                        .fill(teamColor.opacity(DesignTokens.Opacity.strokeSecondary))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: 32)

            // Event details
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(eventDescription)
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.primary)

                if let tenure = event.tenureDescription {
                    Text(tenure)
                        .font(DesignTokens.Typography.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()
        }
        .padding(DesignTokens.Spacing.m)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                .stroke(teamColor.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 1)
        )
        .cardShadow()
    }
}

// MARK: - Membership Event

private struct MembershipEvent: Identifiable {
    let id = UUID()
    let date: Date
    let type: EventType
    let person: Person
    let membership: TeamMembership

    enum EventType {
        case joined, left
    }

    var tenureDescription: String? {
        guard type == .left, let endDate = membership.endDate else { return nil }

        let tenure = Calendar.current.dateComponents([.year, .month, .day], from: membership.startDate, to: endDate)

        var parts: [String] = []
        if let years = tenure.year, years > 0 {
            parts.append("\(years) year\(years == 1 ? "" : "s")")
        }
        if let months = tenure.month, months > 0 {
            parts.append("\(months) month\(months == 1 ? "" : "s")")
        }
        if let days = tenure.day, days > 0 && parts.isEmpty {
            parts.append("\(days) day\(days == 1 ? "" : "s")")
        }

        return parts.isEmpty ? "Less than a day" : "Tenure: \(parts.joined(separator: ", "))"
    }
}

// MARK: - Team Analytics

private struct TeamAnalytics {
    let membershipHistory: [(membership: TeamMembership, person: Person?)]
    let team: Team

    var currentMemberCount: Int {
        let activeMemberships = membershipHistory.filter { $0.membership.isActive }
        return Set(activeMemberships.compactMap { $0.membership.personId }).count
    }

    var totalUniqueMembers: Int {
        Set(membershipHistory.compactMap { $0.membership.personId }).count
    }

    var averageTenureDescription: String {
        let completedMemberships = membershipHistory.filter { !$0.membership.isActive && $0.membership.endDate != nil }

        guard !completedMemberships.isEmpty else {
            return "N/A"
        }

        let totalTenureDays = completedMemberships.reduce(0) { total, item in
            guard let endDate = item.membership.endDate else { return total }
            let tenure = Calendar.current.dateComponents([.day], from: item.membership.startDate, to: endDate)
            return total + (tenure.day ?? 0)
        }

        let averageDays = Double(totalTenureDays) / Double(completedMemberships.count)

        if averageDays < 30 {
            return String(format: "%.0f days", averageDays)
        } else if averageDays < 365 {
            let months = averageDays / 30.0
            return String(format: "%.1f months", months)
        } else {
            let years = averageDays / 365.0
            return String(format: "%.1f years", years)
        }
    }

    var turnoverRateDescription: String {
        let totalMembers = totalUniqueMembers
        guard totalMembers > 0 else { return "N/A" }

        let departedMembers = membershipHistory.filter { !$0.membership.isActive }.count
        let rate = Double(departedMembers) / Double(totalMembers) * 100

        return String(format: "%.1f%%", rate)
    }
}

// MARK: - Preview

#Preview("With History") {
    let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self, TeamMembership.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])

    let teamService = TeamService(container: container)
    let personService = PersonService(persistenceService: InMemoryPersistenceService())

    // Create sample team
    let team = Team(name: "Engineering Team", teamDescription: "Development team", color: .blue)
    container.mainContext.insert(team)

    // Create sample people and memberships
    let person1 = Person(firstName: "Alice", lastName: "Johnson", currentTitle: "Developer", onboardDate: Date().addingTimeInterval(-86400 * 365), onboardTitle: "Developer")
    let person2 = Person(firstName: "Bob", lastName: "Smith", currentTitle: "Designer", onboardDate: Date().addingTimeInterval(-86400 * 200), onboardTitle: "Designer")
    container.mainContext.insert(person1)
    container.mainContext.insert(person2)

    // Add memberships
    let membership1 = TeamMembership(personId: person1.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 100), endDate: Date().addingTimeInterval(-86400 * 10))
    let membership2 = TeamMembership(personId: person2.id, teamId: team.id, startDate: Date().addingTimeInterval(-86400 * 50))
    container.mainContext.insert(membership1)
    container.mainContext.insert(membership2)

    return NavigationStack {
        TeamCompositionHistoryView(team: team, teamService: teamService, personService: personService)
    }
    .padding()
    .backgroundMaterial()
}
