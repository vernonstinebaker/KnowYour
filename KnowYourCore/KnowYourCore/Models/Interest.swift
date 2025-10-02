import Foundation
import SwiftData

/// Represents a personal interest / hobby for a person (persisted model)
@Model
public final class Interest: Identifiable, Codable, Hashable {
    @Attribute(.unique) public var id: UUID
    public var name: String
    public var detail: String?
    public var createdDate: Date
    public var lastModifiedDate: Date
    // Owning person relationship (excluded from JSON to avoid recursion)
    @Relationship(inverse: \Person.interests) public var person: Person?
    
    public init(
        id: UUID = UUID(),
        name: String,
        detail: String? = nil,
        createdDate: Date = Date(),
        lastModifiedDate: Date = Date(),
        person: Person? = nil
    ) {
        self.id = id
        self.name = name
        self.detail = detail
        self.createdDate = createdDate
        self.lastModifiedDate = lastModifiedDate
        self.person = person
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, name, detail, createdDate, lastModifiedDate
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.detail = try container.decodeIfPresent(String.self, forKey: .detail)
        self.createdDate = try container.decode(Date.self, forKey: .createdDate)
        self.lastModifiedDate = try container.decode(Date.self, forKey: .lastModifiedDate)
        self.person = nil // linked by parent (Person) decode
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encodeIfPresent(detail, forKey: .detail)
        try container.encode(createdDate, forKey: .createdDate)
        try container.encode(lastModifiedDate, forKey: .lastModifiedDate)
    }
    
    // MARK: - Mutation Helpers
    public func updateName(_ newName: String) {
        name = newName
        lastModifiedDate = Date()
    }
    
    public func updateDetail(_ newDetail: String?) {
        detail = newDetail
        lastModifiedDate = Date()
    }
}
