import Foundation
import KnowYourCore
import Testing

@Suite(.serialized)
@MainActor
struct QuietHoursEngineTests {
    @Test @MainActor func nextAllowedDeliveryDateOutsideQuietHours() throws {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 22:00-08:00 (10 PM - 8 AM)
        let quietRanges = [
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: true, label: "Night Time")
        ]

        // Test time at 2 PM (14:00) - should be allowed, return same time
        let afternoonTime = try #require(calendar.date(bySettingHour: 14, minute: 0, second: 0, of: Date()))
        let result = engine.nextAllowedDeliveryDate(from: afternoonTime, ranges: quietRanges)
        #expect(abs(result.timeIntervalSince(afternoonTime)) < 2.0, "Dates match within 2s tolerance")
    }

    @Test @MainActor func nextAllowedDeliveryDateInsideQuietHours() throws {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 22:00-08:00 (10 PM - 8 AM)
        let quietRanges = [
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: true, label: "Night Time")
        ]

        // Test time at 2 AM (02:00) - inside early morning quiet hours, should move to 8 AM
        let earlyMorningTime = try #require(calendar.date(bySettingHour: 2, minute: 0, second: 0, of: Date()))
        let expectedResult = try #require(calendar.date(bySettingHour: 8, minute: 0, second: 0, of: Date()))
        let result = engine.nextAllowedDeliveryDate(from: earlyMorningTime, ranges: quietRanges)
        #expect(abs(result.timeIntervalSince(expectedResult)) < 2.0, "Dates match within 2s tolerance")
    }

    @Test @MainActor func nextAllowedDeliveryDateCrossMidnightLate() throws {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 22:00-08:00 (10 PM - 8 AM)
        let quietRanges = [
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: true, label: "Night Time")
        ]

        // Test time at 11 PM (23:00) - inside late night quiet hours, should move to 8 AM tomorrow
        let lateNightTime = try #require(calendar.date(bySettingHour: 23, minute: 0, second: 0, of: Date()))
        let tomorrow = try #require(calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: Date())))
        let expectedResult = try #require(calendar.date(bySettingHour: 8, minute: 0, second: 0, of: tomorrow))
        let result = engine.nextAllowedDeliveryDate(from: lateNightTime, ranges: quietRanges)
        #expect(abs(result.timeIntervalSince(expectedResult)) < 2.0, "Dates match within 2s tolerance")
    }

    @Test @MainActor func nextAllowedDeliveryDateMultipleRanges() throws {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create multiple quiet periods: 12:00-13:00 (lunch) and 22:00-08:00 (night)
        let quietRanges = [
            QuietHoursRange(startHour: 12, endHour: 13, isEnabled: true, label: "Lunch"),
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: true, label: "Night")
        ]

        // Test time at 12:30 PM - inside lunch quiet hours, should move to 1 PM
        let lunchTime = try #require(calendar.date(bySettingHour: 12, minute: 30, second: 0, of: Date()))
        let expectedResult = try #require(calendar.date(bySettingHour: 13, minute: 0, second: 0, of: Date()))
        let result = engine.nextAllowedDeliveryDate(from: lunchTime, ranges: quietRanges)
        #expect(abs(result.timeIntervalSince(expectedResult)) < 2.0, "Dates match within 2s tolerance")
    }

    @Test @MainActor func nextAllowedDeliveryDateAfterAllRanges() throws {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 22:00-08:00 (10 PM - 8 AM)
        let quietRanges = [
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: true, label: "Night Time")
        ]

        // Test time at 3 PM (15:00) - after all quiet hours today, should schedule at requested time
        let afternoonTime = try #require(calendar.date(bySettingHour: 15, minute: 0, second: 0, of: Date()))
        let result = engine.nextAllowedDeliveryDate(from: afternoonTime, ranges: quietRanges)
        #expect(abs(result.timeIntervalSince(afternoonTime)) < 2.0, "Dates match within 2s tolerance")
    }

    @Test @MainActor func nextAllowedDeliveryDateNoQuietHours() {
        let engine = QuietHoursEngine()

        // No quiet hours configured
        let quietRanges: [QuietHoursRange] = []

        // Any time should be returned as-is
        let testTime = Date()
        let result = engine.nextAllowedDeliveryDate(from: testTime, ranges: quietRanges)
        #expect(abs(result.timeIntervalSince(testTime)) < 2.0, "Dates match within 2s tolerance")
    }

    @Test @MainActor func nextAllowedDeliveryDateDisabledRanges() throws {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create disabled quiet hours
        let quietRanges = [
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: false, label: "Night Time")
        ]

        // Test time at 2 AM - should be allowed since range is disabled
        let earlyMorningTime = try #require(calendar.date(bySettingHour: 2, minute: 0, second: 0, of: Date()))
        let result = engine.nextAllowedDeliveryDate(from: earlyMorningTime, ranges: quietRanges)
        #expect(abs(result.timeIntervalSince(earlyMorningTime)) < 2.0, "Dates match within 2s tolerance")
    }

    @Test @MainActor func nextAllowedDeliveryDateSameDayRange() throws {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create same-day quiet hours: 12:00-15:00
        let quietRanges = [
            QuietHoursRange(startHour: 12, endHour: 15, isEnabled: true, label: "Afternoon Break")
        ]

        // Test time at 13:00 - inside quiet hours, should move to 15:00
        let afternoonTime = try #require(calendar.date(bySettingHour: 13, minute: 0, second: 0, of: Date()))
        let expectedResult = try #require(calendar.date(bySettingHour: 15, minute: 0, second: 0, of: Date()))
        let result = engine.nextAllowedDeliveryDate(from: afternoonTime, ranges: quietRanges)
        #expect(abs(result.timeIntervalSince(expectedResult)) < 2.0, "Dates match within 2s tolerance")
    }
}
