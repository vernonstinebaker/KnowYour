import Testing
import Foundation
@testable import KnowYourCore

struct BiographicalDisplaySettingsTests {
    
    @Test func testBiographicalDisplaySettingsDefaults() async throws {
        let settings = BiographicalDisplaySettings()
        
        #expect(settings.showBirthday == true)
        #expect(settings.showAge == true)
        #expect(settings.showOnboardDate == true)
        #expect(settings.showYearsWithCompany == true)
        #expect(settings.showTitleHistory == false)
        #expect(settings.showRelationships == true)
        #expect(settings.showCustomFields == true)
        #expect(settings.visibleCustomFields.isEmpty)
        #expect(settings.fieldDisplayOrder == BiographicalField.defaultOrder)
    }
    
    @Test func testBiographicalDisplaySettingsCustomization() async throws {
        let customFields: Set<String> = ["Department", "Employee ID"]
        let customOrder: [BiographicalField] = [.age, .birthday, .onboardDate]
        
        let settings = BiographicalDisplaySettings(
            showBirthday: false,
            showAge: true,
            showOnboardDate: false,
            showYearsWithCompany: false,
            showTitleHistory: true,
            showRelationships: false,
            showCustomFields: false,
            visibleCustomFields: customFields,
            fieldDisplayOrder: customOrder
        )
        
        #expect(settings.showBirthday == false)
        #expect(settings.showAge == true)
        #expect(settings.showOnboardDate == false)
        #expect(settings.showYearsWithCompany == false)
        #expect(settings.showTitleHistory == true)
        #expect(settings.showRelationships == false)
        #expect(settings.showCustomFields == false)
        #expect(settings.visibleCustomFields == customFields)
        #expect(settings.fieldDisplayOrder == customOrder)
    }
}

struct BiographicalFieldTests {
    
    @Test func testBiographicalFieldDisplayNames() async throws {
        #expect(BiographicalField.birthday.displayName == "Birthday")
        #expect(BiographicalField.age.displayName == "Age")
        #expect(BiographicalField.onboardDate.displayName == "Onboard Date")
        #expect(BiographicalField.yearsWithCompany.displayName == "Years with Company")
        #expect(BiographicalField.titleHistory.displayName == "Title History")
        #expect(BiographicalField.relationships.displayName == "Relationships")
        #expect(BiographicalField.customFields.displayName == "Custom Fields")
    }
    
    @Test func testBiographicalFieldDefaultOrder() async throws {
        let expectedOrder: [BiographicalField] = [
            .birthday,
            .age,
            .onboardDate,
            .yearsWithCompany,
            .relationships,
            .customFields,
            .titleHistory
        ]
        
        #expect(BiographicalField.defaultOrder == expectedOrder)
    }
    
    @Test func testBiographicalFieldCaseIterable() async throws {
        let allCases = BiographicalField.allCases
        #expect(allCases.count == 7)
        #expect(allCases.contains(.birthday))
        #expect(allCases.contains(.age))
        #expect(allCases.contains(.onboardDate))
        #expect(allCases.contains(.yearsWithCompany))
        #expect(allCases.contains(.titleHistory))
        #expect(allCases.contains(.relationships))
        #expect(allCases.contains(.customFields))
    }
}

struct AppSettingsTests {
    
    @Test func testAppSettingsDefaults() async throws {
        let settings = AppSettings()
        
        #expect(settings.customFieldDefinitions.isEmpty)
        #expect(settings.biographicalDisplay.showBirthday == true)
        #expect(settings.biographicalDisplay.showAge == true)
    }
    
    @Test func testAppSettingsCustomization() async throws {
        let customDisplay = BiographicalDisplaySettings(showBirthday: false)
        let customFields = [
            CustomFieldDefinition(name: "Department", type: .text),
            CustomFieldDefinition(name: "Employee ID", type: .number)
        ]
        
        let settings = AppSettings(
            biographicalDisplay: customDisplay,
            customFieldDefinitions: customFields
        )
        
        #expect(settings.biographicalDisplay.showBirthday == false)
        #expect(settings.customFieldDefinitions.count == 2)
        #expect(settings.customFieldDefinitions[0].name == "Department")
        #expect(settings.customFieldDefinitions[1].name == "Employee ID")
    }
    
    @Test func testAddCustomFieldDefinition() async throws {
        var settings = AppSettings()
        
        let definition1 = CustomFieldDefinition(name: "Department", type: .text, displayOrder: 2)
        let definition2 = CustomFieldDefinition(name: "Employee ID", type: .number, displayOrder: 1)
        
        settings.addCustomFieldDefinition(definition1)
        settings.addCustomFieldDefinition(definition2)
        
        #expect(settings.customFieldDefinitions.count == 2)
        // Should be sorted by display order
        #expect(settings.customFieldDefinitions[0].name == "Employee ID")
        #expect(settings.customFieldDefinitions[1].name == "Department")
    }
    
    @Test func testRemoveCustomFieldDefinition() async throws {
        var settings = AppSettings()
        
        let definition1 = CustomFieldDefinition(name: "Department", type: .text)
        let definition2 = CustomFieldDefinition(name: "Employee ID", type: .number)
        
        settings.addCustomFieldDefinition(definition1)
        settings.addCustomFieldDefinition(definition2)
        
        #expect(settings.customFieldDefinitions.count == 2)
        
        settings.removeCustomFieldDefinition(withId: definition1.id)
        
        #expect(settings.customFieldDefinitions.count == 1)
        #expect(settings.customFieldDefinitions[0].name == "Employee ID")
    }
    
    @Test func testUpdateCustomFieldDefinition() async throws {
        var settings = AppSettings()
        
        let originalDefinition = CustomFieldDefinition(name: "Department", type: .text, displayOrder: 1)
        settings.addCustomFieldDefinition(originalDefinition)
        
        let updatedDefinition = CustomFieldDefinition(
            id: originalDefinition.id,
            name: "Department Updated",
            type: .text,
            displayOrder: 5
        )
        
        settings.updateCustomFieldDefinition(updatedDefinition)
        
        #expect(settings.customFieldDefinitions.count == 1)
        #expect(settings.customFieldDefinitions[0].name == "Department Updated")
        #expect(settings.customFieldDefinitions[0].displayOrder == 5)
    }
    
    @Test func testVisibleCustomFieldDefinitions() async throws {
        var settings = AppSettings()
        
        let visibleDefinition = CustomFieldDefinition(
            name: "Department",
            type: .text,
            displayOrder: 2,
            isVisibleInBiography: true
        )
        
        let hiddenDefinition = CustomFieldDefinition(
            name: "Internal ID",
            type: .number,
            displayOrder: 1,
            isVisibleInBiography: false
        )
        
        let anotherVisibleDefinition = CustomFieldDefinition(
            name: "Location",
            type: .text,
            displayOrder: 3,
            isVisibleInBiography: true
        )
        
        settings.addCustomFieldDefinition(visibleDefinition)
        settings.addCustomFieldDefinition(hiddenDefinition)
        settings.addCustomFieldDefinition(anotherVisibleDefinition)
        
        let visibleFields = settings.visibleCustomFieldDefinitions
        
        #expect(visibleFields.count == 2)
        #expect(visibleFields[0].name == "Department") // displayOrder 2
        #expect(visibleFields[1].name == "Location")   // displayOrder 3
    }
}