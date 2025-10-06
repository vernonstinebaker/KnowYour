import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct QuietHoursPickerViewTests {
    @Test @MainActor
    func testQuietHoursPickerViewEmptyState() async throws {
        let settingsService = makeMockSettingsService(withRanges: [])
        let view = QuietHoursPickerView(settingsService: settingsService)

        let hash = SnapshotHelper.hash(view)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(view)
        #expect(text.contains("No quiet hours configured"))
        #expect(text.contains("Add Quiet Hours"))
    }

    @Test @MainActor
    func testQuietHoursPickerViewWithRanges() async throws {
        let ranges = [
            // Use same-day end at 24:00 to avoid cross-midnight splitting in UI
            QuietHoursRange(id: UUID(), startHour: 22, startMinute: 0, endHour: 24, endMinute: 0, isEnabled: true, label: "Sleep Hours"),
            QuietHoursRange(id: UUID(), startHour: 12, startMinute: 0, endHour: 13, endMinute: 0, isEnabled: false, label: "Lunch Break")
        ]
        let settingsService = makeMockSettingsService(withRanges: ranges)
        let view = QuietHoursPickerView(settingsService: settingsService)

        let hash = SnapshotHelper.hash(view)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(view)
        #expect(text.contains("Sleep Hours"))
        #expect(text.contains("22:00 - 24:00"))
        #expect(text.contains("Lunch Break"))
        #expect(text.contains("12:00 - 13:00"))
    }

    @Test @MainActor
    func testQuietHoursPickerViewAccessibility() async throws {
        let ranges = [
            QuietHoursRange(id: UUID(), startHour: 12, startMinute: 0, endHour: 13, endMinute: 0, isEnabled: true, label: "Lunch Break")
        ]
        let settingsService = makeMockSettingsService(withRanges: ranges)
        let view = QuietHoursPickerView(settingsService: settingsService)

        let text = SnapshotHelper.snapshot(view)
        #expect(text.contains("quiet.hours.add.button"))
        #expect(text.contains("quiet.hours.range."))
    }

    // MARK: - Helper Methods

    @MainActor
    private func makeMockSettingsService(withRanges ranges: [QuietHoursRange]) -> SettingsService {
        class MockPersistenceService: PersistenceManaging {
            let testRanges: [QuietHoursRange]

            init(ranges: [QuietHoursRange]) {
                self.testRanges = ranges
            }

            func loadSettings() async throws -> AppSettings {
                var settings = AppSettings()
                settings.notificationSettings.quietHoursRanges = testRanges
                return settings
            }

            func saveSettings(_ settings: AppSettings) async throws {}
            func fetchAllPeople() async throws -> [Person] { [] }
            func fetchPerson(withId id: UUID) async throws -> Person? { nil }
            func savePerson(_ person: Person) async throws {}
            func deletePerson(withId id: UUID) async throws {}
        }

        return SettingsService(persistenceService: MockPersistenceService(ranges: ranges))
    }
}
