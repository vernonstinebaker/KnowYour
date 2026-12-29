@testable import KnowYourCore
import SwiftData

/// Provides reusable in-memory SwiftData model container for tests.
public enum TestModelContainerFactory {
    @MainActor
    public static func make() throws -> ModelContainer {
        try ModelContainer(
            for: Person.self,
            Team.self,
            TeamMembership.self,
            Relationship.self,
            Interest.self,
            EmploymentCompany.self,
            EmploymentRole.self,
            Activity.self,
            AppSettings.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }
}
