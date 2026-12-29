import Foundation
@testable import KnowYourCore
import SwiftData
import Testing

@MainActor
struct SwiftDataPersistenceServiceTests {
    @Test func saveAndFetchPeople() async throws {
        let container = try TestModelContainerFactory.make()
        let service = SwiftDataPersistenceService(container: container)

        let person1 = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )
        let person2 = Person(
            firstName: "Jane",
            lastName: "Smith",
            currentTitle: "Manager",
            onboardDate: Date(),
            onboardTitle: "Associate Manager"
        )

        try await service.savePerson(person1)
        try await service.savePerson(person2)

        let loadedPeople = try await service.fetchAllPeople()
        #expect(loadedPeople.count == 2)
        #expect(loadedPeople.contains { $0.firstName == "John" })
        #expect(loadedPeople.contains { $0.firstName == "Jane" })
    }

    @Test func saveAndLoadSettings() async throws {
        let container = try TestModelContainerFactory.make()
        let service = SwiftDataPersistenceService(container: container)

        let customDisplay = BiographicalDisplaySettings(showBirthday: false, showAge: true)
        let customFieldDef = CustomFieldDefinition(name: "Department", type: .text)
        let settings = AppSettings(biographicalDisplay: customDisplay, customFieldDefinitions: [customFieldDef])

        try await service.saveSettings(settings)

        let loadedSettings = try await service.loadSettings()
        #expect(loadedSettings.biographicalDisplay.showBirthday == false)
        #expect(loadedSettings.biographicalDisplay.showAge == true)
        #expect(loadedSettings.customFieldDefinitions.count == 1)
        #expect(loadedSettings.customFieldDefinitions.first?.name == "Department")
    }

    @Test func fetchEmptyPeople() async throws {
        let container = try TestModelContainerFactory.make()
        let service = SwiftDataPersistenceService(container: container)

        let people = try await service.fetchAllPeople()
        #expect(people.isEmpty)
    }

    @Test func loadDefaultSettings() async throws {
        let container = try TestModelContainerFactory.make()
        let service = SwiftDataPersistenceService(container: container)

        let settings = try await service.loadSettings()
        #expect(settings.biographicalDisplay.showBirthday == true)
        #expect(settings.biographicalDisplay.showAge == true)
        #expect(settings.customFieldDefinitions.isEmpty)
    }

    @Test func updatePerson() async throws {
        let container = try TestModelContainerFactory.make()
        let service = SwiftDataPersistenceService(container: container)

        let person = Person(
            firstName: "Alice",
            lastName: "Johnson",
            currentTitle: "Developer",
            onboardDate: Date(),
            onboardTitle: "Junior"
        )
        try await service.savePerson(person)

        let loadedInitial = try await service.fetchAllPeople()
        #expect(loadedInitial.count == 1)
        #expect(loadedInitial.first?.firstName == "Alice")

        person.firstName = "Alicia"
        try await service.savePerson(person)

        let loadedUpdated = try await service.fetchAllPeople()
        #expect(loadedUpdated.count == 1)
        #expect(loadedUpdated.first?.firstName == "Alicia")
    }

    @Test func updateSettings() async throws {
        let container = try TestModelContainerFactory.make()
        let service = SwiftDataPersistenceService(container: container)

        let initialSettings = AppSettings(biographicalDisplay: BiographicalDisplaySettings(showBirthday: false))
        try await service.saveSettings(initialSettings)

        let loadedInitial = try await service.loadSettings()
        #expect(loadedInitial.biographicalDisplay.showBirthday == false)

        let newSettings = AppSettings(biographicalDisplay: BiographicalDisplaySettings(
            showBirthday: true,
            showAge: false
        ))
        try await service.saveSettings(newSettings)

        let loadedNew = try await service.loadSettings()
        #expect(loadedNew.biographicalDisplay.showBirthday == true)
        #expect(loadedNew.biographicalDisplay.showAge == false)
    }
}
