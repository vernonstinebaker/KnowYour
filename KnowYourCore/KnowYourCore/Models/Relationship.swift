import Foundation

/// Represents a relationship (spouse, child, etc.) for a person
public struct Relationship: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let type: RelationshipType
    public let name: String
    public let birthday: Date?
    public let anniversary: Date? // For spouse relationships
    
    public init(
        id: UUID = UUID(),
        type: RelationshipType,
        name: String,
        birthday: Date? = nil,
        anniversary: Date? = nil
    ) {
        self.id = id
        self.type = type
        self.name = name
        self.birthday = birthday
        self.anniversary = anniversary
    }
}

/// Types of relationships
public enum RelationshipType: String, CaseIterable, Codable {
    case spouse = "Spouse"
    case partner = "Partner"
    case child = "Child"
    case parent = "Parent"
    case sibling = "Sibling"
    case other = "Other"
    
    public var displayName: String {
        return rawValue
    }
    
    /// Whether this relationship type supports anniversary dates
    public var supportsAnniversary: Bool {
        switch self {
        case .spouse, .partner:
            return true
        default:
            return false
        }
    }
}

// MARK: - Computed Properties
public extension Relationship {
    /// Age if birthday is available
    var age: Int? {
        guard let birthday = birthday else { return nil }
        return Calendar.current.dateComponents([.year], from: birthday, to: Date()).year
    }
    
    /// Years since anniversary if available
    var yearsTogether: Int? {
        guard let anniversary = anniversary else { return nil }
        return Calendar.current.dateComponents([.year], from: anniversary, to: Date()).year
    }
    
    /// Formatted relationship description
    var description: String {
        var components = [type.displayName, name]
        
        if let age = age {
            components.append("(age \(age))")
        }
        
        if let years = yearsTogether, years > 0 {
            components.append("- \(years) year\(years == 1 ? "" : "s") together")
        }
        
        return components.joined(separator: " ")
    }
}