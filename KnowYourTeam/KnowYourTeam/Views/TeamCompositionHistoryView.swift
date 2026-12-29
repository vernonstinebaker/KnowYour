//
//  TeamCompositionHistoryView.swift
//  KnowYourTeam
//
//  Created by OpenCode on 2025-10-29.
//

import KnowYourCore
import SwiftData
import SwiftUI

/// View showing the historical composition and evolution of a team's membership over time
struct TeamCompositionHistoryView: View {
    let team: Team
    let teamService: TeamService
    let personService: PersonService

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    private var membershipHistory: [(membership: TeamMembership, person: Person?)] {
        teamService.getEnrichedTeamMembershipHistory(for: team.id)
    }

    private var timelineEvents: [MembershipEvent] {
        var events: [MembershipEvent] = []

        for (membership, person) in membershipHistory {
            if let person {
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
                .monospacedDigit()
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
        case .joined: "person.badge.plus"
        case .left: "person.badge.minus"
        }
    }

    private var eventColor: Color {
        switch event.type {
        case .joined: .green
        case .left: .red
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

                if event.membership.isActive, event.type == .joined {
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
    var id: String {
        "\(membership.id.uuidString)-\(type == .joined ? "join" : "leave")"
    }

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
        if let days = tenure.day, days > 0, parts.isEmpty {
            parts.append("\(days) day\(days == 1 ? "" : "s")")
        }

        return parts.isEmpty ? "Less than a day" : "Tenure: \(parts.joined(separator: ", "))"
    }
}

// MARK: - Preview

#Preview("With History") {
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
    if let container = try? ModelContainer(for: schema, configurations: [configuration]) {
        let teamService = TeamService(container: container)
        let personService = PersonService(persistenceService: InMemoryPersistenceService())

        let team = Team(name: "Engineering Team", teamDescription: "Development team", color: .blue)
        let _ = container.mainContext.insert(team)

        let person1 = Person(
            firstName: "Alice",
            lastName: "Johnson",
            currentTitle: "Developer",
            onboardDate: Date().addingTimeInterval(-86400 * 365),
            onboardTitle: "Developer"
        )
        let person2 = Person(
            firstName: "Bob",
            lastName: "Smith",
            currentTitle: "Designer",
            onboardDate: Date().addingTimeInterval(-86400 * 200),
            onboardTitle: "Designer"
        )
        let _ = container.mainContext.insert(person1)
        let _ = container.mainContext.insert(person2)

        let membership1 = TeamMembership(
            personId: person1.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 100),
            endDate: Date().addingTimeInterval(-86400 * 10)
        )
        let membership2 = TeamMembership(
            personId: person2.id,
            teamId: team.id,
            startDate: Date().addingTimeInterval(-86400 * 50)
        )
        let _ = container.mainContext.insert(membership1)
        let _ = container.mainContext.insert(membership2)

        NavigationStack {
            TeamCompositionHistoryView(team: team, teamService: teamService, personService: personService)
        }
        .padding()
        .backgroundMaterial()
    } else {
        Text("Preview unavailable")
    }
}
