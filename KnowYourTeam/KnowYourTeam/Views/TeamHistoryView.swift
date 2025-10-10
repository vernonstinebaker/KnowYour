//
//  TeamHistoryView.swift
//  KnowYourTeam
//
//  Created by OpenCode on 2025-10-10.
//

import SwiftUI
import SwiftData
import KnowYourCore

/// Timeline visualization of a person's team membership history
struct TeamHistoryView: View {
    let personId: UUID
    @ObservedObject var teamService: TeamService
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    
    private var enrichedHistory: [(membership: TeamMembership, team: Team?)] {
        teamService.getEnrichedTeamHistory(for: personId)
            .sorted { $0.membership.startDate > $1.membership.startDate } // Most recent first
    }
    
    private var currentTeams: [(membership: TeamMembership, team: Team?)] {
        enrichedHistory.filter { $0.membership.isActive }
    }
    
    private var archivedTeams: [(membership: TeamMembership, team: Team?)] {
        enrichedHistory.filter { !$0.membership.isActive }
    }
    
    var body: some View {
        VStack(spacing: DesignTokens.Spacing.l) {
            if !currentTeams.isEmpty {
                currentTeamsSection
            }
            
            if !archivedTeams.isEmpty {
                archivedTeamsSection
            }
            
            if enrichedHistory.isEmpty {
                emptyStateView
            }
        }
        .accessibilityIdentifier("team.history.view")
    }
    
    // MARK: - Current Teams Section
    
    private var currentTeamsSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            Text("Current Teams")
                .font(DesignTokens.Typography.headline)
                .foregroundColor(.primary)
                .accessibilityIdentifier("team.history.current.title")
            
            LazyVStack(spacing: DesignTokens.Spacing.s) {
                ForEach(currentTeams, id: \.membership.id) { item in
                    TeamHistoryRow(
                        membership: item.membership,
                        team: item.team,
                        isCurrent: true
                    )
                    .accessibilityIdentifier("team.history.current.row.\(item.membership.id)")
                }
            }
        }
    }
    
    // MARK: - Archived Teams Section
    
    private var archivedTeamsSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            Text("Team History")
                .font(DesignTokens.Typography.headline)
                .foregroundColor(.primary)
                .accessibilityIdentifier("team.history.archived.title")
            
            LazyVStack(spacing: DesignTokens.Spacing.s) {
                ForEach(archivedTeams, id: \.membership.id) { item in
                    TeamHistoryRow(
                        membership: item.membership,
                        team: item.team,
                        isCurrent: false
                    )
                    .accessibilityIdentifier("team.history.archived.row.\(item.membership.id)")
                }
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: DesignTokens.Spacing.m) {
            Image.safeSystemName("person.2.slash")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("No Team History")
                .font(DesignTokens.Typography.headline)
                .foregroundColor(.primary)
            
            Text("This person hasn't been assigned to any teams yet.")
                .font(DesignTokens.Typography.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(DesignTokens.Spacing.xl)
        .cardMaterial()
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
        .cardShadow()
        .accessibilityIdentifier("team.history.empty.state")
    }
}

// MARK: - Team History Row

private struct TeamHistoryRow: View {
    let membership: TeamMembership
    let team: Team?
    let isCurrent: Bool
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private var teamName: String {
        team?.name ?? "Unknown Team"
    }
    
    private var teamColor: Color {
        if let team = team, let teamColor = TeamColor(rawValue: team.color) {
            return teamColor.color
        }
        return .gray
    }
    
    private var durationText: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        
        let startText = formatter.string(from: membership.startDate)
        
        if let endDate = membership.endDate {
            let endText = formatter.string(from: endDate)
            return "\(startText) - \(endText)"
        } else {
            return "\(startText) - Present"
        }
    }
    
    private var tenureText: String {
        let endDate = membership.endDate ?? Date()
        let tenure = Calendar.current.dateComponents([.year, .month], 
                                                   from: membership.startDate, 
                                                   to: endDate)
        
        var parts: [String] = []
        if let years = tenure.year, years > 0 {
            parts.append("\(years) year\(years == 1 ? "" : "s")")
        }
        if let months = tenure.month, months > 0 {
            parts.append("\(months) month\(months == 1 ? "" : "s")")
        }
        
        if parts.isEmpty {
            return "Less than a month"
        } else {
            return parts.joined(separator: ", ")
        }
    }
    
    var body: some View {
        HStack(spacing: DesignTokens.Spacing.m) {
            // Team Color Indicator
            VStack {
                Circle()
                    .fill(teamColor)
                    .frame(width: 12, height: 12)
                
                if !isCurrent {
                    Rectangle()
                        .fill(teamColor.opacity(DesignTokens.Opacity.strokeSecondary))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: 12)
            
            // Team Details
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                HStack {
                    Text(teamName)
                        .font(DesignTokens.Typography.body)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    if isCurrent {
                        Text("ACTIVE")
                            .font(DesignTokens.Typography.scaledSystem(size: 10, weight: .semibold, for: dynamicTypeSize))
                            .foregroundColor(.white)
                            .padding(.horizontal, DesignTokens.Spacing.xs)
                            .padding(.vertical, 2)
                            .background(Color.green)
                            .clipShape(Capsule())
                    }
                }
                
                Text(durationText)
                    .font(DesignTokens.Typography.caption)
                    .foregroundColor(.secondary)
                
                Text(tenureText)
                    .font(DesignTokens.Typography.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(DesignTokens.Spacing.m)
        .cardMaterial()
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                .stroke(teamColor.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 1)
        )
        .cardShadow()
    }
}

// MARK: - Preview

#Preview {
    let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    
    let samplePerson = Person(
        firstName: "Alice",
        lastName: "Johnson", 
        currentTitle: "Senior Developer",
        onboardDate: Date().addingTimeInterval(-86400 * 365),
        onboardTitle: "Developer"
    )
    container.mainContext.insert(samplePerson)
    
    return TeamHistoryView(personId: samplePerson.id, teamService: teamService)
        .padding()
        .backgroundMaterial()
}

#Preview("Empty State") {
    let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    
    return TeamHistoryView(personId: UUID(), teamService: teamService)
        .padding()
        .backgroundMaterial()
}