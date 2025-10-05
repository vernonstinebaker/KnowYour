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

/// Helper for encoding/decoding notification settings independent of actor isolation
enum NotificationSettingsCodec {
    nonisolated static func encode(_ settings: NotificationSettings) -> Data {
        (try? JSONEncoder().encode(settings)) ?? Data()
    }
    
    nonisolated static func decode(_ data: Data) -> NotificationSettings {
        if let decoded = try? JSONDecoder().decode(NotificationSettings.self, from: data) {
            return decoded
        }
        return NotificationSettings()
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
    // Store notification settings as encoded Data following the same pattern
    private var notificationSettingsData: Data
    public var customFieldDefinitions: [CustomFieldDefinition]
    
    public init(
        id: UUID = UUID(),
        biographicalDisplay: BiographicalDisplaySettings = BiographicalDisplaySettings(),
        notificationSettings: NotificationSettings = NotificationSettings(),
        customFieldDefinitions: [CustomFieldDefinition] = []
    ) {
        self.id = id
        self.biographicalDisplayData = BiographicalDisplayCodec.encode(biographicalDisplay)
        self.notificationSettingsData = NotificationSettingsCodec.encode(notificationSettings)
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
    
    public var notificationSettings: NotificationSettings {
        get {
            NotificationSettingsCodec.decode(notificationSettingsData)
        }
        set {
            notificationSettingsData = NotificationSettingsCodec.encode(newValue)
        }
    }
}

/// Settings for configuring biographical information display  
public struct BiographicalDisplaySettings: Sendable {
    public var showBirthday: Bool
    public var showAge: Bool
    public var showOnboardDate: Bool
    public var showYearsWithCompany: Bool

    public var showRelationships: Bool
    public var showCustomFields: Bool
    public var visibleCustomFields: Set<String>
    public var fieldDisplayOrder: [BiographicalField]
    
    public nonisolated init(
        showBirthday: Bool = true,
        showAge: Bool = true,
        showOnboardDate: Bool = true,
        showYearsWithCompany: Bool = true,

        showRelationships: Bool = true,
        showCustomFields: Bool = true,
        visibleCustomFields: Set<String> = [],
        fieldDisplayOrder: [BiographicalField] = BiographicalField.defaultOrder
    ) {
        self.showBirthday = showBirthday
        self.showAge = showAge
        self.showOnboardDate = showOnboardDate
        self.showYearsWithCompany = showYearsWithCompany

        self.showRelationships = showRelationships
        self.showCustomFields = showCustomFields
        self.visibleCustomFields = visibleCustomFields
        self.fieldDisplayOrder = fieldDisplayOrder
    }
}

/// Settings for configuring notification preferences
public struct NotificationSettings: Sendable {
    public var isEnabled: Bool
    public var reminderDaysInAdvance: [NotificationCategory: Int]
    public var enabledCategories: Set<NotificationCategory>
    public var quietHours: [ClosedRange<Int>]
    public var perPersonOverrides: [UUID: PersonReminderSettings]
    
    public nonisolated init(
        isEnabled: Bool = true,
        reminderDaysInAdvance: [NotificationCategory: Int] = [
            .birthdays: 1,
            .workAnniversaries: 3,
            .customEvents: 1
        ],
        enabledCategories: Set<NotificationCategory> = Set(NotificationCategory.allCases),
        quietHours: [ClosedRange<Int>] = [22...24, 0...8],
        perPersonOverrides: [UUID: PersonReminderSettings] = [:]
    ) {
        self.isEnabled = isEnabled
        self.reminderDaysInAdvance = reminderDaysInAdvance
        self.enabledCategories = enabledCategories
        self.quietHours = quietHours
        self.perPersonOverrides = perPersonOverrides
    }
}

/// Categories of notifications that can be scheduled
public enum NotificationCategory: String, CaseIterable, Sendable {
    case birthdays = "Birthdays"
    case workAnniversaries = "Work Anniversaries"
    case customEvents = "Custom Events"
    
    public var displayName: String { rawValue }
}

/// Per-person reminder settings override
public struct PersonReminderSettings: Sendable, Codable {
    public var customReminderDays: Int?
    public var isEnabled: Bool
    public var preferredNotificationTime: Date?
    
    public init(
        customReminderDays: Int? = nil,
        isEnabled: Bool = true,
        preferredNotificationTime: Date? = nil
    ) {
        self.customReminderDays = customReminderDays
        self.isEnabled = isEnabled
        self.preferredNotificationTime = preferredNotificationTime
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

        try container.encode(showRelationships, forKey: .showRelationships)
        try container.encode(showCustomFields, forKey: .showCustomFields)
        try container.encode(visibleCustomFields, forKey: .visibleCustomFields)
        // Encode using canonical rawValue ordering
        try container.encode(fieldDisplayOrder.map { $0.rawValue }, forKey: .fieldDisplayOrder)
    }
    
    private enum CodingKeys: String, CodingKey {
        case showBirthday, showAge, showOnboardDate, showYearsWithCompany
        case showRelationships, showCustomFields
        case visibleCustomFields, fieldDisplayOrder
    }
}

// MARK: - NotificationSettings Codable Conformance
extension NotificationSettings: Codable {
    public nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        self.reminderDaysInAdvance = try container.decodeIfPresent([NotificationCategory: Int].self, forKey: .reminderDaysInAdvance) ?? [
            .birthdays: 1,
            .workAnniversaries: 3,
            .customEvents: 1
        ]
        self.enabledCategories = try container.decodeIfPresent(Set<NotificationCategory>.self, forKey: .enabledCategories) ?? Set(NotificationCategory.allCases)
        self.quietHours = try container.decodeIfPresent([ClosedRange<Int>].self, forKey: .quietHours) ?? [22...24, 0...8]
        self.perPersonOverrides = try container.decodeIfPresent([UUID: PersonReminderSettings].self, forKey: .perPersonOverrides) ?? [:]
    }
    
    public nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(isEnabled, forKey: .isEnabled)
        try container.encode(reminderDaysInAdvance, forKey: .reminderDaysInAdvance)
        try container.encode(enabledCategories, forKey: .enabledCategories)
        try container.encode(quietHours, forKey: .quietHours)
        try container.encode(perPersonOverrides, forKey: .perPersonOverrides)
    }
    
    private enum CodingKeys: String, CodingKey {
        case isEnabled, reminderDaysInAdvance, enabledCategories, quietHours, perPersonOverrides
    }
}

/// Represents different biographical fields that can be displayed
public enum BiographicalField: String, CaseIterable, Sendable { 
    case birthday = "Birthday"
    case age = "Age"
    case onboardDate = "Onboard Date"
    case yearsWithCompany = "Years with Company"

    case relationships = "Relationships"
    case customFields = "Custom Fields"
    
    public var displayName: String { rawValue }
    
    /// Default order for displaying biographical fields
    public nonisolated static let defaultOrder: [BiographicalField] = [
        .birthday,
        .age,
        .onboardDate,
        .yearsWithCompany,
        .relationships,
        .customFields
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

extension NotificationCategory: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let value = try container.decode(String.self)
        if let category = NotificationCategory(rawValue: value) {
            self = category
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unknown NotificationCategory value: \(value)")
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
