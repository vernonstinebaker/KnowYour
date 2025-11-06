import Foundation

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
        let completedMemberships = membershipHistory.filter { !$0.membership.isActive }
        guard !completedMemberships.isEmpty else { return "N/A" }

        let totalTenure = completedMemberships.reduce(0) { total, item in
            guard let endDate = item.membership.endDate else { return total }
            return total + endDate.timeIntervalSince(item.membership.startDate)
        }

        let averageTenure = totalTenure / Double(completedMemberships.count)
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .full
        formatter.allowedUnits = [.day]
        return formatter.string(from: averageTenure) ?? "N/A"
    }

    public var turnoverRateDescription: String {
        guard totalUniqueMembers > 0 else { return "N/A" }

        let departedCount = membershipHistory.filter { !$0.membership.isActive }.count
        let turnoverRate = Double(departedCount) / Double(totalUniqueMembers) * 100

        return String(format: "%.1f%%", turnoverRate)
    }
}
