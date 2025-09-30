import Foundation
import SwiftData

/// Application settings
@Model
public final class AppSettings {
    public var biographicalDisplay: BiographicalDisplaySettings
    public var customFieldDefinitions: [CustomFieldDefinition]
    
    public init(
        biographicalDisplay: BiographicalDisplaySettings = BiographicalDisplaySettings(),
        customFieldDefinitions: [CustomFieldDefinition] = []
    ) {
        self.biographicalDisplay = biographicalDisplay
        self.customFieldDefinitions = customFieldDefinitions
    }
    

}

/// Settings for configuring biographical information display  
public struct BiographicalDisplaySettings {
    public var showBirthday: Bool
    public var showAge: Bool
    public var showOnboardDate: Bool
    public var showYearsWithCompany: Bool
    public var showTitleHistory: Bool
    public var showRelationships: Bool
    public var showCustomFields: Bool
    public var visibleCustomFields: Set<String>
    public var fieldDisplayOrder: [BiographicalField]
    
    public init(
        showBirthday: Bool = true,
        showAge: Bool = true,
        showOnboardDate: Bool = true,
        showYearsWithCompany: Bool = true,
        showTitleHistory: Bool = false,
        showRelationships: Bool = true,
        showCustomFields: Bool = true,
        visibleCustomFields: Set<String> = [],
        fieldDisplayOrder: [BiographicalField] = BiographicalField.defaultOrder
    ) {
        self.showBirthday = showBirthday
        self.showAge = showAge
        self.showOnboardDate = showOnboardDate
        self.showYearsWithCompany = showYearsWithCompany
        self.showTitleHistory = showTitleHistory
        self.showRelationships = showRelationships
        self.showCustomFields = showCustomFields
        self.visibleCustomFields = visibleCustomFields
        self.fieldDisplayOrder = fieldDisplayOrder
    }
}

// MARK: - Manual Codable Conformance
extension BiographicalDisplaySettings: Codable {
    nonisolated public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.showBirthday = try container.decode(Bool.self, forKey: .showBirthday)
        self.showAge = try container.decode(Bool.self, forKey: .showAge)
        self.showOnboardDate = try container.decode(Bool.self, forKey: .showOnboardDate)
        self.showYearsWithCompany = try container.decode(Bool.self, forKey: .showYearsWithCompany)
        self.showTitleHistory = try container.decode(Bool.self, forKey: .showTitleHistory)
        self.showRelationships = try container.decode(Bool.self, forKey: .showRelationships)
        self.showCustomFields = try container.decode(Bool.self, forKey: .showCustomFields)
        self.visibleCustomFields = try container.decode(Set<String>.self, forKey: .visibleCustomFields)
        self.fieldDisplayOrder = try container.decode([BiographicalField].self, forKey: .fieldDisplayOrder)
    }
    
    nonisolated public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(showBirthday, forKey: .showBirthday)
        try container.encode(showAge, forKey: .showAge)
        try container.encode(showOnboardDate, forKey: .showOnboardDate)
        try container.encode(showYearsWithCompany, forKey: .showYearsWithCompany)
        try container.encode(showTitleHistory, forKey: .showTitleHistory)
        try container.encode(showRelationships, forKey: .showRelationships)
        try container.encode(showCustomFields, forKey: .showCustomFields)
        try container.encode(visibleCustomFields, forKey: .visibleCustomFields)
        try container.encode(fieldDisplayOrder, forKey: .fieldDisplayOrder)
    }
    
    private enum CodingKeys: String, CodingKey {
        case showBirthday, showAge, showOnboardDate, showYearsWithCompany
        case showTitleHistory, showRelationships, showCustomFields
        case visibleCustomFields, fieldDisplayOrder
    }
}

/// Represents different biographical fields that can be displayed
public enum BiographicalField: String, CaseIterable, Codable, Sendable { 
    case birthday = "Birthday"
    case age = "Age"
    case onboardDate = "Onboard Date"
    case yearsWithCompany = "Years with Company"
    case titleHistory = "Title History"
    case relationships = "Relationships"
    case customFields = "Custom Fields"
    
    public var displayName: String {
        return rawValue
    }
    
    /// Default order for displaying biographical fields
    public static let defaultOrder: [BiographicalField] = [
        .birthday,
        .age,
        .onboardDate,
        .yearsWithCompany,
        .relationships,
        .customFields,
        .titleHistory
    ]
}

// MARK: - Settings Management
public extension AppSettings {
    /// Add a new custom field definition
    func addCustomFieldDefinition(_ definition: CustomFieldDefinition) {
        customFieldDefinitions.append(definition)
        // Sort by display order
        customFieldDefinitions.sort { $0.displayOrder < $1.displayOrder }
    }
    
    /// Remove a custom field definition
    func removeCustomFieldDefinition(withId id: UUID) {
        customFieldDefinitions.removeAll { $0.id == id }
    }
    
    /// Update a custom field definition
    func updateCustomFieldDefinition(_ definition: CustomFieldDefinition) {
        if let index = customFieldDefinitions.firstIndex(where: { $0.id == definition.id }) {
            customFieldDefinitions[index] = definition
            customFieldDefinitions.sort { $0.displayOrder < $1.displayOrder }
        }
    }
    
    /// Get custom field definitions that should be visible in biography
    var visibleCustomFieldDefinitions: [CustomFieldDefinition] {
        return customFieldDefinitions
            .filter { $0.isVisibleInBiography }
            .sorted { $0.displayOrder < $1.displayOrder }
    }
}
