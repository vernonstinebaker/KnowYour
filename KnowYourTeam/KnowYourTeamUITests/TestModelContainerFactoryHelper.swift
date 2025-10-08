import SwiftData
@testable import KnowYourCore

/// Provides an in-memory SwiftData ModelContainer for UI tests that exercise persistence-backed flows.
/// Duplicated from the unit-test target (test targets cannot depend on each other); keep the schema list in sync.
enum TestModelContainerFactory {
    @MainActor
    static func make() throws -> ModelContainer {
        try ModelContainer(
            for: Person.self,
                 Team.self,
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
