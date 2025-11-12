import SwiftUI
import KnowYourCore

/// Unified empty state component that handles various empty states throughout the app
public struct EmptyStateComponent: View {
    public let configuration: Configuration
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    public init(configuration: Configuration) {
        self.configuration = configuration
    }
    
    public var body: some View {
        VStack(spacing: DesignTokens.Spacing.l) {
            // Icon
            Image.safeSystemName(configuration.iconName)
                .font(DesignTokens.Typography.scaledSystem(size: configuration.iconSize, weight: .regular, dynamicTypeSize: dynamicTypeSize))
                .foregroundColor(.secondary)
                .accessibilityHidden(true)
            
            // Text content
            VStack(spacing: DesignTokens.Spacing.s) {
                Text(configuration.title)
                    .font(configuration.titleFont)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .accessibilityLabel(configuration.title)
                
                if let message = configuration.message {
                    Text(message)
                        .font(DesignTokens.Typography.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .accessibilityLabel(message)
                }
            }
            
            // Action button (optional)
            if let action = configuration.action {
                Button(action.title) {
                    action.handler()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(action.controlSize)
                .accessibilityIdentifier(action.accessibilityIdentifier)
                .accessibilityHint(action.accessibilityHint ?? "")
            }
        }
        .padding(configuration.padding)
        .applyCardStyleIfNeeded(configuration.style)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(configuration.accessibilityIdentifier)
    }
}

// MARK: - Configuration

extension EmptyStateComponent {
    public struct Configuration {
        public let iconName: String
        public let iconSize: CGFloat
        public let title: String
        public let titleFont: Font
        public let message: String?
        public let action: ActionConfiguration?
        public let style: Style
        public let padding: EdgeInsets
        public let accessibilityIdentifier: String
        
        public init(
            iconName: String,
            iconSize: CGFloat = 48,
            title: String,
            titleFont: Font = .title2,
            message: String? = nil,
            action: ActionConfiguration? = nil,
            style: Style = .plain,
            padding: EdgeInsets = EdgeInsets(top: DesignTokens.Spacing.l, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.l, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: String
        ) {
            self.iconName = iconName
            self.iconSize = iconSize
            self.title = title
            self.titleFont = titleFont
            self.message = message
            self.action = action
            self.style = style
            self.padding = padding
            self.accessibilityIdentifier = accessibilityIdentifier
        }
    }
    
    public struct ActionConfiguration {
        public let title: String
        public let controlSize: ControlSize
        public let accessibilityIdentifier: String
        public let accessibilityHint: String?
        public let handler: () -> Void
        
        public init(
            title: String,
            controlSize: ControlSize = .regular,
            accessibilityIdentifier: String,
            accessibilityHint: String? = nil,
            handler: @escaping () -> Void
        ) {
            self.title = title
            self.controlSize = controlSize
            self.accessibilityIdentifier = accessibilityIdentifier
            self.accessibilityHint = accessibilityHint
            self.handler = handler
        }
    }
    
    public enum Style {
        case plain
        case card
        case fullFrame
    }
}

// MARK: - Preset Configurations

extension EmptyStateComponent.Configuration {
    /// No team members configuration for general use
    public static func noMembers(
        searchText: String = "",
        showAction: Bool = true,
        onAddPerson: (() -> Void)? = nil
    ) -> Self {
        EmptyStateComponent.Configuration(
            iconName: "person.fill",
            iconSize: 60,
            title: "No Team Members",
            message: searchText.isEmpty ? "Add your first team member to get started" : "No members match your search",
            action: showAction && searchText.isEmpty && onAddPerson != nil ? EmptyStateComponent.ActionConfiguration(
                title: "Add Team Member",
                accessibilityIdentifier: "empty.state.add.member.button",
                handler: onAddPerson!
            ) : nil,
            accessibilityIdentifier: "empty.state.no.members"
        )
    }
    
    /// No teams configuration
    public static func noTeams(
        onAddTeam: (() -> Void)? = nil
    ) -> Self {
        EmptyStateComponent.Configuration(
            iconName: "person.3.fill",
            iconSize: 60,
            title: "No Teams",
            message: "Create your first team to organize your team members",
            action: onAddTeam != nil ? EmptyStateComponent.ActionConfiguration(
                title: "Add Team",
                accessibilityIdentifier: "empty.state.add.team.button",
                handler: onAddTeam!
            ) : nil,
            accessibilityIdentifier: "empty.state.no.teams"
        )
    }
    
    /// No team history configuration
    public static func noTeamHistory() -> Self {
        EmptyStateComponent.Configuration(
            iconName: "person.2.slash",
            title: "No Team History",
            titleFont: DesignTokens.Typography.headline,
            message: "This person hasn't been assigned to any teams yet.",
            style: .card,
            padding: EdgeInsets(top: DesignTokens.Spacing.xl, leading: DesignTokens.Spacing.xl, bottom: DesignTokens.Spacing.xl, trailing: DesignTokens.Spacing.xl),
            accessibilityIdentifier: "team.history.empty.state"
        )
    }
    
    /// Management view empty teams (sidebar style)
    public static func managementNoTeams() -> Self {
        EmptyStateComponent.Configuration(
            iconName: "person.3",
            title: "No Teams",
            message: "Create your first team to get started.",
            style: .fullFrame,
            accessibilityIdentifier: "management.empty.teams"
        )
    }
    
    /// Management view empty members (with add button)
    public static func managementNoMembers(
        onAddMember: @escaping () -> Void
    ) -> Self {
        EmptyStateComponent.Configuration(
            iconName: "person.2",
            title: "No Members",
            titleFont: DesignTokens.Typography.title3,
            message: "Add your first team member to get started.",
            action: EmptyStateComponent.ActionConfiguration(
                title: "Add Member",
                controlSize: .regular,
                accessibilityIdentifier: "management.add.member.button",
                accessibilityHint: "Opens sheet to add people to this team",
                handler: onAddMember
            ),
            accessibilityIdentifier: "management.empty.members"
        )
    }
    
    /// Team membership empty state (detailed message)
    public static func teamMembershipEmpty(
        hasAvailablePeople: Bool,
        onAddMembers: (() -> Void)? = nil
    ) -> Self {
        EmptyStateComponent.Configuration(
            iconName: "person.3.fill",
            iconSize: 64,
            title: "No Members",
            message: "This team doesn't have any members yet. Add people to this team to get started.",
            action: hasAvailablePeople && onAddMembers != nil ? EmptyStateComponent.ActionConfiguration(
                title: "Add Members",
                controlSize: .large,
                accessibilityIdentifier: "team.membership.add.members.button",
                accessibilityHint: "Opens sheet to add people to this team",
                handler: onAddMembers!
            ) : nil,
            padding: EdgeInsets(top: DesignTokens.Spacing.xxxl, leading: DesignTokens.Spacing.xxxl, bottom: DesignTokens.Spacing.xxxl, trailing: DesignTokens.Spacing.xxxl),
            accessibilityIdentifier: "team.membership.empty.state"
        )
    }
    
    /// Search empty state for team members
    public static func teamMemberSearchEmpty(searchText: String) -> Self {
        EmptyStateComponent.Configuration(
            iconName: "magnifyingglass",
            title: "No Results",
            titleFont: DesignTokens.Typography.title3,
            message: "No team members match '\(searchText)'",
            padding: EdgeInsets(top: DesignTokens.Spacing.xl, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.xl, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: "team.membership.search.empty"
        )
    }
    
    /// Search empty state for available people to add
    public static func availablePeopleSearchEmpty(searchText: String) -> Self {
        EmptyStateComponent.Configuration(
            iconName: "magnifyingglass",
            title: "No Results", 
            titleFont: DesignTokens.Typography.title3,
            message: "No people match '\(searchText)'",
            padding: EdgeInsets(top: DesignTokens.Spacing.xl, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.xl, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: "add.members.search.empty"
        )
    }
    
    /// All people assigned empty state
    public static func allPeopleAssigned() -> Self {
        EmptyStateComponent.Configuration(
            iconName: "person.3.sequence.fill",
            title: "All People Assigned",
            titleFont: DesignTokens.Typography.title3,
            message: "Everyone is already a member of this team.",
            padding: EdgeInsets(top: DesignTokens.Spacing.xl, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.xl, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: "add.members.all.assigned"
        )
    }

    /// Person activity empty state
    public static func personActivityEmpty() -> Self {
        EmptyStateComponent.Configuration(
            iconName: "clock.badge.questionmark",
            title: "No Activity",
            message: "Add activities to build a timeline of key interactions.",
            style: .card,
            padding: EdgeInsets(top: DesignTokens.Spacing.l, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.l, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: "profile.activity.empty"
        )
    }

    /// Person interests empty state
    public static func personInterestsEmpty() -> Self {
        EmptyStateComponent.Configuration(
            iconName: "sparkles",
            title: "No Interests",
            message: "Add interests to better understand engagement topics.",
            style: .card,
            padding: EdgeInsets(top: DesignTokens.Spacing.l, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.l, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: "profile.interests.empty"
        )
    }

    /// Person relationships empty state
    public static func personRelationshipsEmpty() -> Self {
        EmptyStateComponent.Configuration(
            iconName: "heart.text.square",
            title: "No Relationships",
            message: "Add family or personal relationships to better understand context.",
            style: .card,
            padding: EdgeInsets(top: DesignTokens.Spacing.l, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.l, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: "profile.relationships.empty"
        )
    }

    /// Person employment empty state
    public static func personEmploymentEmpty() -> Self {
        EmptyStateComponent.Configuration(
            iconName: "building.2",
            title: "No Employment History",
            message: "Add past and current companies with roles to build a full timeline.",
            style: .card,
            padding: EdgeInsets(top: DesignTokens.Spacing.l, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.l, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: "profile.employment.empty"
        )
    }

    /// Team composition history empty state
    public static func teamCompositionHistoryEmpty() -> Self {
        EmptyStateComponent.Configuration(
            iconName: "timeline.selection",
            title: "No Membership History",
            message: "This team doesn't have any membership history yet. Add members to start tracking the team's evolution.",
            style: .card,
            padding: EdgeInsets(top: DesignTokens.Spacing.l, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.l, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: "team.composition.history.empty"
        )
    }

    /// Archived teams empty state
    public static func archivedTeamsEmpty() -> Self {
        EmptyStateComponent.Configuration(
            iconName: "archivebox",
            title: "No Archived Teams",
            message: "When you archive teams, they'll appear here where you can restore or permanently delete them.",
            style: .fullFrame,
            accessibilityIdentifier: "archived.teams.empty.state"
        )
    }

    /// Quiet hours empty state
    public static func quietHoursEmpty() -> Self {
        EmptyStateComponent.Configuration(
            iconName: "moon.zzz",
            title: "No quiet hours configured",
            message: "Add quiet hours to prevent notifications during specific times.",
            style: .plain,
            padding: EdgeInsets(top: DesignTokens.Spacing.xl, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.xl, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: "quiet.hours.empty.state"
        )
    }

    /// Person search empty for selection screens
    public static func personSearchEmpty(searchText: String, isSearching: Bool) -> Self {
        let title = isSearching ? "No Results" : "Start Searching"
        let message: String = isSearching
            ? "No people match '\(searchText)'"
            : "Search by name or title to find someone."
        return EmptyStateComponent.Configuration(
            iconName: "magnifyingglass",
            title: title,
            titleFont: DesignTokens.Typography.title3,
            message: message,
            padding: EdgeInsets(top: DesignTokens.Spacing.xl, leading: DesignTokens.Spacing.l, bottom: DesignTokens.Spacing.xl, trailing: DesignTokens.Spacing.l),
            accessibilityIdentifier: "person.search.empty"
        )
    }
}

// MARK: - Style Application

private extension View {
    @ViewBuilder
    func applyCardStyleIfNeeded(_ style: EmptyStateComponent.Style) -> some View {
        switch style {
        case .plain:
            self
        case .card:
            self
                .background(Color.secondary)
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
                .cardShadow()
        case .fullFrame:
            self
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Combined Empty State

/// Special component for showing both no teams and no members simultaneously
public struct CombinedEmptyStateComponent: View {
    public let onAddPerson: () -> Void
    public let onAddTeam: () -> Void
    public let searchText: String

    public init(onAddPerson: @escaping () -> Void, onAddTeam: @escaping () -> Void, searchText: String) {
        self.onAddPerson = onAddPerson
        self.onAddTeam = onAddTeam
        self.searchText = searchText
    }

    public var body: some View {
        VStack(spacing: DesignTokens.Spacing.xxxl) {
            // No Members Section
            EmptyStateComponent(configuration: .noMembers(
                searchText: searchText,
                onAddPerson: onAddPerson
            ))

            // No Teams Section
            EmptyStateComponent(configuration: .noTeams(
                onAddTeam: onAddTeam
            ))

            Spacer()
        }
        .padding(.top, DesignTokens.Spacing.profileTopPadding)
    }
}
