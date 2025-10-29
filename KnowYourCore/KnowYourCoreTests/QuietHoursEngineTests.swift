@MainActor
struct QuietHoursEngineTests {

    @Test func testNextAllowedDeliveryDateOutsideQuietHours() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 22:00-08:00 (10 PM - 8 AM)
        let quietRanges = [
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: true, label: "Night Time")
        ]

        // Test time at 2 PM (14:00) - should be allowed, return same time
        let afternoonTime = calendar.date(bySettingHour: 14, minute: 0, second: 0, of: Date())!
        let result = engine.nextAllowedDeliveryDate(from: afternoonTime, ranges: quietRanges)
        #expect(result == afternoonTime)
    }

    @Test func testNextAllowedDeliveryDateInsideQuietHours() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 22:00-08:00 (10 PM - 8 AM)
        let quietRanges = [
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: true, label: "Night Time")
        ]

        // Test time at 2 AM (02:00) - inside early morning quiet hours, should move to 8 AM
        let earlyMorningTime = calendar.date(bySettingHour: 2, minute: 0, second: 0, of: Date())!
        let expectedResult = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!
        let result = engine.nextAllowedDeliveryDate(from: earlyMorningTime, ranges: quietRanges)
        #expect(result == expectedResult)
    }

    @Test func testNextAllowedDeliveryDateCrossMidnightLate() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 22:00-08:00 (10 PM - 8 AM)
        let quietRanges = [
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: true, label: "Night Time")
        ]

        // Test time at 11 PM (23:00) - inside late night quiet hours, should move to 8 AM tomorrow
        let lateNightTime = calendar.date(bySettingHour: 23, minute: 0, second: 0, of: Date())!
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: Date()))!
        let expectedResult = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: tomorrow)!
        let result = engine.nextAllowedDeliveryDate(from: lateNightTime, ranges: quietRanges)
        #expect(result == expectedResult)
    }

    @Test func testNextAllowedDeliveryDateMultipleRanges() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create multiple quiet periods: 12:00-13:00 (lunch) and 22:00-08:00 (night)
        let quietRanges = [
            QuietHoursRange(startHour: 12, endHour: 13, isEnabled: true, label: "Lunch"),
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: true, label: "Night")
        ]

        // Test time at 12:30 PM - inside lunch quiet hours, should move to 1 PM
        let lunchTime = calendar.date(bySettingHour: 12, minute: 30, second: 0, of: Date())!
        let expectedResult = calendar.date(bySettingHour: 13, minute: 0, second: 0, of: Date())!
        let result = engine.nextAllowedDeliveryDate(from: lunchTime, ranges: quietRanges)
        #expect(result == expectedResult)
    }

    @Test func testNextAllowedDeliveryDateAfterAllRanges() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 22:00-08:00 (10 PM - 8 AM)
        let quietRanges = [
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: true, label: "Night Time")
        ]

        // Test time at 3 PM (15:00) - after all quiet hours today, should schedule at requested time
        let afternoonTime = calendar.date(bySettingHour: 15, minute: 0, second: 0, of: Date())!
        let result = engine.nextAllowedDeliveryDate(from: afternoonTime, ranges: quietRanges)
        #expect(result == afternoonTime)
    }

    @Test func testNextAllowedDeliveryDateNoQuietHours() {
        let engine = QuietHoursEngine()

        // No quiet hours configured
        let quietRanges: [QuietHoursRange] = []

        // Any time should be returned as-is
        let testTime = Date()
        let result = engine.nextAllowedDeliveryDate(from: testTime, ranges: quietRanges)
        #expect(result == testTime)
    }

    @Test func testNextAllowedDeliveryDateDisabledRanges() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create disabled quiet hours
        let quietRanges = [
            QuietHoursRange(startHour: 22, endHour: 8, isEnabled: false, label: "Night Time")
        ]

        // Test time at 2 AM - should be allowed since range is disabled
        let earlyMorningTime = calendar.date(bySettingHour: 2, minute: 0, second: 0, of: Date())!
        let result = engine.nextAllowedDeliveryDate(from: earlyMorningTime, ranges: quietRanges)
        #expect(result == earlyMorningTime)
    }

    @Test func testNextAllowedDeliveryDateSameDayRange() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create same-day quiet hours: 12:00-15:00
        let quietRanges = [
            QuietHoursRange(startHour: 12, endHour: 15, isEnabled: true, label: "Afternoon Break")
        ]

        // Test time at 13:00 - inside quiet hours, should move to 15:00
        let afternoonTime = calendar.date(bySettingHour: 13, minute: 0, second: 0, of: Date())!
        let expectedResult = calendar.date(bySettingHour: 15, minute: 0, second: 0, of: Date())!
        let result = engine.nextAllowedDeliveryDate(from: afternoonTime, ranges: quietRanges)
        #expect(result == expectedResult)
    }
}

    @Test func testNextAllowedDeliveryDateInsideQuietHours() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 22:00-08:00 (10 PM - 8 AM)
        let quietWindows = [
            QuietHoursWindow(startMinutes: 22*60, endMinutes: 24*60, isEnabled: true, label: "Late"),
            QuietHoursWindow(startMinutes: 0, endMinutes: 8*60, isEnabled: true, label: "Early")
        ]

        // Test time at 2 AM (02:00) - inside early morning quiet hours, should move to 8 AM
        let earlyMorningTime = calendar.date(bySettingHour: 2, minute: 0, second: 0, of: Date())!
        let expectedResult = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!
        let result = engine.nextAllowedDeliveryDate(from: earlyMorningTime, windows: quietWindows)
        #expect(result == expectedResult)
    }

    @Test func testNextAllowedDeliveryDateCrossMidnight() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 23:00-07:00 (11 PM - 7 AM)
        let quietWindows = [
            QuietHoursWindow(startMinutes: 23*60, endMinutes: 24*60, isEnabled: true, label: "Late"),
            QuietHoursWindow(startMinutes: 0, endMinutes: 7*60, isEnabled: true, label: "Early")
        ]

        // Test time at 1 AM (01:00) - inside early morning quiet hours, should move to 7 AM
        let earlyMorningTime = calendar.date(bySettingHour: 1, minute: 0, second: 0, of: Date())!
        let expectedResult = calendar.date(bySettingHour: 7, minute: 0, second: 0, of: Date())!
        let result = engine.nextAllowedDeliveryDate(from: earlyMorningTime, windows: quietWindows)
        #expect(result == expectedResult)
    }

    @Test func testNextAllowedDeliveryDateMultipleWindows() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create multiple quiet periods: 12:00-13:00 (lunch) and 22:00-08:00 (night)
        let quietWindows = [
            QuietHoursWindow(startMinutes: 12*60, endMinutes: 13*60, isEnabled: true, label: "Lunch"),
            QuietHoursWindow(startMinutes: 22*60, endMinutes: 24*60, isEnabled: true, label: "Late"),
            QuietHoursWindow(startMinutes: 0, endMinutes: 8*60, isEnabled: true, label: "Early")
        ]

        // Test time at 12:30 PM - inside lunch quiet hours, should move to 1 PM
        let lunchTime = calendar.date(bySettingHour: 12, minute: 30, second: 0, of: Date())!
        let expectedResult = calendar.date(bySettingHour: 13, minute: 0, second: 0, of: Date())!
        let result = engine.nextAllowedDeliveryDate(from: lunchTime, windows: quietWindows)
        #expect(result == expectedResult)
    }

    @Test func testNextAllowedDeliveryDateAfterAllWindows() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create quiet hours: 22:00-08:00 (10 PM - 8 AM)
        let quietWindows = [
            QuietHoursWindow(startMinutes: 22*60, endMinutes: 24*60, isEnabled: true, label: "Late"),
            QuietHoursWindow(startMinutes: 0, endMinutes: 8*60, isEnabled: true, label: "Early")
        ]

        // Test time at 3 PM (15:00) - after all quiet hours today, should schedule for tomorrow at same time
        let afternoonTime = calendar.date(bySettingHour: 15, minute: 0, second: 0, of: Date())!
        let expectedResult = calendar.date(byAdding: .day, value: 1, to: afternoonTime)!
        let result = engine.nextAllowedDeliveryDate(from: afternoonTime, windows: quietWindows)
        #expect(result == expectedResult)
    }

    @Test func testNextAllowedDeliveryDateNoQuietHours() {
        let engine = QuietHoursEngine()

        // No quiet hours configured
        let quietWindows: [QuietHoursWindow] = []

        // Any time should be returned as-is
        let testTime = Date()
        let result = engine.nextAllowedDeliveryDate(from: testTime, windows: quietWindows)
        #expect(result == testTime)
    }

    @Test func testNextAllowedDeliveryDateDisabledWindows() {
        let engine = QuietHoursEngine()
        let calendar = Calendar.current

        // Create disabled quiet hours
        let quietWindows = [
            QuietHoursWindow(startMinutes: 22*60, endMinutes: 24*60, isEnabled: false, label: "Late"),
            QuietHoursWindow(startMinutes: 0, endMinutes: 8*60, isEnabled: false, label: "Early")
        ]

        // Test time at 2 AM - should be allowed since windows are disabled
        let earlyMorningTime = calendar.date(bySettingHour: 2, minute: 0, second: 0, of: Date())!
        let result = engine.nextAllowedDeliveryDate(from: earlyMorningTime, windows: quietWindows)
        #expect(result == earlyMorningTime)
    }
}