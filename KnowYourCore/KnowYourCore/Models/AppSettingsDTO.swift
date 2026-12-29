import Foundation

/// Codable data transfer object for AppSettings to avoid making the @Model directly Codable
public struct AppSettingsDTO: Codable, Sendable {
    public var id: UUID? // optional for backward compatibility with older exports
    public var biographicalDisplay: BiographicalDisplaySettings
    public var customFieldDefinitions: [CustomFieldDefinition]
    public var notificationSettings: NotificationSettings

    public init(
        id: UUID? = nil,
        biographicalDisplay: BiographicalDisplaySettings,
        customFieldDefinitions: [CustomFieldDefinition],
        notificationSettings: NotificationSettings = NotificationSettings()
    ) {
        self.id = id
        self.biographicalDisplay = biographicalDisplay
        self.customFieldDefinitions = customFieldDefinitions
        self.notificationSettings = notificationSettings
    }

    public init(model: AppSettings) {
        id = model.id
        biographicalDisplay = model.biographicalDisplay
        customFieldDefinitions = model.customFieldDefinitions
        notificationSettings = model.notificationSettings
    }

    /// Tolerant decoding: default missing arrays; ignore unknown keys
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id)
        biographicalDisplay = try container.decodeIfPresent(
            BiographicalDisplaySettings.self,
            forKey: .biographicalDisplay
        ) ?? BiographicalDisplaySettings()
        customFieldDefinitions = try container.decodeIfPresent(
            [CustomFieldDefinition].self,
            forKey: .customFieldDefinitions
        ) ?? []
        notificationSettings = try container
            .decodeIfPresent(NotificationSettings.self, forKey: .notificationSettings) ?? NotificationSettings()
    }

    public func toModel() -> AppSettings {
        AppSettings(
            id: id ?? UUID(),
            biographicalDisplay: biographicalDisplay,
            notificationSettings: notificationSettings,
            customFieldDefinitions: customFieldDefinitions
        )
    }

    private enum CodingKeys: String, CodingKey {
        case id, biographicalDisplay, customFieldDefinitions, notificationSettings
    }
}
