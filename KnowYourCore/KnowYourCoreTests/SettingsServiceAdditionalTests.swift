import Foundation
import Testing
@testable import KnowYourCore

@MainActor
struct SettingsServiceAdditionalTests {
    @Test func testSettingsPersistenceRoundTrip() async throws {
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
