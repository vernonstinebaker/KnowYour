import Foundation

/// Value-type draft for editing a Person without mutating the live model until commit.
public struct PersonEditSession: Hashable, Sendable {
    public var id: UUID
    public var firstName: String
    public var middleName: String
    public var lastName: String
    public var preferredName: String
    public var currentTitle: String
    public var onboardDate: Date
    public var onboardTitle: String
    public var birthday: Date?
    public var email: String
    public var phone: String
    public var profileImageData: Data?
    // Future: relationships, custom fields, etc.

    public init(person: Person) {
        self.id = person.id
        self.firstName = person.firstName
        self.middleName = person.middleName ?? ""
        self.lastName = person.lastName
        self.preferredName = person.preferredName ?? ""
        self.currentTitle = person.currentTitle
        self.onboardDate = person.onboardDate
        self.onboardTitle = person.onboardTitle
        self.birthday = person.birthday
        self.email = person.email ?? ""
        self.phone = person.phone ?? ""
        self.profileImageData = person.profileImageData
    }

    /// Returns a trimmed canonicalized copy (whitespace collapsed at ends only for now).
    public func trimmed() -> PersonEditSession {
        var copy = self
        copy.firstName = copy.firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.middleName = copy.middleName.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.lastName = copy.lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.preferredName = copy.preferredName.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.currentTitle = copy.currentTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.onboardTitle = copy.onboardTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.email = copy.email.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.phone = copy.phone.trimmingCharacters(in: .whitespacesAndNewlines)
        return copy
    }

    public enum ValidationError: Error, Equatable {
        case emptyLastName
    }

    /// Validate required fields; returns array so UI can show multiple issues simultaneously.
    public func validate() -> [ValidationError] {
        let t = trimmed()
        var issues: [ValidationError] = []
        if t.lastName.isEmpty { issues.append(.emptyLastName) }
        return issues
    }

    /// Whether the draft differs from the original person (basic scalar comparison for now).
    public func isDirty(comparedTo person: Person) -> Bool {
        return person.firstName != firstName ||
        (person.middleName ?? "") != middleName ||
        person.lastName != lastName ||
        (person.preferredName ?? "") != preferredName ||
        person.currentTitle != currentTitle ||
        person.onboardDate != onboardDate ||
        person.onboardTitle != onboardTitle ||
        person.birthday != birthday ||
        (person.email ?? "") != email ||
        (person.phone ?? "") != phone ||
        person.profileImageData != profileImageData
    }
}
