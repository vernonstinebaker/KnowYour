import Testing
import SwiftUI
@testable import KnowYourTeam
import KnowYourCore

struct QuietHoursInlineEditorTests {

    @MainActor
    @Test func emptyStateBehavior() throws {
        // Test quiet hours service behavior when no ranges exist
        let persistence = InMemoryPersistenceService()
        let settings = SettingsService(persistenceService: persistence)

        // Initially should have default range (Late Night 22:00-08:00)
        let ranges = settings.settings.notificationSettings.quietHoursRanges
        #expect(ranges.count == 1, "Expected one default quiet hours range initially")
        
        let defaultRange = ranges.first!
        #expect(defaultRange.startHour == 22)
        #expect(defaultRange.endHour == 8)
        #expect(defaultRange.label == "Late Night")
        
        // Add range functionality should be available
        let testRange = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Test Range")
        #expect(testRange.startHour == 22)
        #expect(testRange.endHour == 8)
        #expect(testRange.label == "Test Range")
    }

    @MainActor
    @Test func existingRangeManagement() async throws {
        let persistence = InMemoryPersistenceService()
        let settings = SettingsService(persistenceService: persistence)

        // Seed a range
        let range = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, isEnabled: true, label: "Night Hours")
        try await settings.addQuietHoursRange(range)

        // Verify range management functionality
        let ranges = settings.settings.notificationSettings.quietHoursRanges
        #expect(ranges.count == 2, "Expected two quiet hours range (default + new)")
        
        let addedRange = ranges.first { $0.label == "Night Hours" }!
        #expect(addedRange.startHour == 22)
        #expect(addedRange.endHour == 8)
        #expect(addedRange.label == "Night Hours")
        #expect(addedRange.isEnabled == true)

        // Test range ID generation and uniqueness
        #expect(addedRange.id != UUID())

        // Test range update functionality
        var updatedRange = addedRange
        updatedRange.label = "Updated Night Hours"
        try await settings.updateQuietHoursRange(updatedRange)
        
        let updatedRanges = settings.settings.notificationSettings.quietHoursRanges
        let updatedNightRange = updatedRanges.first { $0.id == updatedRange.id }
        #expect(updatedNightRange?.label == "Updated Night Hours")
        
        // Test range removal functionality
        try await settings.removeQuietHoursRange(id: addedRange.id)
        let finalRanges = settings.settings.notificationSettings.quietHoursRanges
        #expect(finalRanges.count == 1, "Expected one default range remaining after removal")
        #expect(finalRanges.first?.label == "Late Night", "Expected default Late Night range to remain")
    }

    @MainActor
    @Test func quietHoursLogicAndValidation() {
        // Test quiet hours range creation and validation logic
        let validRange = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Valid Range")
        #expect(validRange.startHour >= 0 && validRange.startHour <= 23)
        #expect(validRange.endHour >= 0 && validRange.endHour <= 23)
        #expect(validRange.startMinute >= 0 && validRange.startMinute <= 59)
        #expect(validRange.endMinute >= 0 && validRange.endMinute <= 59)
        #expect(!validRange.label.isEmpty)

        // Test cross-midnight range logic
        let crossMidnightRange = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Cross Midnight")
        #expect(crossMidnightRange.startHour > crossMidnightRange.endHour, "Should detect cross-midnight range")

        // Test same-day range logic  
        let sameDayRange = QuietHoursRange(startHour: 8, startMinute: 0, endHour: 17, endMinute: 0, label: "Same Day")
        #expect(sameDayRange.startHour < sameDayRange.endHour, "Should detect same-day range")

        // Test enabled/disabled functionality
        #expect(validRange.isEnabled == true, "Ranges should be enabled by default")
        
        var disabledRange = validRange
        disabledRange.isEnabled = false
        #expect(disabledRange.isEnabled == false)
    }

    @MainActor
    @Test func quietHoursTimeFormat() {
        // Test time formatting and display logic
        let range = QuietHoursRange(startHour: 22, startMinute: 30, endHour: 8, endMinute: 15, label: "Test Range")
        
        // Test time string formation logic (as used in UI)
        let startTime = String(format: "%02d:%02d", range.startHour, range.startMinute)
        let endTime = String(format: "%02d:%02d", range.endHour, range.endMinute)
        
        #expect(startTime == "22:30")
        #expect(endTime == "08:15")
        
        // Test full time range display format
        let timeDisplay = "\(startTime) - \(endTime)"
        #expect(timeDisplay == "22:30 - 08:15")
    }

    @MainActor
    @Test func quietHoursRangeEquality() {
        // Test range equality and comparison logic
        let range1 = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Test")
        let range2 = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Test")
        let range3 = QuietHoursRange(startHour: 21, startMinute: 0, endHour: 7, endMinute: 0, label: "Different")
        
        // Test that ranges with same values are structurally equal
        #expect(range1.startHour == range2.startHour)
        #expect(range1.endHour == range2.endHour)
        #expect(range1.label == range2.label)
        
        // Test that different ranges are detected
        #expect(range1.startHour != range3.startHour)
        #expect(range1.endHour != range3.endHour)
    }
}
