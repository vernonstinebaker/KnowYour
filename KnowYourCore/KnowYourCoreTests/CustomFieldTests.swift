import Testing
import Foundation
@testable import KnowYourCore

struct CustomFieldValueTests {
    
    @Test func testTextValue() async throws {
        let value = CustomFieldValue.text("Engineering")
        
        #expect(value.displayValue == "Engineering")
        #expect(value.stringValue == "Engineering")
        #expect(value.numberValue == nil)
        #expect(value.dateValue == nil)
        #expect(value.boolValue == nil)
        #expect(value.urlValue == nil)
    }
    
    @Test func testNumberValue() async throws {
        let value = CustomFieldValue.number(42.5)
        
        #expect(value.displayValue == "42.5")
        #expect(value.stringValue == nil)
        #expect(value.numberValue == 42.5)
        #expect(value.dateValue == nil)
        #expect(value.boolValue == nil)
        #expect(value.urlValue == nil)
    }
    
    @Test func testDateValue() async throws {
        let date = Date()
        let value = CustomFieldValue.date(date)
        
        #expect(value.dateValue == date)
        #expect(value.stringValue == nil)
        #expect(value.numberValue == nil)
        #expect(value.boolValue == nil)
        #expect(value.urlValue == nil)
        #expect(!value.displayValue.isEmpty) // Should have formatted date string
    }
    
    @Test func testBooleanValue() async throws {
        let trueValue = CustomFieldValue.boolean(true)
        let falseValue = CustomFieldValue.boolean(false)
        
        #expect(trueValue.displayValue == "Yes")
        #expect(falseValue.displayValue == "No")
        #expect(trueValue.boolValue == true)
        #expect(falseValue.boolValue == false)
        #expect(trueValue.stringValue == nil)
        #expect(trueValue.numberValue == nil)
        #expect(trueValue.dateValue == nil)
        #expect(trueValue.urlValue == nil)
    }
    
    @Test func testURLValue() async throws {
        let url = URL(string: "https://example.com")!
        let value = CustomFieldValue.url(url)
        
        #expect(value.displayValue == "https://example.com")
        #expect(value.stringValue == "https://example.com")
        #expect(value.urlValue == url)
        #expect(value.numberValue == nil)
        #expect(value.dateValue == nil)
        #expect(value.boolValue == nil)
    }
}

struct CustomFieldDefinitionTests {
    
    @Test func testCustomFieldDefinitionInitialization() async throws {
        let definition = CustomFieldDefinition(
            name: "Department",
            type: .text,
            isRequired: true,
            displayOrder: 5,
            isVisibleInBiography: false
        )
        
        #expect(definition.name == "Department")
        #expect(definition.type == .text)
        #expect(definition.isRequired == true)
        #expect(definition.displayOrder == 5)
        #expect(definition.isVisibleInBiography == false)
    }
    
    @Test func testCustomFieldDefinitionDefaults() async throws {
        let definition = CustomFieldDefinition(
            name: "Employee ID",
            type: .number
        )
        
        #expect(definition.name == "Employee ID")
        #expect(definition.type == .number)
        #expect(definition.isRequired == false)
        #expect(definition.displayOrder == 0)
        #expect(definition.isVisibleInBiography == true)
    }
}

struct CustomFieldTypeTests {
    
    @Test func testCustomFieldTypeDisplayNames() async throws {
        #expect(CustomFieldType.text.displayName == "Text")
        #expect(CustomFieldType.number.displayName == "Number")
        #expect(CustomFieldType.date.displayName == "Date")
        #expect(CustomFieldType.boolean.displayName == "Yes/No")
        #expect(CustomFieldType.url.displayName == "URL")
    }
    
    @Test func testCustomFieldTypeDefaultValues() async throws {
        let textDefault = CustomFieldType.text.defaultValue()
        let numberDefault = CustomFieldType.number.defaultValue()
        let dateDefault = CustomFieldType.date.defaultValue()
        let booleanDefault = CustomFieldType.boolean.defaultValue()
        let urlDefault = CustomFieldType.url.defaultValue()
        
        #expect(textDefault.stringValue == "")
        #expect(numberDefault.numberValue == 0)
        #expect(dateDefault.dateValue != nil)
        #expect(booleanDefault.boolValue == false)
        #expect(urlDefault.urlValue?.absoluteString == "https://")
    }
    
    @Test func testCustomFieldTypeCaseIterable() async throws {
        let allCases = CustomFieldType.allCases
        #expect(allCases.count == 5)
        #expect(allCases.contains(.text))
        #expect(allCases.contains(.number))
        #expect(allCases.contains(.date))
        #expect(allCases.contains(.boolean))
        #expect(allCases.contains(.url))
    }
}