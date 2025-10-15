import SwiftUI
import Combine
import os.log
import KnowYourCore

/// Centralized navigation router for type-safe, cross-platform navigation management
@MainActor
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

    // MARK: - Deep Linking

    /// Handle deep link URL and navigate accordingly
    public func handleDeepLink(_ url: URL) -> Bool {
        guard url.scheme == "knowyour" else { return false }

        let pathComponents = url.pathComponents
        guard pathComponents.count >= 2 else { return false }

        let routeType = pathComponents[1] // e.g., "person", "team"

        switch routeType {
        case "person":
            if pathComponents.count >= 3,
               let personId = UUID(uuidString: pathComponents[2]) {
                navigate(to: .personProfile(personId))
                logger.info("Handled deep link to person: \(personId)")
                return true
            }
        case "team":
            if pathComponents.count >= 3,
               let teamId = UUID(uuidString: pathComponents[2]) {
                // For now, navigate to team management - could be expanded to specific team view
                navigate(to: .manageTeams)
                logger.info("Handled deep link to team: \(teamId)")
                return true
            }
        case "addPerson":
            navigate(to: .addPerson)
            logger.info("Handled deep link to add person")
            return true
        case "addTeam":
            navigate(to: .addTeam)
            logger.info("Handled deep link to add team")
            return true
        case "settings":
            navigate(to: .settings)
            logger.info("Handled deep link to settings")
            return true
        default:
            break
        }

        logger.warning("Unhandled deep link: \(url)")
        return false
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
        logger.info("showTeamManagement called")
        navigate(to: .manageTeams)
    }

    /// Navigate to add person
    public func showAddPerson() {
        logger.info("showAddPerson called")
        navigate(to: .addPerson)
    }

    /// Navigate to add team
    public func showAddTeam() {
        logger.info("showAddTeam called")
        navigate(to: .addTeam)
    }

    /// Navigate to settings
    public func showSettings() {
        navigate(to: .settings)
    }
}