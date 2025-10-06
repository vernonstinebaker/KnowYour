import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct QuietHoursInlineEditorSnapshotTests {
    // MARK: - Helpers
    @MainActor private func makeSettingsService(withRanges ranges: [QuietHoursRange]) -> SettingsService {
        class MockPersistenceService: PersistenceManaging {
            let testRanges: [QuietHoursRange]
            init(ranges: [QuietHoursRange]) { self.testRanges = ranges }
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

    @MainActor private func makeSettingsService(withWindows windows: [QuietHoursWindow]) -> SettingsService {
        class MockPersistenceService: PersistenceManaging {
            let testWindows: [QuietHoursWindow]
            init(windows: [QuietHoursWindow]) { self.testWindows = windows }
            func loadSettings() async throws -> AppSettings {
                var settings = AppSettings()
                settings.notificationSettings.quietHoursWindows = testWindows
                return settings
            }
            func saveSettings(_ settings: AppSettings) async throws {}
            func fetchAllPeople() async throws -> [Person] { [] }
            func fetchPerson(withId id: UUID) async throws -> Person? { nil }
            func savePerson(_ person: Person) async throws {}
            func deletePerson(withId id: UUID) async throws {}
        }
        return SettingsService(persistenceService: MockPersistenceService(windows: windows))
    }

    // MARK: - Tests

    @Test @MainActor
    func testInlineEditorEmptyState() async throws {
        let settingsService = makeSettingsService(withRanges: [])
        await settingsService.loadSettings()
        await settingsService.loadSettings()
        // Render the inline editor directly with required environment object
        let view = QuietHoursInlineEditor()
            .environmentObject(settingsService)

        let hash = SnapshotHelper.hash(view)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(view)
        #expect(text.contains("No quiet hours configured"))
        #expect(text.contains("quiet.hours.add.button"))
    }

    @Test @MainActor
    func testInlineEditorWithCrossMidnightWindowsShowsSingleMergedRow() async throws {
        // Simulate adding a cross-midnight range 22:00 → 08:00 which becomes two windows
        let range = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, isEnabled: true, label: "Do Not Disturb")
        let engine = QuietHoursEngine()
        let windows = engine.normalize(windows: range.windows)
        let settingsService = makeSettingsService(withWindows: windows)
        await settingsService.loadSettings()

        let view = QuietHoursInlineEditor()
            .environmentObject(settingsService)

        let text = SnapshotHelper.snapshot(view)
        // Expect a single merged entry without Late/Early suffixes
        #expect(text.contains("Do Not Disturb"))
        #expect(!text.contains("Do Not Disturb (Late)"))
        #expect(!text.contains("Do Not Disturb (Early)"))
        #expect(text.contains("22:00 - 08:00"))
        // Action buttons present for merged row
        #expect(text.contains("Edit"))
        #expect(text.contains("Delete"))
        // Rows expose stable identifiers
        #expect(text.contains("quiet.hours.range."))
    }

    @Test @MainActor
    func testInlineEditorRowToggleHasAccessibleLabel() async throws {
        let ranges = [QuietHoursRange(startHour: 12, startMinute: 0, endHour: 13, endMinute: 0, isEnabled: true, label: "Lunch Break")]
        let settingsService = makeSettingsService(withRanges: ranges)
        await settingsService.loadSettings()
        let view = QuietHoursInlineEditor()
            .environmentObject(settingsService)

        let text = SnapshotHelper.snapshot(view)
        // Toggle uses accessibilityLabel("Enable <label>")
        #expect(text.contains("Enable Lunch Break"))
    }

    @Test @MainActor
    func testNewRangeEditorVisibleWithTestingInitializer() async throws {
        let settingsService = makeSettingsService(withRanges: [])
        await settingsService.loadSettings()
        await settingsService.loadSettings()
        let view = QuietHoursInlineEditor(showDraftEditor: true)
            .environmentObject(settingsService)

        let text = SnapshotHelper.snapshot(view)
        #expect(text.contains("quiet.hours.new.container"))
        #expect(text.contains("quiet.hours.new.label"))
        #expect(text.contains("quiet.hours.new.start"))
        #expect(text.contains("quiet.hours.new.end"))
        #expect(text.contains("quiet.hours.new.enabled"))
    }
}
