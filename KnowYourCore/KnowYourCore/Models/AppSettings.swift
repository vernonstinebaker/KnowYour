import Foundation
import SwiftData

/// Helper for encoding/decoding biographical settings independent of actor isolation
enum BiographicalDisplayCodec {
    nonisolated static func encode(_ settings: BiographicalDisplaySettings) -> Data {
        (try? JSONEncoder().encode(settings)) ?? Data()
    }
    
    nonisolated static func decode(_ data: Data) -> BiographicalDisplaySettings {
        if let decoded = try? JSONDecoder().decode(BiographicalDisplaySettings.self, from: data) {
            return decoded
        }
        return BiographicalDisplaySettings()
    }
}

/// Application settings
@Model
public final class AppSettings {
    /// Stable identity for settings object (export/import & tests depend on this)
    @Attribute(.unique) public var id: UUID
    // Store biographical display settings as encoded Data to avoid SwiftData transformable ambiguity
    // This keeps BiographicalDisplaySettings as a plain struct and isolates persistence concerns.
    private var biographicalDisplayData: Data
    public var customFieldDefinitions: [CustomFieldDefinition]
    
    public init(
        id: UUID = UUID(),
        biographicalDisplay: BiographicalDisplaySettings = BiographicalDisplaySettings(),
        customFieldDefinitions: [CustomFieldDefinition] = []
    ) {
        self.id = id
        self.biographicalDisplayData = BiographicalDisplayCodec.encode(biographicalDisplay)
        self.customFieldDefinitions = customFieldDefinitions
    }
    
    public var biographicalDisplay: BiographicalDisplaySettings {
        get {
            BiographicalDisplayCodec.decode(biographicalDisplayData)
        }
        set {
            biographicalDisplayData = BiographicalDisplayCodec.encode(newValue)
        }
    }
}

/// Settings for configuring biographical information display  
public struct BiographicalDisplaySettings: Sendable {
    public var showBirthday: Bool
    public var showAge: Bool
    public var showOnboardDate: Bool
    public var showYearsWithCompany: Bool
    public var showTitleHistory: Bool
    public var showRelationships: Bool
    public var showCustomFields: Bool
    public var visibleCustomFields: Set<String>
    public var fieldDisplayOrder: [BiographicalField]
    
    public nonisolated init(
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
    public nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        // Use tolerant decoding with defaults when keys are missing
        // Defaults mirror the memberwise init defaults above
        self.showBirthday = try container.decodeIfPresent(Bool.self, forKey: .showBirthday) ?? true
        self.showAge = try container.decodeIfPresent(Bool.self, forKey: .showAge) ?? true
        self.showOnboardDate = try container.decodeIfPresent(Bool.self, forKey: .showOnboardDate) ?? true
        self.showYearsWithCompany = try container.decodeIfPresent(Bool.self, forKey: .showYearsWithCompany) ?? true
        self.showTitleHistory = try container.decodeIfPresent(Bool.self, forKey: .showTitleHistory) ?? false
        self.showRelationships = try container.decodeIfPresent(Bool.self, forKey: .showRelationships) ?? true
        self.showCustomFields = try container.decodeIfPresent(Bool.self, forKey: .showCustomFields) ?? true
        self.visibleCustomFields = try container.decodeIfPresent(Set<String>.self, forKey: .visibleCustomFields) ?? []
        // Decode display order as array of strings (tolerant, case/format insensitive, ignore unknown)
        if let rawOrder = try container.decodeIfPresent([String].self, forKey: .fieldDisplayOrder) {
            self.fieldDisplayOrder = rawOrder.compactMap { BiographicalField.fromAnyString($0) }
            if self.fieldDisplayOrder.isEmpty { self.fieldDisplayOrder = BiographicalField.defaultOrder }
        } else {
            self.fieldDisplayOrder = BiographicalField.defaultOrder
        }
    }
    
    public nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(showBirthday, forKey: .showBirthday)
        try container.encode(showAge, forKey: .showAge)
        try container.encode(showOnboardDate, forKey: .showOnboardDate)
        try container.encode(showYearsWithCompany, forKey: .showYearsWithCompany)
        try container.encode(showTitleHistory, forKey: .showTitleHistory)
        try container.encode(showRelationships, forKey: .showRelationships)
        try container.encode(showCustomFields, forKey: .showCustomFields)
        try container.encode(visibleCustomFields, forKey: .visibleCustomFields)
        // Encode using canonical rawValue ordering
        try container.encode(fieldDisplayOrder.map { $0.rawValue }, forKey: .fieldDisplayOrder)
    }
    
    private enum CodingKeys: String, CodingKey {
        case showBirthday, showAge, showOnboardDate, showYearsWithCompany
        case showTitleHistory, showRelationships, showCustomFields
        case visibleCustomFields, fieldDisplayOrder
    }
}

/// Represents different biographical fields that can be displayed
public enum BiographicalField: String, CaseIterable, Sendable { 
    case birthday = "Birthday"
    case age = "Age"
    case onboardDate = "Onboard Date"
    case yearsWithCompany = "Years with Company"
    case titleHistory = "Title History"
    case relationships = "Relationships"
    case customFields = "Custom Fields"
    
    public var displayName: String { rawValue }
    
    /// Default order for displaying biographical fields
    public nonisolated(unsafe) static let defaultOrder: [BiographicalField] = [
        .birthday,
        .age,
        .onboardDate,
        .yearsWithCompany,
        .relationships,
        .customFields,
        .titleHistory
    ]
    
    /// Tolerant mapping from various serialized forms (lowercase, camelCase, rawValue, etc.)
    nonisolated static func fromAnyString(_ string: String) -> BiographicalField? {
        let normalized = string.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "")
            .lowercased()
        switch normalized {
        case "birthday": return .birthday
        case "age": return .age
        case "onboarddate": return .onboardDate
        case "yearswithcompany": return .yearsWithCompany
        case "titlehistory": return .titleHistory
        case "relationships": return .relationships
        case "customfields": return .customFields
        default: return nil
        }
    }
}

extension BiographicalField: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let value = try container.decode(String.self)
        if let field = BiographicalField.fromAnyString(value) {
            self = field
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unknown BiographicalField value: \(value)")
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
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
