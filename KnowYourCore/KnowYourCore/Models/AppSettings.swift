import Foundation
import SwiftData

/// Application settings
@Model
public final class AppSettings: Codable, Sendable {
    public var biographicalDisplay: BiographicalDisplaySettings
    public var customFieldDefinitions: [CustomFieldDefinition]
    
    public init(
        biographicalDisplay: BiographicalDisplaySettings = BiographicalDisplaySettings(),
        customFieldDefinitions: [CustomFieldDefinition] = []
    ) {
        self.biographicalDisplay = biographicalDisplay
        self.customFieldDefinitions = customFieldDefinitions
    }
    
    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case biographicalDisplay
        case customFieldDefinitions
    }

    required public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.biographicalDisplay = try container.decode(BiographicalDisplaySettings.self, forKey: .biographicalDisplay)
        self.customFieldDefinitions = try container.decode([CustomFieldDefinition].self, forKey: .customFieldDefinitions)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(biographicalDisplay, forKey: .biographicalDisplay)
        try container.encode(customFieldDefinitions, forKey: .customFieldDefinitions)
    }
}

/// Settings for configuring biographical information display
public struct BiographicalDisplaySettings: Codable, Sendable {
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
