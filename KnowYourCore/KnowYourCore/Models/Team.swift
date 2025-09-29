import Foundation
import SwiftUI
import SwiftData

/// Represents a team or organization group containing multiple people
@Model
public final class Team: Identifiable, Hashable, Sendable {
    @Attribute(.unique) public var id: UUID
    @Attribute public var name: String
    @Attribute public var teamDescription: String?
    @Attribute public var color: TeamColor
    @Attribute public var createdDate: Date
    @Attribute public var modifiedDate: Date
    @Attribute public var memberIds: Set<UUID>
    
    public init(
        id: UUID = UUID(),
        name: String,
        teamDescription: String? = nil,
        color: TeamColor = .blue,
        memberIds: Set<UUID> = []
    ) {
        self.id = id
        self.name = name
        self.teamDescription = teamDescription
        self.color = color
        self.createdDate = Date()
        self.modifiedDate = Date()
        self.memberIds = memberIds
    }
    
    public func updateModifiedDate() {
        modifiedDate = Date()
    }
    
    public func addMember(_ personId: UUID) {
        memberIds.insert(personId)
        updateModifiedDate()
    }
    
    public func removeMember(_ personId: UUID) {
        memberIds.remove(personId)
        updateModifiedDate()
    }
    
    public var memberCount: Int {
        memberIds.count
    }
}

/// Predefined colors for teams
public enum TeamColor: String, Codable, CaseIterable, Sendable {
    case blue = "blue"
    case green = "green"
    case orange = "orange"
    case red = "red"
    case purple = "purple"
    case yellow = "yellow"
    case pink = "pink"
    case indigo = "indigo"
    case teal = "teal"
    case mint = "mint"
    
    public var color: Color {
        switch self {
        case .blue:
            return .blue
        case .green:
            return .green
        case .orange:
            return .orange
        case .red:
            return .red
        case .purple:
            return .purple
        case .yellow:
            return .yellow
        case .pink:
            return .pink
        case .indigo:
            return .indigo
        case .teal:
            return .teal
        case .mint:
            return .mint
        }
    }
    
    public var displayName: String {
        rawValue.capitalized
    }
}

// MARK: - Team Extensions
extension Team {
    public static let sampleTeam = Team(
        name: "Engineering Team",
        teamDescription: "Software development and engineering team",
        color: .blue
    )
}