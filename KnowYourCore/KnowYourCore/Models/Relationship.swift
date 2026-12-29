import Foundation
import SwiftData

/// Represents a relationship (spouse, child, etc.) for a person (persisted)
@Model
public final class Relationship: Identifiable, Codable, Hashable {
    @Attribute(.unique) public var id: UUID
    public var type: RelationshipType
    public var name: String
    public var customLabel: String?
    public var birthday: Date?
    public var anniversary: Date?
    @Relationship(inverse: \Person.relationships) public var person: Person?

    public init(
        id: UUID = UUID(),
        type: RelationshipType,
        name: String,
        customLabel: String? = nil,
        birthday: Date? = nil,
        anniversary: Date? = nil,
        person: Person? = nil
    ) {
        self.id = id
        self.type = type
        self.name = name
        self.customLabel = customLabel
        self.birthday = birthday
        self.anniversary = anniversary
        self.person = person
    }

    private enum CodingKeys: String, CodingKey { case id, type, name, customLabel, birthday, anniversary }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        type = try container.decode(RelationshipType.self, forKey: .type)
        name = try container.decode(String.self, forKey: .name)
        customLabel = try container.decodeIfPresent(String.self, forKey: .customLabel)
        birthday = try container.decodeIfPresent(Date.self, forKey: .birthday)
        anniversary = try container.decodeIfPresent(Date.self, forKey: .anniversary)
        person = nil
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(type, forKey: .type)
        try container.encode(name, forKey: .name)
        try container.encodeIfPresent(customLabel, forKey: .customLabel)
        try container.encodeIfPresent(birthday, forKey: .birthday)
        try container.encodeIfPresent(anniversary, forKey: .anniversary)
    }

    // MARK: - Computed

    public var age: Int? {
        guard let birthday else { return nil }
        return Calendar.current.dateComponents([.year], from: birthday, to: Date()).year
    }

    public var yearsTogether: Int? {
        guard let anniversary else { return nil }
        return Calendar.current.dateComponents([.year], from: anniversary, to: Date()).year
    }

    public var displayLabel: String {
        if let customLabel, !customLabel.isEmpty {
            return customLabel
        }
        return type.displayName
    }

    public var description: String {
        var components = [displayLabel, name]
        if let age { components.append("(age \(age))") }
        if
            let years = yearsTogether,
            years > 0 { components.append("- \(years) year\(years == 1 ? "" : "s") together") }
        return components.joined(separator: " ")
    }
}

/// Types of relationships
public enum RelationshipType: String, CaseIterable, Codable, Sendable {
    case spouse = "Spouse"
    case partner = "Partner"
    case son = "Son"
    case daughter = "Daughter"
    case parent = "Parent"
    case sibling = "Sibling"
    case other = "Other"

    public nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }

    public nonisolated var displayName: String { rawValue }
    public nonisolated var supportsAnniversary: Bool { self == .spouse || self == .partner }
}
