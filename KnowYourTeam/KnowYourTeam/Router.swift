import KnowYourCore
import Observation
import os.log
import SwiftUI

/// Centralized navigation router for type-safe, cross-platform navigation management
@MainActor
@Observable
public final class Router {
    @ObservationIgnored private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "Router")

    /// Sheets that can be presented
    public enum Sheet: Identifiable, Hashable {
        case addPerson(teamId: UUID?)
        case addTeam

        public var id: Self { self }
    }

    /// Navigation path managed by this router
    public var path: NavigationPath = .init()

    /// The sheet to be presented
    public var presentedSheet: Sheet?

    /// Command center for imperative actions
    @ObservationIgnored private weak var commandCenter: CommandCenter?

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

    // MARK: - Deep Linking

    /// Handle deep link URL and navigate accordingly
    public func handleDeepLink(_ url: URL) -> Bool {
        guard url.scheme == "knowyour" else { return false }

        let pathComponents = url.pathComponents
        guard pathComponents.count >= 2 else { return false }

        let routeType = pathComponents[1] // e.g., "person", "team"

        switch routeType {
        case "person":
            if
                pathComponents.count >= 3,
                let personId = UUID(uuidString: pathComponents[2])
            {
                navigate(to: .personProfile(personId))
                logger.info("Handled deep link to person: \(personId)")
                return true
            }
        case "team":
            if
                pathComponents.count >= 3,
                let teamId = UUID(uuidString: pathComponents[2])
            {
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

    /// Navigate to person profile
    public func showPersonProfile(_ person: Person) {
        navigate(to: .personProfile(person.id))
    }
}
