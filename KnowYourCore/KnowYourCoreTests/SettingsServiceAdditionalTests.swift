import Foundation
@testable import KnowYourCore
import Testing

@MainActor
struct SettingsServiceAdditionalTests {
    @Test func settingsPersistenceRoundTrip() async throws {
        let persistence = InMemoryPersistenceService()
        let service = SettingsService(persistenceService: persistence)
        let initial = service.settings
        try await service.saveSettings()
        // Re-import via export/import pipeline
        let dto = AppSettingsDTO(model: initial)
        let encoder = JSONEncoder()
        let data = try encoder.encode(dto)
        try service.importSettings(from: data)
        let after = service.settings
        #expect(after.id == initial.id)
    }
}
