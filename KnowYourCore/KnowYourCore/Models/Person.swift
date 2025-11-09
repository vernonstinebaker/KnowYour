import Foundation
import SwiftUI
import SwiftData

/// Core data model representing a person in the team
@Model
public final class Person: Identifiable, Codable, Hashable {
    @Attribute(.unique) public var id: UUID
    
    // Name information
    @Attribute public var firstName: String
    @Attribute public var middleName: String?
    @Attribute public var lastName: String
    @Attribute public var preferredName: String?
    
     // Professional information
     @Attribute public var currentTitle: String
     @Attribute public var onboardDate: Date
     @Attribute public var onboardTitle: String
     // (titleHistory deprecated and fully removed in Implementation Note AA)
     // (teamId deprecated - team membership now handled via TeamMembership model)
    
    // Personal information
    @Attribute public var birthday: Date?
    @Attribute public var profileImageData: Data?
    
    // Contact information
    @Attribute public var email: String?
    @Attribute public var phone: String?
    
    // Relationships (inverse on Relationship.person)
    @Relationship public var relationships: [Relationship]
    
            // Extended profile information (inverse on EmploymentCompany.person & Interest.person & Activity.person)
    
            @Relationship public var employmentHistory: [EmploymentCompany]
    
            @Relationship public var interests: [Interest]
    
            @Relationship public var activities: [Activity]
    
            
    
            // Custom fields
    
            @Attribute public var customFields: [String: CustomFieldValue]
    
            
    
            // Metadata
    
            @Attribute public var createdDate: Date
    
            @Attribute public var lastModifiedDate: Date
    
            
    
            // SoftDeletable properties
    
            @Attribute public var isDeleted: Bool
    
            @Attribute public var deletedDate: Date?
    
            
    
            public init(
    
                id: UUID = UUID(),
    
                firstName: String,
    
                middleName: String? = nil,
    
                lastName: String,
    
                preferredName: String? = nil,
    
                currentTitle: String,
    
                onboardDate: Date,
    
                 onboardTitle: String,
    
                birthday: Date? = nil,
    
                profileImageData: Data? = nil,
    
                email: String? = nil,
    
                phone: String? = nil,
    
                relationships: [Relationship] = [],
    
                employmentHistory: [EmploymentCompany] = [],
    
                 interests: [Interest] = [],
    
                 activities: [Activity] = [],
    
                 customFields: [String: CustomFieldValue] = [:],
    
                 createdDate: Date = Date(),
    
                 lastModifiedDate: Date = Date(),
    
                 isDeleted: Bool = false,
    
                 deletedDate: Date? = nil
    
             ) {
    
                self.id = id
    
                self.firstName = firstName
    
                self.middleName = middleName
    
                self.lastName = lastName
    
                self.preferredName = preferredName
    
                self.currentTitle = currentTitle
    
                self.onboardDate = onboardDate
    
                 self.onboardTitle = onboardTitle
    
                self.birthday = birthday
    
                self.profileImageData = profileImageData
    
                self.email = email
    
                self.phone = phone
    
                self.relationships = relationships
    
                self.employmentHistory = employmentHistory
    
                self.interests = interests
    
                self.activities = activities
    
                self.customFields = customFields
    
                self.createdDate = createdDate
    
                self.lastModifiedDate = lastModifiedDate
    
                self.isDeleted = isDeleted
    
                self.deletedDate = deletedDate
    
            }
    
        
    
            // MARK: - Codable Conformance
    
        
    
            private enum CodingKeys: String, CodingKey {
    
                case id
    
                case firstName
    
                case middleName
    
                case lastName
    
                case preferredName
    
                case currentTitle
    
                case onboardDate
    
                 case onboardTitle
    
                case birthday
    
                case profileImageData
    
                case email
    
                case phone
    
                case relationships
    
                case employmentHistory
    
                case interests
    
                case activities
    
                case customFields
    
                case createdDate
    
                case lastModifiedDate
    
                case isDeleted
    
                case deletedDate
    
            }
    
        
    
            required public init(from decoder: Decoder) throws {
    
                let container = try decoder.container(keyedBy: CodingKeys.self)
    
                self.id = try container.decode(UUID.self, forKey: .id)
    
                self.firstName = try container.decode(String.self, forKey: .firstName)
    
                self.middleName = try container.decodeIfPresent(String.self, forKey: .middleName)
    
                self.lastName = try container.decode(String.self, forKey: .lastName)
    
                self.preferredName = try container.decodeIfPresent(String.self, forKey: .preferredName)
    
                self.currentTitle = try container.decode(String.self, forKey: .currentTitle)
    
                self.onboardDate = try container.decode(Date.self, forKey: .onboardDate)
    
                 self.onboardTitle = try container.decode(String.self, forKey: .onboardTitle)
    
                self.birthday = try container.decodeIfPresent(Date.self, forKey: .birthday)
    
                self.profileImageData = try container.decodeIfPresent(Data.self, forKey: .profileImageData)
    
                self.email = try container.decodeIfPresent(String.self, forKey: .email)
    
                self.phone = try container.decodeIfPresent(String.self, forKey: .phone)
    
                self.relationships = try container.decodeIfPresent([Relationship].self, forKey: .relationships) ?? []
    
                self.employmentHistory = try container.decodeIfPresent([EmploymentCompany].self, forKey: .employmentHistory) ?? []
    
                self.interests = try container.decodeIfPresent([Interest].self, forKey: .interests) ?? []
    
                self.activities = try container.decodeIfPresent([Activity].self, forKey: .activities) ?? []
    
                self.customFields = try container.decode([String: CustomFieldValue].self, forKey: .customFields)
    
                self.createdDate = try container.decode(Date.self, forKey: .createdDate)
    
                self.lastModifiedDate = try container.decode(Date.self, forKey: .lastModifiedDate)
    
                // Soft delete fields with backward compatibility (default to not deleted)
    
                self.isDeleted = try container.decodeIfPresent(Bool.self, forKey: .isDeleted) ?? false
    
                self.deletedDate = try container.decodeIfPresent(Date.self, forKey: .deletedDate)
    
            }
    
        
    
            public func encode(to encoder: Encoder) throws {
    
                var container = encoder.container(keyedBy: CodingKeys.self)
    
                try container.encode(id, forKey: .id)
    
                try container.encode(firstName, forKey: .firstName)
    
                try container.encodeIfPresent(middleName, forKey: .middleName)
    
                try container.encode(lastName, forKey: .lastName)
    
                try container.encodeIfPresent(preferredName, forKey: .preferredName)
    
                try container.encode(currentTitle, forKey: .currentTitle)
    
                try container.encode(onboardDate, forKey: .onboardDate)
    
                 try container.encode(onboardTitle, forKey: .onboardTitle)
    
                try container.encodeIfPresent(birthday, forKey: .birthday)
    
                try container.encodeIfPresent(profileImageData, forKey: .profileImageData)
    
                try container.encodeIfPresent(email, forKey: .email)
    
                try container.encodeIfPresent(phone, forKey: .phone)
    
                try container.encode(relationships, forKey: .relationships)
    
                try container.encode(employmentHistory, forKey: .employmentHistory)
    
                try container.encode(interests, forKey: .interests)
    
                try container.encode(activities, forKey: .activities)
    
                try container.encode(customFields, forKey: .customFields)
    
                try container.encode(createdDate, forKey: .createdDate)
    
                try container.encode(lastModifiedDate, forKey: .lastModifiedDate)
    
                try container.encode(isDeleted, forKey: .isDeleted)
    
                try container.encodeIfPresent(deletedDate, forKey: .deletedDate)
    
            }
}

// MARK: - Computed Properties
public extension Person {
    /// Display name using preferred name if available, otherwise first name
    var displayName: String { preferredName ?? firstName }

    /// Full name combining first, middle (if available), and last name
    var fullName: String {
        var components = [firstName]
        if let middleName = middleName, !middleName.isEmpty { components.append(middleName) }
        components.append(lastName)
        return components.joined(separator: " ")
    }

    /// Employment history ordered with current company (if any) first, then descending by most recent activity.
    /// Sorting key rules:
    /// 1. Current company (isCurrent == true) precedes non-current
    /// 2. For ordering within same current/non-current group, use effectiveEnd = endDate ?? Date.distantFuture
    /// 3. Descending by effectiveEnd; if equal, descending by startDate; if still equal, by companyName
    var orderedEmploymentHistory: [EmploymentCompany] {
        employmentHistory.sorted { a, b in
            if a.isCurrent != b.isCurrent { return a.isCurrent && !b.isCurrent }
            let aEnd = a.endDate ?? Date.distantFuture
            let bEnd = b.endDate ?? Date.distantFuture
            if aEnd != bEnd { return aEnd > bEnd }
            if a.startDate != b.startDate { return a.startDate > b.startDate }
            return a.companyName.localizedCaseInsensitiveCompare(b.companyName) == .orderedAscending
        }
    }

    /// Relationships ordered with prioritized semantic grouping.
    /// Ordering rules (Implementation Notes AH, AJ):
    /// 1. Spouse first (if multiple: earlier anniversary first; if anniversary missing tie-break by name)
    /// 2. Children (son/daughter) next: with known birthdays first (oldest -> youngest), then without (name ascending)
    /// 3. Remaining types in priority order: Partner, Parent, Sibling, Other
    /// 4. Within remaining types: display label ascending then name ascending
    /// 5. Stable deterministic ordering with consistent tie-breakers for repeatability and snapshot hashing
    var orderedRelationships: [Relationship] {
        relationships.sorted { a, b in
            func isChildType(_ t: RelationshipType) -> Bool { t == .son || t == .daughter }
            func weight(_ r: Relationship) -> Int {
                switch r.type {
                case .spouse: return 0
                case .son, .daughter: return 1
                case .partner: return 2
                case .parent: return 3
                case .sibling: return 4
                case .other: return 5
                }
            }
            let wa = weight(a), wb = weight(b)
            if wa != wb { return wa < wb }
            // Spouse tie-breakers (anniversary earlier date indicates longer relationship shown first)
            if a.type == .spouse && b.type == .spouse {
                switch (a.anniversary, b.anniversary) {
                case let (aa?, bb?) where aa != bb: return aa < bb
                case (_?, nil): return true
                case (nil, _?): return false
                default: break
                }
            }
            // Child (son/daughter) tie-breakers
            if isChildType(a.type) && isChildType(b.type) {
                switch (a.birthday, b.birthday) {
                case let (ba?, bb?) where ba != bb: return ba < bb // oldest (earlier date) first
                case (_?, nil): return true  // birthday-known before unknown
                case (nil, _?): return false
                default: break
                }
            }
            // Fallback tie-breakers for all types
            let labelCompare = a.displayLabel.localizedCaseInsensitiveCompare(b.displayLabel)
            if labelCompare != .orderedSame { return labelCompare == .orderedAscending }
            return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
        }
    }

    /// SwiftUI `Image` created from `profileImageData`, or `nil` if no data.
    var profileImage: Image? {
        guard let data = profileImageData else { return nil }
#if os(macOS)
        guard let nsImage = NSImage(data: data) else { return nil }
        return Image(nsImage: nsImage)
#else
        guard let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
#endif
    }

    /// Years since onboard date
    var yearsWithCompany: Int {
        Calendar.current.dateComponents([.year], from: onboardDate, to: Date()).year ?? 0
    }

    /// Age if birthday is available
    var age: Int? {
        guard let birthday = birthday else { return nil }
        return Calendar.current.dateComponents([.year], from: birthday, to: Date()).year
    }

    /// Initials from first and last name
    var initials: String {
        let firstInitial = firstName.first?.uppercased() ?? ""
        let lastInitial = lastName.first?.uppercased() ?? ""
        return firstInitial + lastInitial
    }

    /// Current employment (companies where isCurrent == true)
    var currentEmployment: [EmploymentCompany] {
        employmentHistory.filter { $0.isCurrent }
    }
}

// MARK: - Mutating Methods
public extension Person {
    /// Update the last modified date
    func updateLastModified() {
        lastModifiedDate = Date()
    }
    
    /// Add or update a custom field
    func setCustomField(_ key: String, value: CustomFieldValue) {
        customFields[key] = value
        updateLastModified()
    }
    
    /// Remove a custom field
    func removeCustomField(_ key: String) {
        customFields.removeValue(forKey: key)
        updateLastModified()
    }
    
    /// Add a relationship
    func addRelationship(_ relationship: Relationship) {
        relationships.append(relationship)
        updateLastModified()
    }
    
    /// Remove a relationship
    func removeRelationship(withId id: UUID) {
        relationships.removeAll { $0.id == id }
        updateLastModified()
    }
}

// MARK: - SoftDeletable Conformance
extension Person: SoftDeletable {
    // Properties are already implemented in the main class
    // This extension provides the protocol conformance
}
