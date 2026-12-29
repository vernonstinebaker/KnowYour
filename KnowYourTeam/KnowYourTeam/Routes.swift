import KnowYourCore
import SwiftUI

/// Navigation routes for the KnowYourTeam app
public enum Route: Hashable, Sendable, Codable {
    case manageTeams
    case personProfile(Person.ID)
    case settings

    public var description: String {
        switch self {
        case .manageTeams:
            "manageTeams"
        case let .personProfile(id):
            "personProfile(\(id))"
        case .settings:
            "settings"
        }
    }
}
