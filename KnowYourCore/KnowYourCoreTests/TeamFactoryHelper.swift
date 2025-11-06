import Foundation
@testable import KnowYourCore

/// Utilities to create teams and optionally seed member relationships for membership integrity tests.
enum TeamFactory {
    static func make(name: String = "Team", color: TeamColor = .blue) -> Team {
        let team = Team(name: name, color: color)
        return team
    }
    
    /// Create a team and add members explicitly using TeamMembership records
    static func makeWithMembers(name: String = "Team", color: TeamColor = .blue, personIds: [UUID], teamService: TeamService) throws -> Team {
        let team = Team(name: name, color: color)
        teamService.addTeam(team)
        
        // Create explicit TeamMembership records
        for personId in personIds {
            try teamService.addPersonToTeam(personId: personId, teamId: team.id)
        }
        
        return team
    }
}

// Backward-compatible helpers for legacy tests referencing TeamFactoryHelper
enum TeamFactoryHelper {
    static func createTeam(name: String = "Team", color: TeamColor = .blue) -> Team {
        TeamFactory.make(name: name, color: color)
    }
}
