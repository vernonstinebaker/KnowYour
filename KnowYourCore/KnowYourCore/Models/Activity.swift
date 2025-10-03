import Foundation
import SwiftData

@Model
public final class Activity: Identifiable, Codable, Hashable {
    @Attribute(.unique) public var id: UUID
    @Attribute public var startDate: Date
    @Attribute public var endDate: Date?
    @Attribute public var notes: String?
    @Relationship(inverse: \Person.activities) public var person: Person?

    public init(id: UUID = UUID(), startDate: Date, endDate: Date? = nil, notes: String? = nil, person: Person? = nil) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.notes = notes
        self.person = person
    }

    private enum CodingKeys: String, CodingKey {
        case id, startDate, endDate, notes
    }

    public required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.startDate = try container.decode(Date.self, forKey: .startDate)
        self.endDate = try container.decodeIfPresent(Date.self, forKey: .endDate)
        self.notes = try container.decodeIfPresent(String.self, forKey: .notes)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(startDate, forKey: .startDate)
        try container.encodeIfPresent(endDate, forKey: .endDate)
        try container.encodeIfPresent(notes, forKey: .notes)
    }
}
