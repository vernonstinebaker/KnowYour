import Observation
import SwiftUI

/// Central hub for handling imperative navigation commands from external sources
/// (menu bar, notifications, etc.) using a type-safe observable pattern.
@MainActor
@Observable
final class CommandCenter {
    /// The latest command to be processed. Set this to trigger navigation.
    var latestCommand: AppCommand?

    /// Process a command by setting it as the latest command.
    func send(_ command: AppCommand) {
        latestCommand = command
    }

    /// Clear the latest command after processing.
    func clear() {
        latestCommand = nil
    }
}
