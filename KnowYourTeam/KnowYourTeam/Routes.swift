import SwiftUI
import KnowYourCore

/// Navigation routes for the KnowYourTeam app
public enum Route: Hashable, Sendable, Codable {
    case manageTeams
    case personProfile(Person.ID)
    case addPerson
    case addTeam
    case settings

    var description: String {
        switch self {
        case .manageTeams: return "manageTeams"
        case .personProfile(let personId): return "personProfile(\(personId))"
        case .addPerson: return "addPerson"
        case .addTeam: return "addTeam"
        case .settings: return "settings"
        }
    }
}