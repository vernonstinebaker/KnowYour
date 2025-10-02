import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@MainActor
struct PersonServiceImageTests {
    private func makeService() throws -> PersonService {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        return PersonService(persistenceService: persistence)
    }

    @Test func testUpdatePersonImageSuccess() async throws {
        let service = try makeService()
        let person = PersonFactory.make(first: "Image", last: "Target", title: "Engineer")
        try await service.savePerson(person)
        #expect(person.profileImageData == nil)
        let sampleData = Data([0x01, 0x02, 0x03])
        try await service.updatePersonImage(person.id, imageData: sampleData)
        let retrieved = try await service.getPerson(withId: person.id)
        #expect(retrieved?.profileImageData == sampleData)
    }

    @Test func testUpdatePersonImagePersonNotFound() async throws {
        let service = try makeService()
        let randomId = UUID()
        await #expect(throws: PersonServiceError.personNotFound) {
            try await service.updatePersonImage(randomId, imageData: Data([0x00]))
        }
    }
}
