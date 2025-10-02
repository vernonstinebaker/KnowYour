import Testing
import Foundation
import SwiftData
@testable import KnowYourCore

@MainActor
struct SettingsServiceTests {
    
    @Test func testSettingsServiceInitialization() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        #expect(settingsService.settings.customFieldDefinitions.isEmpty)
        #expect(settingsService.settings.biographicalDisplay.showBirthday == true)
        #expect(settingsService.settings.biographicalDisplay.showAge == true)
    }
    
    @Test func testLoadSettings() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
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
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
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
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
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
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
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
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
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
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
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
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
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
    
    // MARK: - Export/Import Tests
    
    @Test func testExportSettingsBasic() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        // Export default settings
        let exportData = try settingsService.exportSettings()
        
        // Verify data is valid JSON
        #expect(exportData.count > 0)
        let jsonObject = try JSONSerialization.jsonObject(with: exportData)
        #expect(jsonObject is [String: Any])
    }
    
    @Test func testExportSettingsPrettyPrinted() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        // Export with pretty printing
        let normalData = try settingsService.exportSettings(prettyPrinted: false)
        let prettyData = try settingsService.exportSettings(prettyPrinted: true)
        
        // Pretty printed should be larger due to formatting
        #expect(prettyData.count > normalData.count)
        
        // Both should contain same JSON structure
        let normalJson = try JSONSerialization.jsonObject(with: normalData) as! [String: Any]
        let prettyJson = try JSONSerialization.jsonObject(with: prettyData) as! [String: Any]
        
        // Verify keys are the same (content should be identical)
        #expect(Set(normalJson.keys) == Set(prettyJson.keys))
    }
    
    @Test func testImportSettingsBasic() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        // Create test JSON data
        let testJson = """
        {
            "biographicalDisplay": {
                "showBirthday": false,
                "showAge": true,
                "showOnboardDate": false,
                "showYearsWithCompany": true,
                "showTitleHistory": false,
                "showRelationships": true,
                "showCustomFields": false,
                "fieldDisplayOrder": ["birthday", "age", "onboardDate"],
                "visibleCustomFields": []
            },
            "customFieldDefinitions": []
        }
        """
        
        let testData = testJson.data(using: .utf8)!
        
        // Import the settings
        try settingsService.importSettings(from: testData)
        
        // Verify imported settings
        #expect(settingsService.settings.biographicalDisplay.showBirthday == false)
        #expect(settingsService.settings.biographicalDisplay.showAge == true)
        #expect(settingsService.settings.biographicalDisplay.showOnboardDate == false)
        #expect(settingsService.settings.biographicalDisplay.showYearsWithCompany == true)
        #expect(settingsService.settings.biographicalDisplay.showTitleHistory == false)
        #expect(settingsService.settings.biographicalDisplay.showRelationships == true)
        #expect(settingsService.settings.biographicalDisplay.showCustomFields == false)
        #expect(settingsService.settings.customFieldDefinitions.isEmpty)
    }
    
    @Test func testImportSettingsWithCustomFields() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        // Create test JSON with custom fields
        let testJson = """
        {
            "biographicalDisplay": {
                "showBirthday": true,
                "showAge": true,
                "showOnboardDate": true,
                "showYearsWithCompany": true,
                "showTitleHistory": true,
                "showRelationships": true,
                "showCustomFields": true,
                "fieldDisplayOrder": ["birthday", "age", "customFields"],
                "visibleCustomFields": ["Department", "Employee ID"]
            },
            "customFieldDefinitions": [
                {
                    "id": "12345678-1234-1234-1234-123456789012",
                    "name": "Department",
                    "type": "text",
                    "isRequired": true,
                    "displayOrder": 1
                },
                {
                    "id": "87654321-4321-4321-4321-210987654321",
                    "name": "Employee ID",
                    "type": "number",
                    "isRequired": false,
                    "displayOrder": 2
                }
            ]
        }
        """
        
        let testData = testJson.data(using: .utf8)!
        
        // Import the settings
        try settingsService.importSettings(from: testData)
        
        // Verify imported settings
        #expect(settingsService.settings.customFieldDefinitions.count == 2)
        #expect(settingsService.settings.customFieldDefinitions.contains { $0.name == "Department" })
        #expect(settingsService.settings.customFieldDefinitions.contains { $0.name == "Employee ID" })
        
        let departmentField = settingsService.settings.customFieldDefinitions.first { $0.name == "Department" }!
        #expect(departmentField.type == .text)
        #expect(departmentField.isRequired == true)
        #expect(departmentField.displayOrder == 1)
        
        let employeeIdField = settingsService.settings.customFieldDefinitions.first { $0.name == "Employee ID" }!
        #expect(employeeIdField.type == .number)
        #expect(employeeIdField.isRequired == false)
        #expect(employeeIdField.displayOrder == 2)
        
        #expect(settingsService.settings.biographicalDisplay.visibleCustomFields.contains("Department"))
        #expect(settingsService.settings.biographicalDisplay.visibleCustomFields.contains("Employee ID"))
    }
    
    @Test func testRoundTripExportImport() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        // Set up complex settings
        let customField1 = CustomFieldDefinition(name: "Department", type: .text, isRequired: true, displayOrder: 1)
        let customField2 = CustomFieldDefinition(name: "Salary", type: .number, isRequired: false, displayOrder: 2)
        
        try await settingsService.addCustomFieldDefinition(customField1)
        try await settingsService.addCustomFieldDefinition(customField2)
        
        let customDisplay = BiographicalDisplaySettings(
            showBirthday: false,
            showAge: true,
            showOnboardDate: false,
            showYearsWithCompany: true,
            showTitleHistory: true,
            showRelationships: false,
            showCustomFields: true,
            visibleCustomFields: Set(["Department"]),
            fieldDisplayOrder: [.age, .yearsWithCompany, .customFields]
        )
        
        try await settingsService.updateBiographicalSettings(customDisplay)
        
        // Export settings
        let exportData = try settingsService.exportSettings()
        
        // Create new service and import
        let newService = SettingsService(persistenceService: persistenceService)
        try newService.importSettings(from: exportData)
        
        // Verify all data was preserved
        #expect(newService.settings.customFieldDefinitions.count == 2)
        #expect(newService.settings.biographicalDisplay.showBirthday == false)
        #expect(newService.settings.biographicalDisplay.showAge == true)
        #expect(newService.settings.biographicalDisplay.showOnboardDate == false)
        #expect(newService.settings.biographicalDisplay.showYearsWithCompany == true)
        #expect(newService.settings.biographicalDisplay.showTitleHistory == true)
        #expect(newService.settings.biographicalDisplay.showRelationships == false)
        #expect(newService.settings.biographicalDisplay.showCustomFields == true)
        
        #expect(newService.settings.biographicalDisplay.fieldDisplayOrder == [.age, .yearsWithCompany, .customFields])
        #expect(newService.settings.biographicalDisplay.visibleCustomFields == Set(["Department"]))
        
        let importedDepartmentField = newService.settings.customFieldDefinitions.first { $0.name == "Department" }!
        #expect(importedDepartmentField.id == customField1.id)
        #expect(importedDepartmentField.type == .text)
        #expect(importedDepartmentField.isRequired == true)
        #expect(importedDepartmentField.displayOrder == 1)
    }
    
    @Test func testImportInvalidJson() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        // Test with invalid JSON
        let invalidJson = "{ invalid json }".data(using: .utf8)!
        
        do {
            try settingsService.importSettings(from: invalidJson)
            #expect(Bool(false), "Should have thrown an error for invalid JSON")
        } catch {
            // Expected to throw
            #expect(error is DecodingError)
        }
    }
    
    @Test func testImportIncompleteJson() async throws {
        let container = try ModelContainer(for: AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        // Test with incomplete but valid JSON (missing required fields)
        let incompleteJson = """
        {
            "biographicalDisplay": {
                "showBirthday": false
            }
        }
        """.data(using: .utf8)!
        
        // This should work because AppSettingsDTO should have default values
        try settingsService.importSettings(from: incompleteJson)
        
        // Verify default values were applied for missing fields
        #expect(settingsService.settings.biographicalDisplay.showBirthday == false)
        #expect(settingsService.settings.customFieldDefinitions.isEmpty)
    }
}