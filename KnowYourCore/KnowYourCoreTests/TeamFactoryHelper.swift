import Foundation
@testable import KnowYourCore

/// Utilities to create teams and optionally seed member relationships for membership integrity tests.
enum TeamFactory {
    static func make(name: String = "Team", color: TeamColor = .blue, members: [UUID] = []) -> Team {
        let team = Team(name: name, color: color)
        for id in members { team.addMember(id) }
        return team
    }
}
