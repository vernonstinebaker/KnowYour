import Foundation

/// Codable data transfer object for AppSettings to avoid making the @Model directly Codable
public struct AppSettingsDTO: Codable, Sendable {
    public var id: UUID? // optional for backward compatibility with older exports
    public var biographicalDisplay: BiographicalDisplaySettings
    public var customFieldDefinitions: [CustomFieldDefinition]
    
    public init(id: UUID? = nil, biographicalDisplay: BiographicalDisplaySettings, customFieldDefinitions: [CustomFieldDefinition]) {
        self.id = id
        self.biographicalDisplay = biographicalDisplay
        self.customFieldDefinitions = customFieldDefinitions
    }
    
    public init(model: AppSettings) {
        self.id = model.id
        self.biographicalDisplay = model.biographicalDisplay
        self.customFieldDefinitions = model.customFieldDefinitions
    }
    
    // Tolerant decoding: default missing arrays; ignore unknown keys
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id)
        self.biographicalDisplay = try container.decodeIfPresent(BiographicalDisplaySettings.self, forKey: .biographicalDisplay) ?? BiographicalDisplaySettings()
        self.customFieldDefinitions = try container.decodeIfPresent([CustomFieldDefinition].self, forKey: .customFieldDefinitions) ?? []
    }
    
    public func toModel() -> AppSettings {
        AppSettings(
            id: id ?? UUID(),
            biographicalDisplay: biographicalDisplay,
            customFieldDefinitions: customFieldDefinitions
        )
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, biographicalDisplay, customFieldDefinitions
    }
}
