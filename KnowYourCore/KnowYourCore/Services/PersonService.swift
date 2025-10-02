import Foundation
import Combine

/// Protocol defining the interface for person management
public protocol PersonManaging {
    func getAllPeople() async throws -> [Person]
    func getPerson(withId id: UUID) async throws -> Person?
    func savePerson(_ person: Person) async throws
    func deletePerson(withId id: UUID) async throws
    func searchPeople(query: String) async throws -> [Person]
}

/// Service for managing person data
@MainActor
public class PersonService: PersonManaging, ObservableObject {
    @Published public private(set) var people: [Person] = []
    @Published public private(set) var isLoading = false
    @Published public private(set) var error: Error?
    
    private let persistenceService: PersistenceManaging
    
    public init(persistenceService: PersistenceManaging) {
        self.persistenceService = persistenceService
    }
    
    public func getAllPeople() async throws -> [Person] {
        isLoading = true
        error = nil
        do {
            let fetchedPeople = try await persistenceService.fetchAllPeople()
            people = fetchedPeople.sorted { $0.displayName < $1.displayName }
            isLoading = false
            return people
        } catch {
            self.error = error
            isLoading = false
            throw error
        }
    }
    
    public func getPerson(withId id: UUID) async throws -> Person? {
        return try await persistenceService.fetchPerson(withId: id)
    }
    
    public func savePerson(_ person: Person) async throws {
        isLoading = true
        error = nil
        do {
            person.updateLastModified()
            try await persistenceService.savePerson(person)
            if let index = people.firstIndex(where: { $0.id == person.id }) {
                people[index] = person
            } else {
                people.append(person)
            }
            people.sort { $0.displayName < $1.displayName }
            isLoading = false
        } catch {
            self.error = error
            isLoading = false
            throw error
        }
    }
    
    public func deletePerson(withId id: UUID) async throws {
        isLoading = true
        error = nil
        do {
            try await persistenceService.deletePerson(withId: id)
            people.removeAll { $0.id == id }
            isLoading = false
        } catch {
            self.error = error
            isLoading = false
            throw error
        }
    }
    
    public func searchPeople(query: String) async throws -> [Person] {
        if query.isEmpty {
            return people
        }
        
        let lowercasedQuery = query.lowercased()
        return people.filter { person in
            person.firstName.lowercased().contains(lowercasedQuery) ||
            person.lastName.lowercased().contains(lowercasedQuery) ||
            person.currentTitle.lowercased().contains(lowercasedQuery) ||
            (person.preferredName?.lowercased().contains(lowercasedQuery) ?? false)
        }
    }
    
    /// Add a new person with image data
    public func addPerson(
        firstName: String,
        lastName: String,
        title: String,
        onboardDate: Date,
        imageData: Data? = nil
    ) async throws -> Person {
        let trimmedFirst = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLast = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedFirst.isEmpty, !trimmedLast.isEmpty, !trimmedTitle.isEmpty else {
            throw PersonServiceError.invalidData
        }
        let person = Person(
            firstName: trimmedFirst,
            lastName: trimmedLast,
            currentTitle: trimmedTitle,
            onboardDate: onboardDate,
            onboardTitle: trimmedTitle,
            profileImageData: imageData
        )
        
        try await savePerson(person)
        return person
    }
    
    /// Update person's profile image
    public func updatePersonImage(_ personId: UUID, imageData: Data?) async throws {
        guard let person = try await getPerson(withId: personId) else {
            throw PersonServiceError.personNotFound
        }
        
        person.profileImageData = imageData
        try await savePerson(person)
    }
    
    /// Apply edits from a `PersonEditSession` to the underlying model and persist.
    public func updatePerson(from session: PersonEditSession) async throws {
        guard let person = try await getPerson(withId: session.id) else {
            throw PersonServiceError.personNotFound
        }
        let trimmed = session.trimmed()
        // Validate
        let issues = trimmed.validate()
        if !issues.isEmpty {
            throw PersonServiceError.invalidData
        }
        // Title change -> update history (only if current title differs)
        if person.currentTitle != trimmed.currentTitle {
            person.updateTitle(trimmed.currentTitle)
        }
        person.firstName = trimmed.firstName
        person.middleName = trimmed.middleName.isEmpty ? nil : trimmed.middleName
        person.lastName = trimmed.lastName
        person.preferredName = trimmed.preferredName.isEmpty ? nil : trimmed.preferredName
        person.onboardDate = trimmed.onboardDate
        person.onboardTitle = trimmed.onboardTitle
        person.birthday = trimmed.birthday
        person.email = trimmed.email.isEmpty ? nil : trimmed.email
        person.phone = trimmed.phone.isEmpty ? nil : trimmed.phone
        person.profileImageData = trimmed.profileImageData
        try await savePerson(person)
    }
}

// MARK: - Errors
public enum PersonServiceError: LocalizedError {
    case personNotFound
    case invalidData
    
    public var errorDescription: String? {
        switch self {
        case .personNotFound:
            return "Person not found"
        case .invalidData:
            return "Invalid person data"
        }
    }
}