import SwiftUI
import Combine
import os.log

/// Navigation routes for the KnowYourTeam app
public enum Route: Hashable, Sendable {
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

/// Centralized navigation router for type-safe, cross-platform navigation management
public final class Router: ObservableObject {
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "Router")

    /// Navigation path managed by this router
    @Published public var path: NavigationPath = NavigationPath()

    /// Public initializer
    public init() {}

    // MARK: - Navigation Methods

    /// Navigate to a specific route
    public func navigate(to route: Route) {
        logger.info("Navigating to: \(route.description)")
        path.append(route)
    }

    /// Navigate back one level
    public func navigateBack() {
        if !path.isEmpty {
            logger.info("Navigating back")
            path.removeLast()
        }
    }

    /// Navigate to root (clear all navigation)
    public func navigateToRoot() {
        if !path.isEmpty {
            logger.info("Navigating to root")
            path.removeLast(path.count)
        }
    }

    /// Replace current route with new route
    public func replaceCurrent(with route: Route) {
        if !path.isEmpty {
            path.removeLast()
        }
        navigate(to: route)
    }

    // MARK: - Convenience Methods

    /// Navigate to person profile
    public func showPersonProfile(_ person: Person) {
        navigate(to: .personProfile(person.id))
    }

    /// Navigate to person profile by ID
    public func showPersonProfileId(_ personId: Person.ID) {
        navigate(to: .personProfile(personId))
    }

    /// Navigate to team management
    public func showTeamManagement() {
        navigate(to: .manageTeams)
    }

    /// Navigate to add person
    public func showAddPerson() {
        navigate(to: .addPerson)
    }

    /// Navigate to add team
    public func showAddTeam() {
        navigate(to: .addTeam)
    }

    /// Navigate to settings
    public func showSettings() {
        navigate(to: .settings)
    }
}