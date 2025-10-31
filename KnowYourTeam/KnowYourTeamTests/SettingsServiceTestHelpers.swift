import Foundation
import Testing
@testable import KnowYourCore

/// Test utilities for SettingsService testing
/// Moved from UI tests to unit tests as these are model/service level helpers
enum SettingsServiceTestHelpers {
    
    /// Creates a SettingsService with mocked persistence service containing specific quiet hours ranges
    @MainActor
    static func makeSettingsService(withRanges ranges: [QuietHoursRange]) -> SettingsService {
        class MockPersistenceService: PersistenceManaging {
            let testRanges: [QuietHoursRange]
            init(ranges: [QuietHoursRange]) { self.testRanges = ranges }
            
            func loadSettings() async throws -> AppSettings {
                let settings = AppSettings()
                let modified = settings
                modified.notificationSettings.quietHoursRanges = testRanges
                return modified
            }
            
            func saveSettings(_ settings: AppSettings) async throws {}
            func fetchAllPeople() async throws -> [Person] { [] }
            func fetchPerson(withId id: UUID) async throws -> Person? { nil }
            func savePerson(_ person: Person) async throws {}
            func deletePerson(withId id: UUID) async throws {}
        }
        return SettingsService(persistenceService: MockPersistenceService(ranges: ranges))
    }
    
    /// Creates a SettingsService with mocked persistence service containing specific quiet hours windows
    @MainActor
    static func makeSettingsService(withWindows windows: [QuietHoursWindow]) -> SettingsService {
        class MockPersistenceService: PersistenceManaging {
            let testWindows: [QuietHoursWindow]
            init(windows: [QuietHoursWindow]) { self.testWindows = windows }
            
            func loadSettings() async throws -> AppSettings {
                let settings = AppSettings()
                let modified = settings
                modified.notificationSettings.quietHoursWindows = testWindows
                return modified
            }
            
            func saveSettings(_ settings: AppSettings) async throws {}
            func fetchAllPeople() async throws -> [Person] { [] }
            func fetchPerson(withId id: UUID) async throws -> Person? { nil }
            func savePerson(_ person: Person) async throws {}
            func deletePerson(withId id: UUID) async throws {}
        }
        return SettingsService(persistenceService: MockPersistenceService(windows: windows))
    }
}