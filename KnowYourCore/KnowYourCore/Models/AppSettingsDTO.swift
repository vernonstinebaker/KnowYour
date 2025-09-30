import Foundation

/// Codable data transfer object for AppSettings to avoid making the @Model directly Codable
struct AppSettingsDTO: Codable {
    var biographicalDisplay: BiographicalDisplaySettings
    var customFieldDefinitions: [CustomFieldDefinition]
    
    init(biographicalDisplay: BiographicalDisplaySettings, customFieldDefinitions: [CustomFieldDefinition]) {
        self.biographicalDisplay = biographicalDisplay
        self.customFieldDefinitions = customFieldDefinitions
    }
    
    init(model: AppSettings) {
        self.biographicalDisplay = model.biographicalDisplay
        self.customFieldDefinitions = model.customFieldDefinitions
    }
    
    func toModel() -> AppSettings {
        AppSettings(
            biographicalDisplay: biographicalDisplay,
            customFieldDefinitions: customFieldDefinitions
        )
    }
}
