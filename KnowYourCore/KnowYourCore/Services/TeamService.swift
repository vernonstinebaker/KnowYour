import Foundation
import Combine
import SwiftData

/// Service for managing teams and their members using SwiftData
@MainActor public class TeamService: ObservableObject {
    @Published public var teams: [Team] = []
    @Published public var selectedTeamId: UUID?
    
    private let container: ModelContainer
    private let context: ModelContext
    
    public init(container: ModelContainer) {
        self.container = container
        self.context = container.mainContext
        
        // Load initial data if needed
        loadInitialDataIfNeeded()
    }
    
    // MARK: - Team Management
    
    /// Add a new team
    public func addTeam(_ team: Team) {
        context.insert(team)
        saveChanges()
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
        
        try context.save()
        loadTeams() // Refresh the published teams array
    }

    /// Update an existing team
    public func updateTeam(_ team: Team) {
        team.updateModifiedDate()
        saveChanges()
    }
    
    /// Delete a team
    public func deleteTeam(id: UUID) {
        guard let teamToDelete = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == id })).first else { return }
        context.delete(teamToDelete)
        saveChanges()
        
        // Refresh the teams array
        loadTeams()
        
        // If we deleted the selected team, select the first available team
        if selectedTeamId == id {
            selectedTeamId = teams.first?.id
        }
    }
    
    /// Show confirmation dialog for team deletion
    public func confirmDeleteTeam(id: UUID) async throws {
        guard let teamToDelete = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == id })).first else { return }
        
        // Here you would typically present a confirmation dialog
        // For now, we'll just proceed with deletion
        context.delete(teamToDelete)
        saveChanges()
        
        // Refresh the teams array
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
    
    /// Add a person to a team
    public func addPersonToTeam(personId: UUID, teamId: UUID) {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else { return }
        team.addMember(personId)
        saveChanges()
    }
    
    /// Remove a person from a team
    public func removePersonFromTeam(personId: UUID, teamId: UUID) {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else { return }
        team.removeMember(personId)
        saveChanges()
    }
    
    /// Get teams that contain a specific person
    public func teams(containing personId: UUID) -> [Team] {
        teams.filter { $0.memberIds.contains(personId) }
    }
    
    /// Get member IDs for a specific team
    public func getTeamMembers(teamId: UUID) -> [UUID] {
        guard let team = team(for: teamId) else { return [] }
        return Array(team.memberIds)
    }
    
    /// Assign multiple people to a team
    public func assignMembersToTeam(personIds: [UUID], teamId: UUID) {
        guard let team = try? context.fetch(FetchDescriptor<Team>(predicate: #Predicate { $0.id == teamId })).first else { return }
        
        for personId in personIds {
            team.addMember(personId)
        }
        
        saveChanges()
        loadTeams() // Refresh the published teams array to update member counts
    }
    
    // MARK: - Persistence
    
    private func saveChanges() {
        do {
            try context.save()
        } catch {
            // Log error using proper logging mechanism in production
        }
    }
    
    private func loadTeams() {
        let fetchDescriptor = FetchDescriptor<Team>(sortBy: [SortDescriptor(\.createdDate, order: .forward)])
        teams = (try? context.fetch(fetchDescriptor)) ?? []
    }
    
    private func loadInitialDataIfNeeded() {
        // Load teams (no default teams are created automatically)
        loadTeams()
    }
}

// MARK: - Sample Data
public extension TeamService {
    static let shared = TeamService(container: try! ModelContainer(for: Team.self))
    
    /// Create sample teams for previews and testing
    static func createSampleTeams() -> [Team] {
        [
            Team(name: "Engineering", teamDescription: "Software development and technical innovation", color: .blue),
            Team(name: "Product", teamDescription: "Product strategy and user experience", color: .green),
            Team(name: "Design", teamDescription: "Creative design and brand experience", color: .purple),
            Team(name: "Marketing", teamDescription: "Growth, marketing, and customer acquisition", color: .orange),
            Team(name: "Operations", teamDescription: "Business operations and support", color: .red)
        ]
    }
}
