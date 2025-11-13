import SwiftUI
import Combine
import os.log
import KnowYourCore

/// Centralized navigation router for type-safe, cross-platform navigation management
@MainActor
public final class Router: ObservableObject {
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "Router")

    /// Sheets that can be presented
        public enum Sheet: Identifiable, Hashable {
        case addPerson(teamId: UUID?)
        case addTeam

        public var id: Self { self }
    }

    /// Navigation path managed by this router
    @Published public var path: NavigationPath = NavigationPath()

    /// The sheet to be presented
    @Published public var presentedSheet: Sheet?

    /// Command center for imperative actions
    private weak var commandCenter: CommandCenter?

    /// Public initializer
    init(commandCenter: CommandCenter? = nil) {
        self.commandCenter = commandCenter
    }

    // MARK: - Navigation Methods

    /// Navigate to a specific route
    public func navigate(to route: Route) {
        logger.info("Navigating to: \(route.description)")
        logger.info("Current path count: \(self.path.count)")
        path.append(route)
        logger.info("New path count: \(self.path.count)")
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
            commandCenter?.latestCommand = .addPerson
            logger.info("Handled deep link to add person")
            return true
        case "addTeam":
            commandCenter?.latestCommand = .addTeam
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

    /// Show add person sheet for an optional team context
    public func showAddPerson(for teamId: UUID? = nil) {
        logger.info("showAddPerson called for teamId: \(teamId?.uuidString ?? "nil")")
        presentedSheet = .addPerson(teamId: teamId)
    }

    /// Show add team sheet
    public func showAddTeam() {
        logger.info("showAddTeam called")
        presentedSheet = .addTeam
    }

    /// Navigate to settings
    public func showSettings() {
        navigate(to: .settings)
    }
}
