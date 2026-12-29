import Foundation
@testable import KnowYourCore
import Testing

@MainActor
struct PersonEditSessionImageTests {
    private func makeService() throws -> PersonService {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        return PersonService(persistenceService: persistence)
    }

    @Test func imageAdditionPersistsAndMarksDirty() async throws {
        let service = try makeService()
        let person = PersonFactory.make(first: "Image", last: "Add", title: "Engineer")
        try await service.savePerson(person)
        var session = PersonEditSession(person: person)
        #expect(!session.isDirty(comparedTo: person))
        let data = Data([0xAA, 0xBB, 0xCC])
        session.profileImageData = data
        #expect(session.isDirty(comparedTo: person))
        try await service.updatePerson(from: session)
        let fetched = try await service.getPerson(withId: person.id)
        #expect(fetched?.profileImageData == data)
        // Fresh session from updated model should no longer be dirty
        let fresh = try PersonEditSession(person: #require(fetched))
        #expect(try !fresh.isDirty(comparedTo: #require(fetched)))
    }

    @Test func imageRemovalPersistsAndMarksDirty() async throws {
        let service = try makeService()
        let initialData = Data([0x01])
        let person = PersonFactory.make(first: "Image", last: "Remove", title: "Engineer", imageData: initialData)
        try await service.savePerson(person)
        var session = PersonEditSession(person: person)
        #expect(!session.isDirty(comparedTo: person))
        session.profileImageData = nil
        #expect(session.isDirty(comparedTo: person))
        try await service.updatePerson(from: session)
        let fetched = try await service.getPerson(withId: person.id)
        #expect(fetched?.profileImageData == nil)
        let fresh = try PersonEditSession(person: #require(fetched))
        #expect(try !fresh.isDirty(comparedTo: #require(fetched)))
    }

    @Test func imageToggledBackClearsDirty() async throws {
        let service = try makeService()
        let person = PersonFactory.make(first: "Image", last: "Toggle", title: "Engineer")
        try await service.savePerson(person)
        var session = PersonEditSession(person: person)
        let data = Data([0x0F, 0x0E])
        session.profileImageData = data
        #expect(session.isDirty(comparedTo: person))
        session.profileImageData = person.profileImageData // revert to original (nil)
        #expect(!session.isDirty(comparedTo: person))
    }
}
