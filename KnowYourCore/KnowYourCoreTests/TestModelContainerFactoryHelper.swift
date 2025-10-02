import SwiftData
@testable import KnowYourCore

/// Provides reusable in-memory SwiftData model container for tests.
enum TestModelContainerFactory {
    static func make() throws -> ModelContainer {
        try ModelContainer(for: Person.self, Team.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }
}
