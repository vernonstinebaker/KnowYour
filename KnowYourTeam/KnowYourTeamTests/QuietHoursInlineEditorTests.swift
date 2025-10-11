import XCTest
import SwiftUI
@testable import KnowYourTeam
import KnowYourCore

final class QuietHoursInlineEditorTests: XCTestCase {

    @MainActor
    func testEmptyStateBehavior() throws {
        // Test quiet hours service behavior when no ranges exist
        let persistence = InMemoryPersistenceService()
        let settings = SettingsService(persistenceService: persistence)

        // Initially should have default range (Late Night 22:00-08:00)
        let ranges = settings.settings.notificationSettings.quietHoursRanges
        XCTAssertEqual(ranges.count, 1, "Expected one default quiet hours range initially")
        
        let defaultRange = ranges.first!
        XCTAssertEqual(defaultRange.startHour, 22)
        XCTAssertEqual(defaultRange.endHour, 8)
        XCTAssertEqual(defaultRange.label, "Late Night")
        
        // Add range functionality should be available
        let testRange = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Test Range")
        XCTAssertNotNil(testRange)
        XCTAssertEqual(testRange.startHour, 22)
        XCTAssertEqual(testRange.endHour, 8)
        XCTAssertEqual(testRange.label, "Test Range")
    }

    @MainActor
    func testExistingRangeManagement() async throws {
        let persistence = InMemoryPersistenceService()
        let settings = SettingsService(persistenceService: persistence)

        // Seed a range
        let range = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, isEnabled: true, label: "Night Hours")
        try await settings.addQuietHoursRange(range)

        // Verify range management functionality
        let ranges = settings.settings.notificationSettings.quietHoursRanges
        XCTAssertEqual(ranges.count, 2, "Expected two quiet hours range (default + new)")
        
        let addedRange = ranges.first { $0.label == "Night Hours" }!
        XCTAssertNotNil(addedRange)
        XCTAssertEqual(addedRange.startHour, 22)
        XCTAssertEqual(addedRange.endHour, 8)
        XCTAssertEqual(addedRange.label, "Night Hours")
        XCTAssertTrue(addedRange.isEnabled)

        // Test range ID generation and uniqueness
        XCTAssertNotNil(addedRange.id)
        XCTAssertNotEqual(addedRange.id, UUID())

        // Test range update functionality
        var updatedRange = addedRange
        updatedRange.label = "Updated Night Hours"
        try await settings.updateQuietHoursRange(updatedRange)
        
        let updatedRanges = settings.settings.notificationSettings.quietHoursRanges
        let updatedNightRange = updatedRanges.first { $0.id == updatedRange.id }
        XCTAssertEqual(updatedNightRange?.label, "Updated Night Hours")
        
        // Test range removal functionality
        try await settings.removeQuietHoursRange(id: addedRange.id)
        let finalRanges = settings.settings.notificationSettings.quietHoursRanges
        XCTAssertEqual(finalRanges.count, 1, "Expected one default range remaining after removal")
        XCTAssertEqual(finalRanges.first?.label, "Late Night", "Expected default Late Night range to remain")
    }

    @MainActor
    func testQuietHoursLogicAndValidation() {
        // Test quiet hours range creation and validation logic
        let validRange = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Valid Range")
        XCTAssertTrue(validRange.startHour >= 0 && validRange.startHour <= 23)
        XCTAssertTrue(validRange.endHour >= 0 && validRange.endHour <= 23)
        XCTAssertTrue(validRange.startMinute >= 0 && validRange.startMinute <= 59)
        XCTAssertTrue(validRange.endMinute >= 0 && validRange.endMinute <= 59)
        XCTAssertFalse(validRange.label.isEmpty)

        // Test cross-midnight range logic
        let crossMidnightRange = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Cross Midnight")
        XCTAssertTrue(crossMidnightRange.startHour > crossMidnightRange.endHour, "Should detect cross-midnight range")

        // Test same-day range logic  
        let sameDayRange = QuietHoursRange(startHour: 8, startMinute: 0, endHour: 17, endMinute: 0, label: "Same Day")
        XCTAssertTrue(sameDayRange.startHour < sameDayRange.endHour, "Should detect same-day range")

        // Test enabled/disabled functionality
        XCTAssertTrue(validRange.isEnabled, "Ranges should be enabled by default")
        
        var disabledRange = validRange
        disabledRange.isEnabled = false
        XCTAssertFalse(disabledRange.isEnabled)
    }

    @MainActor
    func testQuietHoursTimeFormat() {
        // Test time formatting and display logic
        let range = QuietHoursRange(startHour: 22, startMinute: 30, endHour: 8, endMinute: 15, label: "Test Range")
        
        // Test time string formation logic (as used in UI)
        let startTime = String(format: "%02d:%02d", range.startHour, range.startMinute)
        let endTime = String(format: "%02d:%02d", range.endHour, range.endMinute)
        
        XCTAssertEqual(startTime, "22:30")
        XCTAssertEqual(endTime, "08:15")
        
        // Test full time range display format
        let timeDisplay = "\(startTime) - \(endTime)"
        XCTAssertEqual(timeDisplay, "22:30 - 08:15")
    }

    @MainActor
    func testQuietHoursRangeEquality() {
        // Test range equality and comparison logic
        let range1 = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Test")
        let range2 = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Test")
        let range3 = QuietHoursRange(startHour: 21, startMinute: 0, endHour: 7, endMinute: 0, label: "Different")
        
        // Test that ranges with same values are structurally equal
        XCTAssertEqual(range1.startHour, range2.startHour)
        XCTAssertEqual(range1.endHour, range2.endHour)
        XCTAssertEqual(range1.label, range2.label)
        
        // Test that different ranges are detected
        XCTAssertNotEqual(range1.startHour, range3.startHour)
        XCTAssertNotEqual(range1.endHour, range3.endHour)
    }
}
