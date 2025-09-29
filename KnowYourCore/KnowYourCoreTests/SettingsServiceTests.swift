import Testing
import Foundation\nimport SwiftData
@testable import KnowYourCore

struct SettingsServiceTests {
    
    @Test func testSettingsServiceInitialization() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))\n        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        #expect(settingsService.settings.customFieldDefinitions.isEmpty)
        #expect(settingsService.settings.biographicalDisplay.showBirthday == true)
        #expect(settingsService.settings.biographicalDisplay.showAge == true)
    }
    
    @Test func testLoadSettings() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))\n        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        // Create custom settings
        let customDisplay = BiographicalDisplaySettings(showBirthday: false, showAge: false)
        let customSettings = AppSettings(biographicalDisplay: customDisplay)
        
        // Save settings directly to persistence
        try await persistenceService.saveSettings(customSettings)
        
        // Load settings through service
        await settingsService.loadSettings()
        
        #expect(settingsService.settings.biographicalDisplay.showBirthday == false)
        #expect(settingsService.settings.biographicalDisplay.showAge == false)
    }
    
    @Test func testUpdateBiographicalSettings() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))\n        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        let newDisplaySettings = BiographicalDisplaySettings(
            showBirthday: false,
            showAge: true,
            showOnboardDate: false,
            showYearsWithCompany: true,
            showTitleHistory: true,
            showRelationships: false,
            showCustomFields: true
        )
        
        try await settingsService.updateBiographicalSettings(newDisplaySettings)
        
        #expect(settingsService.settings.biographicalDisplay.showBirthday == false)
        #expect(settingsService.settings.biographicalDisplay.showAge == true)
        #expect(settingsService.settings.biographicalDisplay.showOnboardDate == false)
        #expect(settingsService.settings.biographicalDisplay.showYearsWithCompany == true)
        #expect(settingsService.settings.biographicalDisplay.showTitleHistory == true)
        #expect(settingsService.settings.biographicalDisplay.showRelationships == false)
        #expect(settingsService.settings.biographicalDisplay.showCustomFields == true)
    }
    
    @Test func testAddCustomFieldDefinition() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))\n        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        let definition = CustomFieldDefinition(
            name: "Department",
            type: .text,
            isRequired: true,
            displayOrder: 1
        )
        
        try await settingsService.addCustomFieldDefinition(definition)
        
        #expect(settingsService.settings.customFieldDefinitions.count == 1)
        #expect(settingsService.settings.customFieldDefinitions.first?.name == "Department")
        #expect(settingsService.settings.customFieldDefinitions.first?.type == .text)
        #expect(settingsService.settings.customFieldDefinitions.first?.isRequired == true)
    }
    
    @Test func testRemoveCustomFieldDefinition() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))\n        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        let definition1 = CustomFieldDefinition(name: "Department", type: .text)
        let definition2 = CustomFieldDefinition(name: "Employee ID", type: .number)
        
        try await settingsService.addCustomFieldDefinition(definition1)
        try await settingsService.addCustomFieldDefinition(definition2)
        
        #expect(settingsService.settings.customFieldDefinitions.count == 2)
        
        try await settingsService.removeCustomFieldDefinition(withId: definition1.id)
        
        #expect(settingsService.settings.customFieldDefinitions.count == 1)
        #expect(settingsService.settings.customFieldDefinitions.first?.name == "Employee ID")
    }
    
    @Test func testUpdateCustomFieldDefinition() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))\n        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        let originalDefinition = CustomFieldDefinition(
            name: "Department",
            type: .text,
            displayOrder: 1
        )
        
        try await settingsService.addCustomFieldDefinition(originalDefinition)
        
        let updatedDefinition = CustomFieldDefinition(
            id: originalDefinition.id,
            name: "Department Updated",
            type: .text,
            isRequired: true,
            displayOrder: 5
        )
        
        try await settingsService.updateCustomFieldDefinition(updatedDefinition)
        
        #expect(settingsService.settings.customFieldDefinitions.count == 1)
        #expect(settingsService.settings.customFieldDefinitions.first?.name == "Department Updated")
        #expect(settingsService.settings.customFieldDefinitions.first?.isRequired == true)
        #expect(settingsService.settings.customFieldDefinitions.first?.displayOrder == 5)
    }
    
    @Test func testVisibleBiographicalFields() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))\n        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        let customDisplaySettings = BiographicalDisplaySettings(
            showBirthday: true,
            showAge: false,
            showOnboardDate: true,
            showYearsWithCompany: false,
            showTitleHistory: true,
            showRelationships: false,
            showCustomFields: true
        )
        
        try await settingsService.updateBiographicalSettings(customDisplaySettings)
        
        let visibleFields = settingsService.visibleBiographicalFields
        
        #expect(visibleFields.contains(.birthday))
        #expect(!visibleFields.contains(.age))
        #expect(visibleFields.contains(.onboardDate))
        #expect(!visibleFields.contains(.yearsWithCompany))
        #expect(visibleFields.contains(.titleHistory))
        #expect(!visibleFields.contains(.relationships))
        #expect(visibleFields.contains(.customFields))
    }
    
    @Test func testPersistenceIntegration() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))\n        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService1 = SettingsService(persistenceService: persistenceService)
        
        // Add a custom field definition
        let definition = CustomFieldDefinition(name: "Test Field", type: .text)
        try await settingsService1.addCustomFieldDefinition(definition)
        
        // Update biographical settings
        let newDisplaySettings = BiographicalDisplaySettings(showBirthday: false)
        try await settingsService1.updateBiographicalSettings(newDisplaySettings)
        
        // Create a new service instance with the same persistence
        let settingsService2 = SettingsService(persistenceService: persistenceService)
        await settingsService2.loadSettings()
        
        // Verify settings were persisted
        #expect(settingsService2.settings.customFieldDefinitions.count == 1)
        #expect(settingsService2.settings.customFieldDefinitions.first?.name == "Test Field")
        #expect(settingsService2.settings.biographicalDisplay.showBirthday == false)
    }
}