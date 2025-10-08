import Foundation
import SwiftData

/// Represents a specific role/title held at a company (persisted)
@Model
public final class EmploymentRole: Identifiable, Codable, Hashable {
    @Attribute(.unique) public var id: UUID
    public var title: String
    public var startDate: Date
    public var endDate: Date?
    @Relationship(inverse: \EmploymentCompany.roles) public var company: EmploymentCompany?
    
    public init(
        id: UUID = UUID(),
        title: String,
        startDate: Date,
        endDate: Date? = nil,
        company: EmploymentCompany? = nil
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.company = company
    }
    
    private enum CodingKeys: String, CodingKey { case id, title, startDate, endDate }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.startDate = try container.decode(Date.self, forKey: .startDate)
        self.endDate = try container.decodeIfPresent(Date.self, forKey: .endDate)
        self.company = nil
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(startDate, forKey: .startDate)
        try container.encodeIfPresent(endDate, forKey: .endDate)
    }
    
    public var isCurrent: Bool { endDate == nil }
}

/// Represents employment at a single company (may have multiple roles) (persisted)
@Model
public final class EmploymentCompany: Identifiable, Codable, Hashable {
    @Attribute(.unique) public var id: UUID
    public var companyName: String
    public var startDate: Date
    public var endDate: Date?
    public var isCurrent: Bool
    @Relationship public var roles: [EmploymentRole]
    @Relationship(inverse: \Person.employmentHistory) public var person: Person?
    
    public init(
        id: UUID = UUID(),
        companyName: String,
        startDate: Date,
        endDate: Date? = nil,
        isCurrent: Bool = false,
        roles: [EmploymentRole] = [],
        person: Person? = nil
    ) {
        self.id = id
        self.companyName = companyName
        self.startDate = startDate
        self.endDate = endDate
        self.isCurrent = isCurrent
        self.roles = roles
        self.person = person
    }
    
    private enum CodingKeys: String, CodingKey { case id, companyName, startDate, endDate, isCurrent, roles }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.companyName = try container.decode(String.self, forKey: .companyName)
        self.startDate = try container.decode(Date.self, forKey: .startDate)
        self.endDate = try container.decodeIfPresent(Date.self, forKey: .endDate)
        self.isCurrent = try container.decodeIfPresent(Bool.self, forKey: .isCurrent) ?? (try container.decodeIfPresent(Date.self, forKey: .endDate) == nil)
        self.roles = try container.decodeIfPresent([EmploymentRole].self, forKey: .roles) ?? []
        self.person = nil
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(companyName, forKey: .companyName)
        try container.encode(startDate, forKey: .startDate)
        try container.encodeIfPresent(endDate, forKey: .endDate)
        try container.encode(isCurrent, forKey: .isCurrent)
        try container.encode(roles, forKey: .roles)
    }
    
    public var hasOpenRole: Bool { roles.contains { $0.endDate == nil } }
    
    /// The title of the current or most recent role
    public var roleTitle: String {
        roles.first(where: { $0.isCurrent })?.title ?? roles.last?.title ?? ""
    }
}
