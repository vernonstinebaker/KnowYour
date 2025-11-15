import Foundation
import SwiftData

/// Represents a person's membership history in a team with start/end dates
@Model
public final class TeamMembership: Identifiable {
    @Attribute(.unique) public var id: UUID
    @Attribute public var personId: UUID
    @Attribute public var teamId: UUID
    @Attribute public var startDate: Date
    @Attribute public var endDate: Date?

    @Relationship public var team: Team?

    public init(
        id: UUID = UUID(),
        personId: UUID,
        teamId: UUID,
        startDate: Date = Date(),
        endDate: Date? = nil,
        team: Team? = nil
    ) {
        self.id = id
        self.personId = personId
        self.teamId = teamId
        self.startDate = startDate
        self.endDate = endDate
        self.team = team
    }

    /// Whether this membership is currently active (computed from endDate)
    public var isActive: Bool {
        endDate == nil
    }

    /// Close the membership record (set end date)
    public func closeMembership() {
        guard endDate == nil else { return }
        self.endDate = Date()
    }
}
