import Testing
import Foundation
@testable import KnowYourCore

struct TitleHistoryEntryTests {
    
    @Test func testTitleHistoryEntryInitialization() async throws {
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .year, value: 2, to: startDate)!
        
        let entry = TitleHistoryEntry(
            title: "Software Engineer",
            startDate: startDate,
            endDate: endDate
        )
        
        #expect(entry.title == "Software Engineer")
        #expect(entry.startDate == startDate)
        #expect(entry.endDate == endDate)
    }
    
    @Test func testDurationInYears() async throws {
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .year, value: 3, to: startDate)!
        
        let entry = TitleHistoryEntry(
            title: "Manager",
            startDate: startDate,
            endDate: endDate
        )
        
        #expect(entry.durationInYears == 3)
    }
    
    @Test func testDurationInMonths() async throws {
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .month, value: 18, to: startDate)!
        
        let entry = TitleHistoryEntry(
            title: "Senior Developer",
            startDate: startDate,
            endDate: endDate
        )
        
        #expect(entry.durationInMonths == 18)
    }
    
    @Test func testFormattedDurationYearsOnly() async throws {
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .year, value: 2, to: startDate)!
        
        let entry = TitleHistoryEntry(
            title: "Lead Engineer",
            startDate: startDate,
            endDate: endDate
        )
        
        #expect(entry.formattedDuration == "2 years")
    }
    
    @Test func testFormattedDurationSingleYear() async throws {
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .year, value: 1, to: startDate)!
        
        let entry = TitleHistoryEntry(
            title: "Developer",
            startDate: startDate,
            endDate: endDate
        )
        
        #expect(entry.formattedDuration == "1 year")
    }
    
    @Test func testFormattedDurationMonthsOnly() async throws {
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .month, value: 8, to: startDate)!
        
        let entry = TitleHistoryEntry(
            title: "Intern",
            startDate: startDate,
            endDate: endDate
        )
        
        #expect(entry.formattedDuration == "8 months")
    }
    
    @Test func testFormattedDurationSingleMonth() async throws {
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .month, value: 1, to: startDate)!
        
        let entry = TitleHistoryEntry(
            title: "Contractor",
            startDate: startDate,
            endDate: endDate
        )
        
        #expect(entry.formattedDuration == "1 month")
    }
    
    @Test func testFormattedDurationYearsAndMonths() async throws {
        let startDate = Date()
        let calendar = Calendar.current
        var endDate = calendar.date(byAdding: .year, value: 2, to: startDate)!
        endDate = calendar.date(byAdding: .month, value: 5, to: endDate)!
        
        let entry = TitleHistoryEntry(
            title: "Principal Engineer",
            startDate: startDate,
            endDate: endDate
        )
        
        #expect(entry.formattedDuration == "2 years, 5 months")
    }
    
    @Test func testFormattedDurationLessThanMonth() async throws {
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .day, value: 15, to: startDate)!
        
        let entry = TitleHistoryEntry(
            title: "Temp",
            startDate: startDate,
            endDate: endDate
        )
        
        #expect(entry.formattedDuration == "Less than a month")
    }
}