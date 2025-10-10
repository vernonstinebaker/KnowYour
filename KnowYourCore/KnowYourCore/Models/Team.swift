import Foundation
import SwiftUI
import SwiftData

/// Protocol for models that support soft deletion instead of hard deletion
/// Soft deletion preserves historical data while hiding entities from normal operations
public protocol SoftDeletable {
    /// Whether this entity is marked as deleted
    var isDeleted: Bool { get set }
    /// When this entity was marked as deleted
    var deletedDate: Date? { get set }
    /// When this entity was created (editable to support pre-app existence)
    var createdDate: Date { get set }
    
    /// Mark this entity as deleted (soft delete)
    mutating func markAsDeleted()
    /// Restore this entity from deleted state
    mutating func restore()
}

/// Default implementation for SoftDeletable protocol
public extension SoftDeletable {
    mutating func markAsDeleted() {
        isDeleted = true
        deletedDate = Date()
    }
    
    mutating func restore() {
        isDeleted = false
        deletedDate = nil
    }
}

/// Represents a team or organization group containing multiple people
@Model
public final class Team: Identifiable, Hashable {
    @Attribute(.unique) public var id: UUID
    @Attribute public var name: String
    @Attribute public var teamDescription: String?
    @Attribute public var color: TeamColor
    @Attribute public var createdDate: Date
    @Attribute public var modifiedDate: Date
    @Attribute public var memberIds: Set<UUID>
    
    // SoftDeletable properties
    @Attribute public var isDeleted: Bool
    @Attribute public var deletedDate: Date?
    
    public init(
        id: UUID = UUID(),
        name: String,
        teamDescription: String? = nil,
        color: TeamColor = .blue,
        createdDate: Date = Date(),
        memberIds: Set<UUID> = [],
        isDeleted: Bool = false,
        deletedDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.teamDescription = teamDescription
        self.color = color
        self.createdDate = createdDate
        self.modifiedDate = Date()
        self.memberIds = memberIds
        self.isDeleted = isDeleted
        self.deletedDate = deletedDate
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

/// Predefined colors for teams with semantic color mapping
public enum TeamColor: String, Codable, CaseIterable { 
    /// Professional blue - suitable for leadership teams
    case blue = "blue"
    /// Fresh green - ideal for growth and development teams
    case green = "green"
    /// Energetic orange - perfect for creative and marketing teams
    case orange = "orange"
    /// Bold red - great for urgent or critical teams
    case red = "red"
    /// Royal purple - excellent for executive and strategic teams
    case purple = "purple"
    /// Bright yellow - suitable for innovation and research teams
    case yellow = "yellow"
    /// Warm pink - ideal for customer service and support teams
    case pink = "pink"
    /// Deep indigo - perfect for technical and engineering teams
    case indigo = "indigo"
    /// Calming teal - great for wellness and HR teams
    case teal = "teal"
    /// Modern mint - suitable for design and UX teams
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

/// Represents a person's membership history in a team with start/end dates
@Model
public final class TeamMembership: Identifiable {
    @Attribute(.unique) public var id: UUID
    @Attribute public var personId: UUID
    @Attribute public var teamId: UUID
    @Attribute public var startDate: Date
    @Attribute public var endDate: Date?
    @Attribute public var isActive: Bool
    
    public init(
        id: UUID = UUID(),
        personId: UUID,
        teamId: UUID,
        startDate: Date = Date(),
        endDate: Date? = nil,
        isActive: Bool = true
    ) {
        self.id = id
        self.personId = personId
        self.teamId = teamId
        self.startDate = startDate
        self.endDate = endDate
        self.isActive = isActive
    }
    
    /// Close the membership record (set end date and inactive status)
    public func closeMembership() {
        self.endDate = Date()
        self.isActive = false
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