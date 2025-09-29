import Foundation

/// Represents a historical title entry for a person
public struct TitleHistoryEntry: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let title: String
    public let startDate: Date
    public let endDate: Date
    
    public init(
        id: UUID = UUID(),
        title: String,
        startDate: Date,
        endDate: Date
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
    }
}

// MARK: - Computed Properties
public extension TitleHistoryEntry {
    /// Duration of this title in years
    var durationInYears: Int {
        Calendar.current.dateComponents([.year], from: startDate, to: endDate).year ?? 0
    }
    
    /// Duration of this title in months
    var durationInMonths: Int {
        Calendar.current.dateComponents([.month], from: startDate, to: endDate).month ?? 0
    }
    
    /// Formatted duration string
    var formattedDuration: String {
        let years = durationInYears
        let months = durationInMonths % 12
        
        if years > 0 && months > 0 {
            return "\(years) year\(years == 1 ? "" : "s"), \(months) month\(months == 1 ? "" : "s")"
        } else if years > 0 {
            return "\(years) year\(years == 1 ? "" : "s")"
        } else if months > 0 {
            return "\(months) month\(months == 1 ? "" : "s")"
        } else {
            return "Less than a month"
        }
    }
}