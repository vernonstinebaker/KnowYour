import SwiftUI
import KnowYourCore

/// Navigation routes for the KnowYourTeam app
public enum Route: Hashable, Sendable, Codable {
    case manageTeams
    case personProfile(Person.ID)
    case settings

    public var description: String {
        switch self {
        case .manageTeams:
            return "manageTeams"
        case .personProfile(let id):
            return "personProfile(\(id))"
        case .settings:
            return "settings"
        }
    }
}
