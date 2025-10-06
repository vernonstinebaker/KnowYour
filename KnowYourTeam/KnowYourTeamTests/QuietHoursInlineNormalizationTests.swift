import Testing
@testable import KnowYourCore

struct QuietHoursInlineNormalizationTests {
    @Test @MainActor
    func testNonOverlappingWindowsRemainSeparate() async throws {
        let windows = [
            QuietHoursWindow(startMinutes: 60, endMinutes: 120, isEnabled: true, label: "One"),
            QuietHoursWindow(startMinutes: 180, endMinutes: 240, isEnabled: true, label: "Two")
        ]
        let engine = QuietHoursEngine()
        let updated = engine.normalize(windows: windows)
        #expect(updated.count == 2)
        #expect(updated[0].startMinutes == 60)
        #expect(updated[0].endMinutes == 120)
        #expect(updated[1].startMinutes == 180)
        #expect(updated[1].endMinutes == 240)
    }

    @Test @MainActor
    func testCrossMidnightRangeWithSeparateMorningWindow() async throws {
        let range = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, isEnabled: true, label: "Do Not Disturb")
        let extraMorning = QuietHoursWindow(startMinutes: 540, endMinutes: 600, isEnabled: true, label: "Meeting") // 09:00–10:00
        let engine = QuietHoursEngine()
        let updated = engine.normalize(windows: range.windows + [extraMorning])
        #expect(updated.count == 3)
        // Sorted ascending by start: [0,480), [540,600), [1320,1440)
        #expect(updated[0].startMinutes == 0)
        #expect(updated[0].endMinutes == 480)
        #expect(updated[1].startMinutes == 540)
        #expect(updated[1].endMinutes == 600)
        #expect(updated[2].startMinutes == 1320)
        #expect(updated[2].endMinutes == 1440)
    }
    @Test @MainActor
    func testCrossMidnightRangeSplitsIntoTwoWindows() async throws {
        // Given no existing windows and a cross-midnight range 22:00 → 08:00
        let range = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, isEnabled: true, label: "Do Not Disturb")
        let engine = QuietHoursEngine()

        // When converting to windows and normalizing
        let updated = engine.normalize(windows: range.windows)

        // Then we expect two non-overlapping windows [1320,1440) and [0,480)
        #expect(updated.count == 2)
        // Sorted order by startMinutes: [0,480) then [1320,1440)
        #expect(updated[0].startMinutes == 0)
        #expect(updated[0].endMinutes == 480)
        #expect(updated[1].startMinutes == 1320)
        #expect(updated[1].endMinutes == 1440)
    }

    @Test @MainActor
    func testAdjacentWindowsMergeDuringNormalization() async throws {
        // Given an existing window [0,480) and a new adjacent range 08:00 → 09:00
        let existing = [QuietHoursWindow(startMinutes: 0, endMinutes: 480, isEnabled: true, label: "Early")]
        let newRange = QuietHoursRange(startHour: 8, startMinute: 0, endHour: 9, endMinute: 0, isEnabled: true, label: "Morning")
        let engine = QuietHoursEngine()

        // When normalizing combined windows
        let updated = engine.normalize(windows: existing + newRange.windows)

        // Then adjacent [0,480) and [480,540) merge into [0,540)
        #expect(updated.count == 1)
        #expect(updated[0].startMinutes == 0)
        #expect(updated[0].endMinutes == 540)
        // Label should prefer the earlier (existing) non-empty label
        #expect(updated[0].label == "Early")
    }

    @Test @MainActor
    func testOverlappingWindowsMergeDuringNormalization() async throws {
        // Given an existing window [0,480) and a new overlapping range 07:30 → 10:00
        let existing = [QuietHoursWindow(startMinutes: 0, endMinutes: 480, isEnabled: true, label: "Early")]
        let newRange = QuietHoursRange(startHour: 7, startMinute: 30, endHour: 10, endMinute: 0, isEnabled: true, label: "Overlap")
        let engine = QuietHoursEngine()

        // When normalizing combined windows
        let updated = engine.normalize(windows: existing + newRange.windows)

        // Then overlapping [0,480) and [450,600) merge into [0,600)
        #expect(updated.count == 1)
        #expect(updated[0].startMinutes == 0)
        #expect(updated[0].endMinutes == 600)
        // Label should remain "Early" per merge rules
        #expect(updated[0].label == "Early")
    }
}
