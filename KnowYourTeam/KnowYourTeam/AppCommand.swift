import Foundation

/// Commands that can be triggered from external sources (menu bar, notifications, etc.)
/// to navigate or perform actions in the app.
enum AppCommand: Equatable {
    case openPerson(id: UUID)
    case addPerson
    case addTeam
    case manageTeams
    case settings
}
