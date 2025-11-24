import Foundation
import SwiftData

public struct TeamAnalytics {
    public let membershipHistory: [(membership: TeamMembership, person: Person?)]
    public let team: Team

    public init(membershipHistory: [(membership: TeamMembership, person: Person?)], team: Team) {
        self.membershipHistory = membershipHistory
        self.team = team
    }

    public var currentMemberCount: Int {
        membershipHistory.filter { $0.membership.isActive }.count
    }

    public var totalUniqueMembers: Int {
        Set(membershipHistory.map { $0.membership.personId }).count
    }

    public var averageTenureDescription: String {
        guard !membershipHistory.isEmpty else { return "N/A" }

        let now = Date()
        let totalTenureDays = membershipHistory.reduce(0) { total, item in
            let endDate = item.membership.endDate ?? now
            let tenure = Calendar.current.dateComponents([.day], from: item.membership.startDate, to: endDate)
            return total + (tenure.day ?? 0)
        }

        let averageDays = Double(totalTenureDays) / Double(membershipHistory.count)

        if averageDays <= 30 {
            return String(format: "%.0f days", averageDays)
        } else if averageDays < 365 {
            let months = averageDays / 30.0
            return String(format: "%.1f months", months)
        } else {
            let years = averageDays / 365.0
            return String(format: "%.1f years", years)
        }
    }

    public var turnoverRateDescription: String {
        guard totalUniqueMembers > 0 else { return "N/A" }

        let departedCount = membershipHistory.filter { !$0.membership.isActive }.count
        let turnoverRate = Double(departedCount) / Double(totalUniqueMembers) * 100

        return String(format: "%.1f%%", turnoverRate)
    }
}
