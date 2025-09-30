import Foundation

/// Codable data transfer object for AppSettings to avoid making the @Model directly Codable
public struct AppSettingsDTO: Codable {
    public var biographicalDisplay: BiographicalDisplaySettings
    public var customFieldDefinitions: [CustomFieldDefinition]
    
    public init(biographicalDisplay: BiographicalDisplaySettings, customFieldDefinitions: [CustomFieldDefinition]) {
        self.biographicalDisplay = biographicalDisplay
        self.customFieldDefinitions = customFieldDefinitions
    }
    
    @MainActor public init(model: AppSettings) {
        self.biographicalDisplay = model.biographicalDisplay
        self.customFieldDefinitions = model.customFieldDefinitions
    }
    
    @MainActor public func toModel() -> AppSettings {
        AppSettings(
            biographicalDisplay: biographicalDisplay,
            customFieldDefinitions: customFieldDefinitions
        )
    }
}
