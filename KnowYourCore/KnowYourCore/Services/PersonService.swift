import Foundation
import Observation

/// Protocol defining the interface for person management
public protocol PersonManaging {
    func getAllPeople() async throws -> [Person]
    func getPerson(withId id: UUID) async throws -> Person?
    func savePerson(_ person: Person) async throws
    /// Soft delete a person and preserve their data for historical context
    /// This ensures team membership history remains meaningful even after "deletion"
    func deletePerson(withId id: UUID) async throws
    func softDeletePerson(withId id: UUID) async throws
    func searchPeople(query: String) async throws -> [Person]
}

/// Service for managing person data
@MainActor
@Observable
public class PersonService: PersonManaging {
    public private(set) var people: [Person] = []
    public private(set) var isLoading = false
    public private(set) var error: Error?

    @ObservationIgnored private let persistenceService: PersistenceManaging

    public init(persistenceService: PersistenceManaging) {
        self.persistenceService = persistenceService
    }

    public func getAllPeople() async throws -> [Person] {
        isLoading = true
        error = nil
        do {
            let activePeople = try await persistenceService.fetchAllPeople()
            people = activePeople.sorted { $0.displayName < $1.displayName }
            isLoading = false
            return people
        } catch {
            self.error = error
            isLoading = false
            throw error
        }
    }

    public func getPerson(withId id: UUID) async throws -> Person? {
        try await persistenceService.fetchPerson(withId: id)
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
        // Use soft delete to preserve membership history
        // This ensures team membership records remain meaningful even after "deletion"
        try await softDeletePerson(withId: id)
    }

    /// Soft delete a person (preserves data for history)
    public func softDeletePerson(withId id: UUID) async throws {
        isLoading = true
        error = nil
        do {
            guard let person = try await getPerson(withId: id) else {
                throw PersonServiceError.personNotFound
            }

            // Mark person as deleted
            person.isDeleted = true
            person.deletedDate = Date()
            person.updateLastModified()

            // Save the soft deleted person
            try await persistenceService.savePerson(person)

            // Remove from local people array (since we filter out deleted)
            people.removeAll { $0.id == id }
            NotificationCenter.default.post(name: .personDeleted, object: nil, userInfo: ["personId": id])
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
        // Title change: simply assign (title history removed)
        if person.currentTitle != trimmed.currentTitle {
            person.currentTitle = trimmed.currentTitle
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
        // Apply relationship drafts (add/update/delete)
        let relDrafts = trimmed.relationshipDrafts
        // Delete removed
        let draftRelIds = Set(relDrafts.filter { !$0.isDeleted }.map(\.id))
        person.relationships.removeAll { existing in !draftRelIds.contains(existing.id) }
        // Update or add
        for draft in relDrafts where !draft.isDeleted {
            if let existing = person.relationships.first(where: { $0.id == draft.id }) {
                existing.type = draft.type
                existing.name = draft.name
                existing.customLabel = draft.customLabel.isEmpty ? nil : draft.customLabel
                existing.birthday = draft.birthday
                existing.anniversary = draft.anniversary
            } else {
                let rel = Relationship(
                    id: draft.id,
                    type: draft.type,
                    name: draft.name,
                    customLabel: draft.customLabel.isEmpty ? nil : draft.customLabel,
                    birthday: draft.birthday,
                    anniversary: draft.anniversary,
                    person: person
                )
                person.relationships.append(rel)
            }
        }
        // Apply interest drafts
        let interestDrafts = trimmed.interestDrafts
        let draftInterestIds = Set(interestDrafts.filter { !$0.isDeleted }.map(\.id))
        person.interests.removeAll { existing in !draftInterestIds.contains(existing.id) }
        for draft in interestDrafts where !draft.isDeleted {
            if let existing = person.interests.first(where: { $0.id == draft.id }) {
                existing.updateName(draft.name)
                existing.updateDetail(draft.detail.isEmpty ? nil : draft.detail)
            } else {
                let interest = Interest(
                    id: draft.id,
                    name: draft.name,
                    detail: draft.detail.isEmpty ? nil : draft.detail,
                    person: person
                )
                person.interests.append(interest)
            }
        }
        // Apply employment drafts (companies + roles)
        let companyDrafts = trimmed.employmentDrafts
        let draftCompanyIds = Set(companyDrafts.filter { !$0.isDeleted }.map(\.id))
        person.employmentHistory.removeAll { company in !draftCompanyIds.contains(company.id) }
        for companyDraft in companyDrafts where !companyDraft.isDeleted {
            let company: EmploymentCompany
            if let existing = person.employmentHistory.first(where: { $0.id == companyDraft.id }) {
                company = existing
                company.companyName = companyDraft.companyName
                company.startDate = companyDraft.startDate
                company.endDate = companyDraft.endDate
                company.isCurrent = companyDraft.isCurrent
            } else {
                company = EmploymentCompany(
                    id: companyDraft.id,
                    companyName: companyDraft.companyName,
                    startDate: companyDraft.startDate,
                    endDate: companyDraft.endDate,
                    isCurrent: companyDraft.isCurrent,
                    roles: [],
                    person: person
                )
                person.employmentHistory.append(company)
            }
            // Roles
            let roleDrafts = companyDraft.roles
            let draftRoleIds = Set(roleDrafts.filter { !$0.isDeleted }.map(\.id))
            company.roles.removeAll { role in !draftRoleIds.contains(role.id) }
            for roleDraft in roleDrafts where !roleDraft.isDeleted {
                if let existingRole = company.roles.first(where: { $0.id == roleDraft.id }) {
                    existingRole.title = roleDraft.title
                    existingRole.startDate = roleDraft.startDate
                    existingRole.endDate = roleDraft.endDate
                } else {
                    let newRole = EmploymentRole(
                        id: roleDraft.id,
                        title: roleDraft.title,
                        startDate: roleDraft.startDate,
                        endDate: roleDraft.endDate,
                        company: company
                    )
                    company.roles.append(newRole)
                }
            }
        }
        // Apply activity drafts (add/update/delete)
        let activityDrafts = trimmed.activityDrafts
        let draftActivityIds = Set(activityDrafts.filter { !$0.isDeleted }.map(\.id))
        person.activities.removeAll { existing in !draftActivityIds.contains(existing.id) }
        for draft in activityDrafts where !draft.isDeleted {
            if let existing = person.activities.first(where: { $0.id == draft.id }) {
                existing.startDate = draft.startDate
                existing.endDate = draft.endDate
                existing.notes = draft.notes.isEmpty ? nil : draft.notes
            } else {
                let activity = Activity(
                    id: draft.id,
                    startDate: draft.startDate,
                    endDate: draft.endDate,
                    notes: draft.notes.isEmpty ? nil : draft.notes,
                    person: person
                )
                person.activities.append(activity)
            }
        }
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
            "Person not found"
        case .invalidData:
            "Invalid person data"
        }
    }
}

extension Notification.Name {
    static let personDeleted = Notification.Name("plus.agility.knowyourteam.personDeleted")
}
