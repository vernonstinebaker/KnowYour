import Foundation
import SwiftData

/// Protocol defining the interface for data persistence across different storage backends
@MainActor
public protocol PersistenceManaging: Sendable {
    /// Fetches all people from the persistence store
    /// - Returns: Array of all Person objects
    /// - Throws: PersistenceError if the operation fails
    func fetchAllPeople() async throws -> [Person]

    /// Fetches a specific person by their unique identifier
    /// - Parameter id: The unique identifier of the person
    /// - Returns: The Person object if found, nil otherwise
    /// - Throws: PersistenceError if the operation fails
    func fetchPerson(withId id: UUID) async throws -> Person?

    /// Saves a person to the persistence store
    /// - Parameter person: The Person object to save
    /// - Throws: PersistenceError if the save operation fails
    func savePerson(_ person: Person) async throws

    /// Deletes a person from the persistence store
    /// - Parameter id: The unique identifier of the person to delete
    /// - Throws: PersistenceError if the delete operation fails
    func deletePerson(withId id: UUID) async throws

    /// Saves application settings to the persistence store
    /// - Parameter settings: The AppSettings object to save
    /// - Throws: PersistenceError if the save operation fails
    func saveSettings(_ settings: AppSettings) async throws

    /// Loads application settings from the persistence store
    /// - Returns: The AppSettings object, or default settings if none exist
    /// - Throws: PersistenceError if the load operation fails
    func loadSettings() async throws -> AppSettings
}

// MARK: - SwiftData Implementation

@MainActor
public class SwiftDataPersistenceService: PersistenceManaging {
    private let container: ModelContainer

    public init(container: ModelContainer) {
        self.container = container
    }

    public func fetchAllPeople() async throws -> [Person] {
        let context = container.mainContext
        // Only return active (non-deleted) people for primary app flows.
        let descriptor = FetchDescriptor<Person>(predicate: #Predicate { $0.isDeleted == false })
        return try context.fetch(descriptor)
    }

    public func fetchPerson(withId id: UUID) async throws -> Person? {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Person>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }

    public func savePerson(_ person: Person) async throws {
        let context = container.mainContext
        context.insert(person)
        try context.save()
    }

    public func deletePerson(withId id: UUID) async throws {
        let context = container.mainContext
        if let personToDelete = try await fetchPerson(withId: id) {
            context.delete(personToDelete)
            try context.save()
        }
    }

    public func saveSettings(_ settings: AppSettings) async throws {
        let context = container.mainContext
        // Ensure only a single settings object exists: fetch existing, update or insert
        if let existing = try context.fetch(FetchDescriptor<AppSettings>()).first {
            // Preserve existing identity; copy over mutable properties only
            existing.biographicalDisplay = settings.biographicalDisplay
            existing.notificationSettings = settings.notificationSettings
            existing.customFieldDefinitions = settings.customFieldDefinitions
            try context.save()
        } else {
            context.insert(settings)
            try context.save()
        }
    }

    public func loadSettings() async throws -> AppSettings {
        let context = container.mainContext
        return try context.fetch(FetchDescriptor<AppSettings>()).first ?? AppSettings()
    }
}

/// In-memory implementation for testing and development
@MainActor
public class InMemoryPersistenceService: PersistenceManaging {
    private var people: [UUID: Person] = [:]
    private var settings: AppSettings = .init()

    public init() {}

    public func fetchAllPeople() async throws -> [Person] {
        Array(people.values)
    }

    public func fetchPerson(withId id: UUID) async throws -> Person? {
        people[id]
    }

    public func savePerson(_ person: Person) async throws {
        people[person.id] = person
    }

    public func deletePerson(withId id: UUID) async throws {
        people.removeValue(forKey: id)
    }

    public func saveSettings(_ settings: AppSettings) async throws {
        self.settings = settings
    }

    public func loadSettings() async throws -> AppSettings {
        settings
    }
}

/// UserDefaults-based persistence service for simple data storage
@MainActor
public class UserDefaultsPersistenceService: PersistenceManaging {
    private let userDefaults: UserDefaults
    private let peopleKey = "plus.agility.knowyourteam.people"
    private let settingsKey = "plus.agility.knowyourteam.settings"

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func fetchAllPeople() async throws -> [Person] {
        guard let data = userDefaults.data(forKey: peopleKey) else {
            return []
        }

        do {
            return try JSONDecoder().decode([Person].self, from: data)
        } catch {
            throw PersistenceError.decodingFailed(error)
        }
    }

    public func fetchPerson(withId id: UUID) async throws -> Person? {
        let allPeople = try await fetchAllPeople()
        return allPeople.first { $0.id == id }
    }

    public func savePerson(_ person: Person) async throws {
        var allPeople = try await fetchAllPeople()

        if let index = allPeople.firstIndex(where: { $0.id == person.id }) {
            allPeople[index] = person
        } else {
            allPeople.append(person)
        }

        do {
            let data = try JSONEncoder().encode(allPeople)
            userDefaults.set(data, forKey: peopleKey)
        } catch {
            throw PersistenceError.encodingFailed(error)
        }
    }

    public func deletePerson(withId id: UUID) async throws {
        var allPeople = try await fetchAllPeople()
        allPeople.removeAll { $0.id == id }

        do {
            let data = try JSONEncoder().encode(allPeople)
            userDefaults.set(data, forKey: peopleKey)
        } catch {
            throw PersistenceError.encodingFailed(error)
        }
    }

    public func saveSettings(_ settings: AppSettings) async throws {
        do {
            let dto = AppSettingsDTO(model: settings)
            let data = try JSONEncoder().encode(dto)
            userDefaults.set(data, forKey: settingsKey)
        } catch {
            throw PersistenceError.encodingFailed(error)
        }
    }

    public func loadSettings() async throws -> AppSettings {
        guard let data = userDefaults.data(forKey: settingsKey) else {
            return AppSettings() // Return default settings
        }

        do {
            let dto = try JSONDecoder().decode(AppSettingsDTO.self, from: data)
            return dto.toModel()
        } catch {
            throw PersistenceError.decodingFailed(error)
        }
    }
}

// MARK: - Errors

public enum PersistenceError: LocalizedError, Equatable {
    case encodingFailed(Error)
    case decodingFailed(Error)
    case saveFailed
    case loadFailed

    public var errorDescription: String? {
        switch self {
        case let .encodingFailed(error):
            "Failed to encode data: \(error.localizedDescription)"
        case let .decodingFailed(error):
            "Failed to decode data: \(error.localizedDescription)"
        case .saveFailed:
            "Failed to save data"
        case .loadFailed:
            "Failed to load data"
        }
    }

    public static func == (lhs: PersistenceError, rhs: PersistenceError) -> Bool {
        switch (lhs, rhs) {
        case (.saveFailed, .saveFailed), (.loadFailed, .loadFailed):
            true
        case let (.encodingFailed(l), .encodingFailed(r)):
            l.localizedDescription == r.localizedDescription
        case let (.decodingFailed(l), .decodingFailed(r)):
            l.localizedDescription == r.localizedDescription
        default:
            false
        }
    }
}
