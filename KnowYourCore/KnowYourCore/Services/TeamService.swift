import Foundation
import Observation
import OSLog
import SwiftData
import SwiftUI

/// Service for managing teams and their members using SwiftData
@MainActor
@Observable
public class TeamService {
    public var teams: [Team] = []
    public var selectedTeamId: UUID?
    public var membershipLastChanged: Date = .init()

    @ObservationIgnored private let container: ModelContainer
    @ObservationIgnored public let context: ModelContext
    @ObservationIgnored private let isInMemory: Bool
    @ObservationIgnored private let logger = Logger(subsystem: "plus.agility.knowyourteam", category: "TeamService")
    @ObservationIgnored private nonisolated(unsafe) var personDeletionObserver: NSObjectProtocol?

    public init(container: ModelContainer) {
        self.container = container
        context = container.mainContext
        isInMemory = container.configurations.first?.isStoredInMemoryOnly ?? false

        // Load initial data if needed
        loadInitialDataIfNeeded()
        setupObservers()
    }

    // MARK: - Team Management

    /// Add a new team
    public func addTeam(_ team: Team) -> Team {
        context.insert(team)
        do {
            try saveChanges()
        } catch {
            logger.error("Error saving new team: \(error)")
        }
        loadTeams() // Refresh published teams
        if selectedTeamId == nil {
            selectedTeamId = team.id
        }
        return team
    }

    /// Save a team (insert if new, update if existing)
    public func saveTeam(_ team: Team) async throws {
        // For new teams, just insert them
        context.insert(team)

        try saveChanges()
        loadTeams() // Refresh the published teams array
    }

    /// Update an existing team
    public func updateTeam(_ team: Team) {
        team.updateModifiedDate()
        do {
            try saveChanges()
        } catch {
            logger.error("Error updating team: \(error)")
        }
    }

    /// Delete a team (hard delete - use softDeleteTeam for soft delete)
    public func deleteTeam(id: UUID) {
        guard let teamToDelete = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == id })).first else { return }

        // Close all membership records for this team first
        closeAllMembershipsForTeam(teamId: id)

        // Then delete the team
        context.delete(teamToDelete)
        do {
            try saveChanges()
        } catch {
            logger.error("Error deleting team: \(error)")
        }

        // Refresh the teams array
        loadTeams()

        // If we deleted the selected team, select another one
        if selectedTeamId == id {
            selectedTeamId = teams.first?.id
        }
    }

    /// Soft delete a team (preserves data for history)
    public func softDeleteTeam(id: UUID) {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == id })).first else { return }

        // Close all membership records for this team first
        closeAllMembershipsForTeam(teamId: id)

        // Mark team as deleted
        team.isDeleted = true
        team.deletedDate = Date()
        team.updateModifiedDate()

        do {
            try saveChanges()
        } catch {
            logger.error("Error soft deleting team: \(error)")
        }

        // Refresh the teams array (will exclude soft deleted teams)
        loadTeams()

        // If we deleted the selected team, reset to All Teams
        if selectedTeamId == id {
            selectedTeamId = nil
        }

        // Sanitize selection if it points at a non-existent team
        if let currentId = selectedTeamId, !teams.contains(where: { $0.id == currentId }) {
            selectedTeamId = nil
        }
    }

    /// Get team by ID
    public func team(for id: UUID) -> Team? {
        // Fetch directly from context to include archived teams
        try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == id })).first
    }

    /// Get the currently selected team
    public var selectedTeam: Team? {
        guard let selectedTeamId else { return nil }
        return team(for: selectedTeamId)
    }

    /// Select a team
    public func selectTeam(id: UUID?) {
        selectedTeamId = id
    }

    // MARK: - Member Management

    /// Add a person to a team and create membership record (idempotent).
    /// Creates a new TeamMembership with startDate = Date() and isActive = true.
    /// If person is already an active member, does nothing.
    public func addPersonToTeam(personId: UUID, teamId: UUID) throws {
        guard var team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else {
            throw TeamServiceError.teamNotFound(teamId)
        }

        guard (try? context
            .fetch(FetchDescriptor<Person>(predicate: #Predicate { $0.id == personId && $0.isDeleted == false }))
            .first) != nil else
        {
            throw TeamServiceError.personNotFound(personId)
        }

        let activeMembershipFetch = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.personId == personId && membership.teamId == teamId && membership.endDate == nil
            }
        )
        if (try? context.fetch(activeMembershipFetch).first) != nil {
            return // Already a member, no new history record needed
        }

        let membership = TeamMembership(
            personId: personId,
            teamId: teamId,
            startDate: Date(),
            team: team
        )
        context.insert(membership)

        team.updateModifiedDate()

        do {
            try saveChanges()
        } catch {
            logger.error("Error saving new team membership: \(error)")
            throw TeamServiceError.membershipSaveFailed(error.localizedDescription)
        }

        guard let refreshed = try context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else {
            throw TeamServiceError.teamNotFound(teamId)
        }
        team = refreshed

        loadTeams()
        membershipLastChanged = Date()
    }

    /// Remove a person from a team and close membership record.
    /// Closes the active TeamMembership by setting endDate = Date().
    public func removePersonFromTeam(personId: UUID, teamId: UUID) throws {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else {
            throw TeamServiceError.teamNotFound(teamId)
        }

        // Validate person exists
        let personExists = (try? context.fetch(FetchDescriptor<Person>(predicate: #Predicate { $0.id == personId }))
            .first) != nil
        if !personExists {
            throw TeamServiceError.personNotFound(personId)
        }

        // Check if person is actually a member
        // Check for active membership instead of memberIds
        let activeMembershipFetch = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { m in
                m.personId == personId && m.teamId == teamId && m.endDate == nil
            }
        )
        if (try? context.fetch(activeMembershipFetch).first) == nil {
            throw TeamServiceError.personNotMember(personId, teamId)
        }

        // Close existing membership record
        let membershipFetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.personId == personId &&
                    membership.teamId == teamId &&
                    membership.endDate == nil
            }
        )

        guard let activeMembership = try? context.fetch(membershipFetchDescriptor).first else {
            throw TeamServiceError.noActiveMembership(personId, teamId)
        }

        activeMembership.closeMembership()
        context.insert(activeMembership)

        team.updateModifiedDate()

        do {
            try saveChanges()
        } catch {
            logger.error("Error saving membership closure: \(error)")
            throw TeamServiceError.membershipSaveFailed(error.localizedDescription)
        }
        loadTeams() // Refresh published teams so UI updates member list
        membershipLastChanged = Date() // Notify observers of membership change
    }

    /// Close all membership records for a team when team is deleted
    public func closeAllMembershipsForTeam(teamId: UUID) {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else { return }

        let membershipFetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.teamId == teamId && membership.endDate == nil
            }
        )

        let activeMemberships = (try? context.fetch(membershipFetchDescriptor)) ?? []
        for membership in activeMemberships {
            membership.closeMembership()
        }

        team.updateModifiedDate()

        do {
            try saveChanges()
        } catch {
            logger.error("Error saving membership closures for team deletion: \(error)")
        }
        membershipLastChanged = Date() // Notify observers of membership change
    }

    /// Remove all membership records for a team (used when hard deleting)
    private func removeAllMemberships(forTeamId teamId: UUID) {
        let membershipFetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.teamId == teamId
            }
        )
        let memberships = (try? context.fetch(membershipFetchDescriptor)) ?? []
        for membership in memberships {
            context.delete(membership)
        }
    }

    /// Remove all membership records for a deleted person
    private func removeAllMemberships(forPersonId personId: UUID) {
        let membershipFetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.personId == personId
            }
        )
        let memberships = (try? context.fetch(membershipFetchDescriptor)) ?? []
        for membership in memberships {
            context.delete(membership)
        }
        do {
            try saveChanges()
        } catch {
            logger.error("Error removing memberships for deleted person: \(error)")
        }
        membershipLastChanged = Date()
    }

    /// Reopen all membership records for a team when team is restored
    public func reopenAllMembershipsForTeam(teamId: UUID) {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else { return }

        let membershipFetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.teamId == teamId && membership.endDate != nil
            }
        )

        let closedMemberships = (try? context.fetch(membershipFetchDescriptor)) ?? []
        for membership in closedMemberships {
            membership.endDate = nil // Reopen the membership
        }

        team.updateModifiedDate()

        do {
            try saveChanges()
        } catch {
            logger.error("Error saving membership reopenings for team restoration: \(error)")
        }
        membershipLastChanged = Date() // Notify observers of membership change
    }

    /// Get all membership records (for analytics/history)
    public func getMembershipHistory() -> [TeamMembership] {
        let fetchDescriptor = FetchDescriptor<TeamMembership>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return (try? context.fetch(fetchDescriptor)) ?? []
    }

    public func getActiveMembershipsForPerson(_ personId: UUID) -> [TeamMembership] {
        let fetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.personId == personId && membership.endDate == nil
            },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return (try? context.fetch(fetchDescriptor)) ?? []
    }

    /// Get complete team membership history for a person (all memberships, active and inactive).
    /// Returns all TeamMembership records for the person, sorted by startDate descending.
    public func getTeamMembershipHistory(for personId: UUID) -> [TeamMembership] {
        let fetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.personId == personId
            },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return (try? context.fetch(fetchDescriptor)) ?? []
    }

    /// Get team membership history enriched with team information
    public func getEnrichedTeamHistory(for personId: UUID) -> [(membership: TeamMembership, team: Team?)] {
        let memberships = getTeamMembershipHistory(for: personId)
        return memberships.map { membership in
            let team = self.team(for: membership.teamId)
            return (membership: membership, team: team)
        }
    }

    /// Get all membership records for a team, enriched with person information
    public func getEnrichedTeamMembershipHistory(for teamId: UUID) -> [(membership: TeamMembership, person: Person?)] {
        let fetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.teamId == teamId
            },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        let memberships = (try? context.fetch(fetchDescriptor)) ?? []

        // Get all people in a single fetch for better performance
        // Include soft-deleted persons to preserve membership history
        let personIds = Set(memberships.map(\.personId))
        let personFetchDescriptor = FetchDescriptor<Person>(
            predicate: #Predicate<Person> { person in
                personIds.contains(person.id) // Include both active and soft-deleted persons
            }
        )
        let people = (try? context.fetch(personFetchDescriptor)) ?? []
        let peopleById = Dictionary(uniqueKeysWithValues: people.map { ($0.id, $0) })

        return memberships.map { membership in
            let person = peopleById[membership.personId]
            return (membership: membership, person: person)
        }
    }

    /// Get current teams for a person using membership records (more reliable than Team.memberIds)
    public func getCurrentTeams(for personId: UUID) -> [Team] {
        let activeMemberships = getActiveMembershipsForPerson(personId)
        return activeMemberships.compactMap { membership in
            self.team(for: membership.teamId)
        }
    }

    /// Get teams that contain a specific person
    public func teams(containing personId: UUID) -> [Team] {
        getCurrentTeams(for: personId)
    }

    /// Get member IDs for a specific team
    public func getTeamMembers(teamId: UUID) -> [UUID] {
        let fetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.teamId == teamId && membership.endDate == nil
            }
        )
        let memberships = (try? context.fetch(fetchDescriptor)) ?? []
        var memberIds: [UUID] = []
        for membership in memberships {
            let personId = membership.personId
            if
                let person = try? context.fetch(FetchDescriptor<Person>(predicate: #Predicate { $0.id == personId }))
                    .first,
                !person.isDeleted
            {
                memberIds.append(personId)
            }
        }
        return memberIds
    }

    /// Get all teams containing a specific person
    public func teams(for personId: UUID) -> [Team] {
        getCurrentTeams(for: personId)
    }

    /// Count of teams a person belongs to
    public func teamCount(for personId: UUID) -> Int {
        teams(for: personId).count
    }

    /// Assign multiple people to a team
    public func assignMembersToTeam(personIds: [UUID], teamId: UUID) throws {
        guard var team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else {
            throw TeamServiceError.teamNotFound(teamId)
        }

        for personId in personIds {
            // Validate person exists
            let personExists = (try? context.fetch(FetchDescriptor<Person>(predicate: #Predicate { $0.id == personId }))
                .first) != nil
            if !personExists {
                throw TeamServiceError.personNotFound(personId)
            }

            // Create membership record if not already exists
            let activeMembershipFetch = FetchDescriptor<TeamMembership>(
                predicate: #Predicate<TeamMembership> { m in
                    m.personId == personId && m.teamId == teamId && m.endDate == nil
                }
            )
            if (try? context.fetch(activeMembershipFetch).first) == nil {
                // Create new membership record
                let membership = TeamMembership(
                    personId: personId,
                    teamId: teamId,
                    startDate: Date(),
                    team: team // Set the inverse relationship
                )
                context.insert(membership)
            }
        }

        team.updateModifiedDate()

        do {
            try context.save() // Explicitly save the context
        } catch {
            logger.error("Error saving member assignments: \(error)")
            throw TeamServiceError.membershipSaveFailed(error.localizedDescription)
        }

        // Re-fetch the team to ensure its relationships are fully updated from the context
        guard let refreshed = try context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else {
            throw TeamServiceError.teamNotFound(teamId)
        }
        team = refreshed

        loadTeams() // Refresh published teams so UI updates member list
        membershipLastChanged = Date() // Notify observers of membership change
    }

    // MARK: - Persistence

    private func setupObservers() {
        personDeletionObserver = NotificationCenter.default.addObserver(
            forName: .personDeleted,
            object: nil,
            queue: OperationQueue.main
        ) { [weak self] notification in
            guard let personId = notification.userInfo?["personId"] as? UUID else { return }
            MainActor.assumeIsolated {
                self?.handlePersonDeletion(personId: personId)
            }
        }
    }

    private func handlePersonDeletion(personId: UUID) {
        removeAllMemberships(forPersonId: personId)
        loadTeams()
    }

    private func saveChanges() throws {
        // Always save changes, even for in-memory containers (needed for tests)
        try context.save()
    }

    deinit {
        if let observer = personDeletionObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    public func loadTeams() {
        let fetchDescriptor = FetchDescriptor<Team>(
            predicate: #Predicate { team in
                team.isDeleted == false
            },
            sortBy: [SortDescriptor(\.createdDate, order: .forward)]
        )
        teams = (try? context.fetch(fetchDescriptor)) ?? []
    }

    /// Get archived teams
    public func getArchivedTeams() -> [Team] {
        let fetchDescriptor = FetchDescriptor<Team>(
            predicate: #Predicate { team in
                team.isDeleted == true
            },
            sortBy: [SortDescriptor(\.deletedDate, order: .reverse)]
        )
        return (try? context.fetch(fetchDescriptor)) ?? []
    }

    /// Restore an archived team
    public func restoreTeam(id: UUID) {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == id })).first else { return }

        team.isDeleted = false
        team.deletedDate = nil
        team.updateModifiedDate()

        // Reopen all memberships that were closed when the team was archived
        reopenAllMembershipsForTeam(teamId: id)

        do {
            try saveChanges()
        } catch {
            logger.error("Error restoring team: \(error)")
        }
        loadTeams() // Refresh active teams
        membershipLastChanged = Date() // Notify observers of membership change
    }

    private func loadInitialDataIfNeeded() {
        // Load teams (no default teams are created automatically)
        loadTeams()
    }
}

/// Errors that can occur during team service operations
public enum TeamServiceError: LocalizedError, Equatable {
    case teamNotFound(UUID)
    case personNotFound(UUID)
    case personNotMember(UUID, UUID) // personId, teamId
    case noActiveMembership(UUID, UUID) // personId, teamId
    case membershipSaveFailed(String)

    public var errorDescription: String? {
        switch self {
        case let .teamNotFound(teamId):
            "Team with ID \(teamId) not found."
        case let .personNotFound(personId):
            "Person with ID \(personId) not found."
        case let .personNotMember(personId, teamId):
            "Person \(personId) is not a member of team \(teamId)."
        case let .noActiveMembership(personId, teamId):
            "No active membership found for person \(personId) in team \(teamId)."
        case let .membershipSaveFailed(message):
            "Failed to save membership changes: \(message)"
        }
    }

    public var recoverySuggestion: String? {
        switch self {
        case .teamNotFound, .personNotFound:
            "Please ensure the team and person exist before performing this operation."
        case .personNotMember:
            "The person must be a member of the team before they can be removed."
        case .noActiveMembership:
            "Check that the person has an active membership in the team."
        case .membershipSaveFailed:
            "Try the operation again. If the problem persists, restart the app."
        }
    }

    public static func == (lhs: TeamServiceError, rhs: TeamServiceError) -> Bool {
        switch (lhs, rhs) {
        case let (.teamNotFound(l), .teamNotFound(r)): l == r
        case let (.personNotFound(l), .personNotFound(r)): l == r
        case let (.personNotMember(lp, lt), .personNotMember(rp, rt)): lp == rp && lt == rt
        case let (.noActiveMembership(lp, lt), .noActiveMembership(rp, rt)): lp == rp && lt == rt
        case let (.membershipSaveFailed(l), .membershipSaveFailed(r)): l == r
        default: false
        }
    }
}

// MARK: - Sample Data

public extension TeamService {
    // Sample data helpers removed: use SampleDataProvider.createSampleTeams() instead when needed for previews/tests.
}
