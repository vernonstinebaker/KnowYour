import SwiftData
@testable import KnowYourCore

/// Provides reusable in-memory SwiftData model container for KnowYourTeam tests.
/// Duplicated from core test target because test targets cannot import each other.
/// Keep schema list in sync with TestModelContainerFactory in KnowYourCoreTests.
enum TestModelContainerFactory {
    @MainActor
    static func make() throws -> ModelContainer {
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
