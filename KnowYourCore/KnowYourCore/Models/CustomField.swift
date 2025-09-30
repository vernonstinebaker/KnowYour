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
}

/// Types of custom fields supported in the application
public enum CustomFieldType: String, CaseIterable, Codable, Sendable {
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