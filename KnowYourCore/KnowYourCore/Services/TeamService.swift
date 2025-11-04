import Foundation
import SwiftUI
import SwiftData
import Combine
import OSLog

/// Service for managing teams and their members using SwiftData
@MainActor
public class TeamService: ObservableObject {
    @Published public var teams: [Team] = []
    @Published public var selectedTeamId: UUID?
    @Published public var membershipLastChanged: Date = Date()
    
    private let container: ModelContainer
    public let context: ModelContext
    private let isInMemory: Bool
    private let logger = Logger(subsystem: "com.knowyourteam", category: "TeamService")
    
    public init(container: ModelContainer) {
        self.container = container
        self.context = container.mainContext
        self.isInMemory = container.configurations.first?.isStoredInMemoryOnly ?? false
        
        // Load initial data if needed
        loadInitialDataIfNeeded()
    }
    
    // MARK: - Team Management
    
    /// Add a new team
    public func addTeam(_ team: Team) {
        context.insert(team)
        do {
            try saveChanges()
        } catch {
            logger.error("Error saving new team: \(error)")
        }
        loadTeams() // Refresh published teams
        
        // If this is the first team, select it
        if selectedTeamId == nil {
            selectedTeamId = team.id
        }
    }
    
    /// Save a team (insert if new, update if existing)
    public func saveTeam(_ team: Team) async throws {
        // For new teams, just insert them
        context.insert(team)
        
        // If this is the first team, select it
        if selectedTeamId == nil {
            selectedTeamId = team.id
        }
        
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
        
        // If we deleted the selected team, select the first available team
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
        
        // If we deleted the selected team, select the first available team
        if selectedTeamId == id {
            selectedTeamId = teams.first?.id
        }
    }
    
    /// Get team by ID
    public func team(for id: UUID) -> Team? {
        teams.first { $0.id == id }
    }
    
    /// Get the currently selected team
    public var selectedTeam: Team? {
        guard let selectedTeamId = selectedTeamId else { return nil }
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
    /// Updates Team.memberIds to include the person.
    public func addPersonToTeam(personId: UUID, teamId: UUID) {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else { return }
        
        // If already a member, ensure consistency and return (idempotent)
        if team.memberIds.contains(personId) {
            // Optionally ensure there is an active membership; if found, nothing to do
            let existingActive = try? context.fetch(FetchDescriptor<TeamMembership>(
                predicate: #Predicate<TeamMembership> { m in
                    m.personId == personId && m.teamId == teamId && m.endDate == nil
                }
            )).first
            if existingActive != nil {
                return
            }
            // Fall through to create a membership record to reflect state if missing
        }
        
        // Prevent duplicate active membership records
        let activeMembershipFetch = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { m in
                m.personId == personId && m.teamId == teamId && m.endDate == nil
            }
        )
        if (try? context.fetch(activeMembershipFetch).first) != nil {
            // Already has an active membership; ensure memberIds contains the person and exit
            do {
                try saveChanges()
            } catch {
                logger.error("Error saving team membership consistency: \(error)")
            }
            loadTeams()
            return
        }
        
        // Create new membership record
        let membership = TeamMembership(
            personId: personId,
            teamId: teamId,
            startDate: Date()
        )
        context.insert(membership)
        
        // Update team's memberIds cache
        team.memberIds.insert(personId)
        team.updateModifiedDate()
        
        do {
            try saveChanges()
        } catch {
            logger.error("Error saving new team membership: \(error)")
        }
        loadTeams() // Refresh published teams so UI updates member list
        membershipLastChanged = Date() // Notify observers of membership change
    }
    
    /// Remove a person from a team and close membership record.
    /// Closes the active TeamMembership by setting endDate = Date().
    public func removePersonFromTeam(personId: UUID, teamId: UUID) {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else { return }
        
        // Close existing membership record
        let membershipFetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.personId == personId && 
                membership.teamId == teamId && 
                membership.endDate == nil
            }
        )
        
        if let activeMembership = try? context.fetch(membershipFetchDescriptor).first {
            activeMembership.closeMembership()
            context.insert(activeMembership)
            
            // Update team's memberIds cache
            team.memberIds.remove(personId)
            team.updateModifiedDate()
        }
        
        do {
            try saveChanges()
        } catch {
            logger.error("Error saving membership closure: \(error)")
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
            
            // Update team's memberIds cache
            team.memberIds.remove(membership.personId)
        }
        
        team.updateModifiedDate()
        
        do {
            try saveChanges()
        } catch {
            logger.error("Error saving membership closures for team deletion: \(error)")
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
        let personIds = Set(memberships.map { $0.personId })
        let personFetchDescriptor = FetchDescriptor<Person>(
            predicate: #Predicate<Person> { person in
                personIds.contains(person.id)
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
        teams.filter { $0.memberIds.contains(personId) }
    }
    
    /// Get member IDs for a specific team
    public func getTeamMembers(teamId: UUID) -> [UUID] {
        let fetchDescriptor = FetchDescriptor<TeamMembership>(
            predicate: #Predicate<TeamMembership> { membership in
                membership.teamId == teamId && membership.endDate == nil
            }
        )
        let memberships = (try? context.fetch(fetchDescriptor)) ?? []
        return memberships.map { $0.personId }
    }
    
    /// Get all teams containing a specific person
    public func teams(for personId: UUID) -> [Team] {
        teams.filter { $0.memberIds.contains(personId) }
    }
    
    /// Count of teams a person belongs to
    public func teamCount(for personId: UUID) -> Int {
        teams(for: personId).count
    }
    
    /// Assign multiple people to a team
    public func assignMembersToTeam(personIds: [UUID], teamId: UUID) {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else { return }
        
        for personId in personIds {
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
                    startDate: Date()
                )
                context.insert(membership)
                
                // Update team's memberIds cache
                team.memberIds.insert(personId)
            }
        }
        
        team.updateModifiedDate()
        
        do {
            try saveChanges()
        } catch {
            logger.error("Error saving member assignments: \(error)")
        }
        loadTeams() // Refresh the published teams array to update member counts
        membershipLastChanged = Date() // Notify observers of membership change
    }
    
    // MARK: - Persistence
    
    private func saveChanges() throws {
        // Always save changes, even for in-memory containers (needed for tests)
        try context.save()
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
        
        do {
            try saveChanges()
        } catch {
            logger.error("Error restoring team: \(error)")
        }
        loadTeams() // Refresh active teams
    }
    
    private func loadInitialDataIfNeeded() {
        // Load teams (no default teams are created automatically)
        loadTeams()
    }
}

// MARK: - Sample Data
public extension TeamService {
    // Sample data helpers removed: use SampleDataProvider.createSampleTeams() instead when needed for previews/tests.
}
