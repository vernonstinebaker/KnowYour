import Testing
import Foundation
@testable import KnowYourCore
import SwiftData

@MainActor
struct KnowYourCoreTests {
    
    @Test func testModuleImport() async throws {
        // This test verifies that the KnowYourCore module can be imported successfully
        // and that all the main types are accessible
        
        let person = Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Tester",
            onboardDate: Date(),
            onboardTitle: "Junior Tester"
        )
        
        #expect(person.firstName == "Test")
        #expect(person.displayName == "Test")
        
        let relationship = Relationship(type: .spouse, name: "Test Spouse")
        #expect(relationship.type == .spouse)
        
        let titleEntry = TitleHistoryEntry(
            title: "Previous Title",
            startDate: Date(),
            endDate: Date()
        )
        #expect(titleEntry.title == "Previous Title")
        
        let customField = CustomFieldValue.text("Test Value")
        #expect(customField.stringValue == "Test Value")
        
        let settings = AppSettings()
        #expect(settings.customFieldDefinitions.isEmpty)
        
        // Test services can be instantiated
        let container = try! ModelContainer(for: Person.self, AppSettings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let persistenceService = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistenceService)
        let settingsService = SettingsService(persistenceService: persistenceService)
        
        #expect(personService.people.isEmpty)
        #expect(settingsService.settings.biographicalDisplay.showBirthday == true)
    }
}