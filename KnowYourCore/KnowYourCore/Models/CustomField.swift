import Foundation

/// Represents a custom field value that can be various types
public enum CustomFieldValue: Codable, Hashable, Sendable {
    case text(String)
    case number(Double)
    case date(Date)
    case boolean(Bool)
    case url(URL)
    
    public var displayValue: String {
        switch self {
        case .text(let value):
            return value
        case .number(let value):
            return String(value)
        case .date(let value):
            return DateFormatter.medium.string(from: value)
        case .boolean(let value):
            return value ? "Yes" : "No"
        case .url(let value):
            return value.absoluteString
        }
    }
    
    public var stringValue: String? {
        switch self {
        case .text(let value):
            return value
        case .url(let value):
            return value.absoluteString
        default:
            return nil
        }
    }
    
    public var numberValue: Double? {
        switch self {
        case .number(let value):
            return value
        default:
            return nil
        }
    }
    
    public var dateValue: Date? {
        switch self {
        case .date(let value):
            return value
        default:
            return nil
        }
    }
    
    public var boolValue: Bool? {
        switch self {
        case .boolean(let value):
            return value
        default:
            return nil
        }
    }
    
    public var urlValue: URL? {
        switch self {
        case .url(let value):
            return value
        default:
            return nil
        }
    }
}

/// Defines the structure of a custom field
public struct CustomFieldDefinition: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let name: String
    public let type: CustomFieldType
    public let isRequired: Bool
    public let displayOrder: Int
    public let isVisibleInBiography: Bool
    
    public init(
        id: UUID = UUID(),
        name: String,
        type: CustomFieldType,
        isRequired: Bool = false,
        displayOrder: Int = 0,
        isVisibleInBiography: Bool = true
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.isRequired = isRequired
        self.displayOrder = displayOrder
        self.isVisibleInBiography = isVisibleInBiography
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, name, type, isRequired, displayOrder, isVisibleInBiography
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.name = try container.decode(String.self, forKey: .name)
        self.type = try container.decode(CustomFieldType.self, forKey: .type)
        self.isRequired = try container.decodeIfPresent(Bool.self, forKey: .isRequired) ?? false
        self.displayOrder = try container.decodeIfPresent(Int.self, forKey: .displayOrder) ?? 0
        // Default visibility to true if missing to maintain backward compatibility
        self.isVisibleInBiography = try container.decodeIfPresent(Bool.self, forKey: .isVisibleInBiography) ?? true
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(type, forKey: .type)
        try container.encode(isRequired, forKey: .isRequired)
        try container.encode(displayOrder, forKey: .displayOrder)
        try container.encode(isVisibleInBiography, forKey: .isVisibleInBiography)
    }
}

/// Types of custom fields supported in the application
public enum CustomFieldType: String, CaseIterable, Sendable { // Custom Codable below for tolerant decoding
    /// Free-form text input field
    case text = "Text"
    /// Numeric input field for integers and decimals
    case number = "Number"
    /// Date picker field for temporal values
    case date = "Date"
    /// Boolean toggle field for yes/no values
    case boolean = "Yes/No"
    /// URL input field with validation
    case url = "URL"
    
    /// Human-readable display name for the field type
    public var displayName: String {
        return rawValue
    }
    
    /// Creates a sensible default value for this field type
    /// - Returns: A CustomFieldValue with appropriate default content
    public func defaultValue() -> CustomFieldValue {
        switch self {
        case .text:
            return .text("")
        case .number:
            return .number(0)
        case .date:
            return .date(Date())
        case .boolean:
            return .boolean(false)
        case .url:
            return .url(URL(string: "https://")!)
        }
    }
    
    // Tolerant mapping from loose serialized forms
    public static func fromAnyString(_ raw: String) -> CustomFieldType? {
        let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch normalized {
        case "text": return .text
        case "number": return .number
        case "date": return .date
        case "yes/no", "boolean", "bool": return .boolean
        case "url": return .url
        default: return nil
        }
    }
}

extension CustomFieldType: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        if let value = CustomFieldType.fromAnyString(raw) {
            self = value
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot initialize CustomFieldType from invalid String value \(raw)")
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(self.rawValue)
    }
}

// MARK: - DateFormatter Extension
private extension DateFormatter {
    static let medium: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}