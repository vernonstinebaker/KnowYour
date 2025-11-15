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

    // MARK: - Draft Nested Types
    public struct RelationshipDraft: Hashable, Sendable {
        public var id: UUID
        public var type: RelationshipType
        public var name: String
        public var customLabel: String
        public var birthday: Date?
        public var anniversary: Date?
        public var isNew: Bool
        public var isDeleted: Bool
        public init(
            id: UUID = UUID(),
            type: RelationshipType,
            name: String,
            customLabel: String = "",
            birthday: Date? = nil,
            anniversary: Date? = nil,
            isNew: Bool = false,
            isDeleted: Bool = false
        ) {
            self.id = id
            self.type = type
            self.name = name
            self.customLabel = customLabel
            self.birthday = birthday
            self.anniversary = anniversary
            self.isNew = isNew
            self.isDeleted = isDeleted
        }
    }

    public struct InterestDraft: Hashable, Sendable {
        public var id: UUID
        public var name: String
        public var detail: String
        public var isNew: Bool
        public var isDeleted: Bool
        public init(
            id: UUID = UUID(),
            name: String,
            detail: String = "",
            isNew: Bool = false,
            isDeleted: Bool = false
        ) {
            self.id = id
            self.name = name
            self.detail = detail
            self.isNew = isNew
            self.isDeleted = isDeleted
        }
    }

    public struct EmploymentRoleDraft: Hashable, Sendable {
        public var id: UUID
        public var title: String
        public var startDate: Date
        public var endDate: Date?
        public var isNew: Bool
        public var isDeleted: Bool
        public init(
            id: UUID = UUID(),
            title: String,
            startDate: Date,
            endDate: Date? = nil,
            isNew: Bool = false,
            isDeleted: Bool = false
        ) {
            self.id = id
            self.title = title
            self.startDate = startDate
            self.endDate = endDate
            self.isNew = isNew
            self.isDeleted = isDeleted
        }
    }

    public struct EmploymentCompanyDraft: Hashable, Sendable {
        public var id: UUID
        public var companyName: String
        public var startDate: Date
        public var endDate: Date?
        public var isCurrent: Bool
        public var roles: [EmploymentRoleDraft]
        public var isNew: Bool
        public var isDeleted: Bool
        public init(
            id: UUID = UUID(),
            companyName: String,
            startDate: Date,
            endDate: Date? = nil,
            isCurrent: Bool = false,
            roles: [EmploymentRoleDraft] = [],
            isNew: Bool = false,
            isDeleted: Bool = false
        ) {
            self.id = id
            self.companyName = companyName
            self.startDate = startDate
            self.endDate = endDate
            self.isCurrent = isCurrent
            self.roles = roles
            self.isNew = isNew
            self.isDeleted = isDeleted
        }
    }

    public struct ActivityDraft: Hashable, Sendable {
        public var id: UUID
        public var startDate: Date
        public var endDate: Date?
        public var notes: String
        public var isNew: Bool
        public var isDeleted: Bool

        /// Derived flag indicating whether any non-midnight time components are present
        /// on either the start or end date. Time inclusion is inferred (not persisted)
        /// so toggling time off normalizes dates to midnight to avoid phantom dirty state.
        public var includesTime: Bool {
            let cal = Calendar.current
            func hasTime(_ date: Date) -> Bool {
                let comps = cal.dateComponents([.hour, .minute, .second], from: date)
                return (comps.hour ?? 0) != 0 || (comps.minute ?? 0) != 0 || (comps.second ?? 0) != 0
            }
            if hasTime(startDate) { return true }
            if let endDate, hasTime(endDate) { return true }
            return false
        }

        public init(
            id: UUID = UUID(),
            startDate: Date,
            endDate: Date? = nil,
            notes: String = "",
            isNew: Bool = false,
            isDeleted: Bool = false
        ) {
            self.id = id
            self.startDate = startDate
            self.endDate = endDate
            self.notes = notes
            self.isNew = isNew
            self.isDeleted = isDeleted
        }

        /// Removes time components (sets to start of day) for both start and end dates (if present).
        /// Safe to call repeatedly; idempotent.
        public mutating func disableTimeComponents(calendar: Calendar = .current) {
            startDate = calendar.startOfDay(for: startDate)
            if let end = endDate {
                endDate = calendar.startOfDay(for: end)
            }
        }

        /// Enables time components by applying hour/minute/second from a reference date
        /// only if the draft currently has no time components. Avoids clobbering existing
        /// explicit times when toggling repeatedly.
        public mutating func enableTimeComponents(reference: Date = Date(), calendar: Calendar = .current) {
            guard !includesTime else { return }
            let ref = calendar.dateComponents([.hour, .minute, .second], from: reference)
            func apply(_ date: Date) -> Date {
                let base = calendar.startOfDay(for: date)
                return calendar.date(
                    bySettingHour: ref.hour ?? 0,
                    minute: ref.minute ?? 0,
                    second: ref.second ?? 0,
                    of: base
                ) ?? date
            }
            startDate = apply(startDate)
            if let end = endDate {
                endDate = apply(end)
            }
        }
    }

    // Draft collections
    public var relationshipDrafts: [RelationshipDraft] = []
    public var interestDrafts: [InterestDraft] = []
    public var employmentDrafts: [EmploymentCompanyDraft] = []
    public var activityDrafts: [ActivityDraft] = []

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

        // Map existing model collections into draft arrays
        self.relationshipDrafts = person.relationships.map { rel in
            RelationshipDraft(
                id: rel.id,
                type: rel.type,
                name: rel.name,
                customLabel: rel.customLabel ?? "",
                birthday: rel.birthday,
                anniversary: rel.anniversary
            )
        }
        self.interestDrafts = person.interests.map { interest in
            InterestDraft(
                id: interest.id,
                name: interest.name,
                detail: interest.detail ?? ""
            )
        }
        self.employmentDrafts = person.employmentHistory.map { company in
            EmploymentCompanyDraft(
                id: company.id,
                companyName: company.companyName,
                startDate: company.startDate,
                endDate: company.endDate,
                isCurrent: company.isCurrent,
                roles: company.roles.map { role in
                    EmploymentRoleDraft(
                        id: role.id,
                        title: role.title,
                        startDate: role.startDate,
                        endDate: role.endDate
                    )
                }
            )
        }
        self.activityDrafts = person.activities
            .sorted { $0.startDate < $1.startDate }
            .map { activity in
                ActivityDraft(
                    id: activity.id,
                    startDate: activity.startDate,
                    endDate: activity.endDate,
                    notes: activity.notes ?? ""
                )
            }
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
        case relationshipEmptyName(id: UUID)
        case interestEmptyName(id: UUID)
        case employmentCompanyEmptyName(id: UUID)
        case employmentCompanyDateInversion(id: UUID)
        case employmentRoleEmptyTitle(companyId: UUID, roleId: UUID)
        case employmentRoleDateInversion(companyId: UUID, roleId: UUID)
        case multipleCurrentCompanies
        case activityDateInversion(id: UUID)
    }

    /// Profile sections for organizing validation errors and UI layout.
    public enum ProfileSection {
        case overview
        case relationships
        case employment
        case activity
    }

    /// Validate required fields & draft collections; returns array so UI can show multiple issues simultaneously.
    public func validate() -> [ValidationError] {
        let t = trimmed()
        var issues: [ValidationError] = []

        if t.lastName.isEmpty {
            issues.append(.emptyLastName)
        }

        // Track current company count
        var currentCompanyCount = 0

        for company in employmentDrafts where !company.isDeleted {
            if company.companyName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                issues.append(.employmentCompanyEmptyName(id: company.id))
            }
            if let end = company.endDate, end < company.startDate {
                issues.append(.employmentCompanyDateInversion(id: company.id))
            }
            if company.isCurrent {
                currentCompanyCount += 1
            }
            for role in company.roles where !role.isDeleted {
                if role.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    issues.append(.employmentRoleEmptyTitle(companyId: company.id, roleId: role.id))
                }
                if let end = role.endDate, end < role.startDate {
                    issues.append(.employmentRoleDateInversion(companyId: company.id, roleId: role.id))
                }
            }
        }

        if currentCompanyCount > 1 {
            issues.append(.multipleCurrentCompanies)
        }

        for rel in relationshipDrafts where !rel.isDeleted {
            if rel.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                issues.append(.relationshipEmptyName(id: rel.id))
            }
        }

        for interest in interestDrafts where !interest.isDeleted {
            if interest.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                issues.append(.interestEmptyName(id: interest.id))
            }
        }

        for activity in activityDrafts where !activity.isDeleted {
            if let end = activity.endDate, end < activity.startDate {
                issues.append(.activityDateInversion(id: activity.id))
            }
        }

        return issues
    }

    /// Filter validation errors by profile section for contextual display.
    public func errorsForSection(_ section: ProfileSection) -> [ValidationError] {
        let allErrors = validate()
        return allErrors.filter { error in
            switch section {
            case .overview:
                switch error {
                case .emptyLastName, .interestEmptyName:
                    return true
                default:
                    return false
                }
            case .relationships:
                switch error {
                case .relationshipEmptyName:
                    return true
                default:
                    return false
                }
            case .employment:
                switch error {
                case .employmentCompanyEmptyName,
                     .employmentCompanyDateInversion,
                     .employmentRoleEmptyTitle,
                     .employmentRoleDateInversion,
                     .multipleCurrentCompanies:
                    return true
                default:
                    return false
                }
            case .activity:
                switch error {
                case .activityDateInversion:
                    return true
                default:
                    return false
                }
            }
        }
    }

    /// Get validation errors that are blocking (errors) vs warnings (currently none).
    public func blockingErrors() -> [ValidationError] {
        validate() // All current errors are blocking
    }

    /// Get validation warnings that don't prevent saving (currently none).
    public func validationWarnings() -> [ValidationError] {
        [] // No warnings implemented yet
    }

    /// Whether the draft has any validation errors that prevent saving.
    public func hasBlockingErrors() -> Bool {
        !blockingErrors().isEmpty
    }

    /// Whether the draft has any validation warnings.
    public func hasValidationWarnings() -> Bool {
        !validationWarnings().isEmpty
    }

    /// Returns a user-friendly message for a validation error.
    public static nonisolated func message(for error: ValidationError) -> String {
        switch error {
        case .emptyLastName:
            return "Last name cannot be empty"
        case .interestEmptyName:
            return "Interest name cannot be empty"
        case .relationshipEmptyName:
            return "Relationship name cannot be empty"
        case .employmentCompanyEmptyName:
            return "Company name cannot be empty"
        case .employmentCompanyDateInversion:
            return "Company end date must be after start"
        case .employmentRoleEmptyTitle:
            return "Role title cannot be empty"
        case .employmentRoleDateInversion:
            return "Role end date must be after start"
        case .multipleCurrentCompanies:
            return "Only one current company allowed"
        case .activityDateInversion:
            return "Activity end date must be after start"
        }
    }

    /// Whether the draft differs from the original person (basic scalar comparison for now).
    public func isDirty(comparedTo person: Person) -> Bool {
        if person.firstName != firstName ||
            (person.middleName ?? "") != middleName ||
            person.lastName != lastName ||
            (person.preferredName ?? "") != preferredName ||
            person.currentTitle != currentTitle ||
            person.onboardDate != onboardDate ||
            person.onboardTitle != onboardTitle ||
            person.birthday != birthday ||
            (person.email ?? "") != email ||
            (person.phone ?? "") != phone ||
            person.profileImageData != profileImageData {
            return true
        }

        // Normalize drafts vs models (ignore ordering for now by sorting on id)
        // We avoid tuple Equatable synthesis issues under upcoming features by
        // mapping to canonical string representations.

        struct RelationshipKey {
            let id: UUID
            let type: RelationshipType
            let name: String
            let customLabel: String
            let birthday: Date?
            let anniversary: Date?
        }

        func relKey(_ r: RelationshipKey) -> String {
            "\(r.id.uuidString)|\(r.type.rawValue)|\(r.name)|\(r.customLabel)|b:\(r.birthday?.timeIntervalSince1970 ?? -1)|a:\(r.anniversary?.timeIntervalSince1970 ?? -1)"
        }

        let modelRelSet = person.relationships
            .sorted { $0.id.uuidString < $1.id.uuidString }
            .map {
                relKey(
                    RelationshipKey(
                        id: $0.id,
                        type: $0.type,
                        name: $0.name,
                        customLabel: $0.customLabel ?? "",
                        birthday: $0.birthday,
                        anniversary: $0.anniversary
                    )
                )
            }

        let draftRelSet = relationshipDrafts
            .filter { !$0.isDeleted }
            .sorted { $0.id.uuidString < $1.id.uuidString }
            .map {
                relKey(
                    RelationshipKey(
                        id: $0.id,
                        type: $0.type,
                        name: $0.name,
                        customLabel: $0.customLabel,
                        birthday: $0.birthday,
                        anniversary: $0.anniversary
                    )
                )
            }

        if modelRelSet != draftRelSet {
            return true
        }

        func interestKey(id: UUID, name: String, detail: String) -> String {
            "\(id.uuidString)|\(name)|\(detail)"
        }

        let modelInterestSet = person.interests
            .sorted { $0.id.uuidString < $1.id.uuidString }
            .map { interestKey(id: $0.id, name: $0.name, detail: $0.detail ?? "") }

        let draftInterestSet = interestDrafts
            .filter { !$0.isDeleted }
            .sorted { $0.id.uuidString < $1.id.uuidString }
            .map { interestKey(id: $0.id, name: $0.name, detail: $0.detail) }

        if modelInterestSet != draftInterestSet {
            return true
        }

        func employmentKey(
            companyId: UUID,
            name: String,
            start: Date,
            end: Date?,
            current: Bool,
            roles: [EmploymentRoleDraft]
        ) -> String {
            let rolesPart = roles
                .filter { !$0.isDeleted }
                .sorted { $0.id.uuidString < $1.id.uuidString }
                .map { role in
                    "r:\(role.id.uuidString)|\(role.title)|s:\(role.startDate.timeIntervalSince1970)|e:\(role.endDate?.timeIntervalSince1970 ?? -1)"
                }
                .joined(separator: ";")
            return "c:\(companyId.uuidString)|\(name)|s:\(start.timeIntervalSince1970)|e:\(end?.timeIntervalSince1970 ?? -1)|cur:\(current)|\(rolesPart)"
        }

        let modelEmploymentSet = person.employmentHistory
            .sorted { $0.id.uuidString < $1.id.uuidString }
            .map { company in
                employmentKey(
                    companyId: company.id,
                    name: company.companyName,
                    start: company.startDate,
                    end: company.endDate,
                    current: company.isCurrent,
                    roles: company.roles.map {
                        EmploymentRoleDraft(
                            id: $0.id,
                            title: $0.title,
                            startDate: $0.startDate,
                            endDate: $0.endDate
                        )
                    }
                )
            }

        let draftEmploymentSet = employmentDrafts
            .filter { !$0.isDeleted }
            .sorted { $0.id.uuidString < $1.id.uuidString }
            .map {
                employmentKey(
                    companyId: $0.id,
                    name: $0.companyName,
                    start: $0.startDate,
                    end: $0.endDate,
                    current: $0.isCurrent,
                    roles: $0.roles
                )
            }

        if modelEmploymentSet != draftEmploymentSet {
            return true
        }

        let cal = Calendar.current
        func hasTime(_ date: Date) -> Bool {
            let comps = cal.dateComponents([.hour, .minute, .second], from: date)
            return (comps.hour ?? 0) != 0 || (comps.minute ?? 0) != 0 || (comps.second ?? 0) != 0
        }

        // Build lookup of original activity time presence (either start or end has non-midnight components)
        var originalActivityTime: [UUID: Bool] = [:]
        for a in person.activities {
            originalActivityTime[a.id] = hasTime(a.startDate) || (a.endDate.map(hasTime) ?? false)
        }

        func activityKey(
            id: UUID,
            start: Date,
            end: Date?,
            notes: String,
            originalHadTime: Bool
        ) -> String {
            let cal = Calendar.current
            let s: TimeInterval
            let e: TimeInterval
            
            if originalHadTime {
                // When original had time, normalize to midnight for comparison
                // This matches what disableTimeComponents() does
                s = cal.startOfDay(for: start).timeIntervalSince1970
                e = end.map { cal.startOfDay(for: $0).timeIntervalSince1970 } ?? -1
            } else {
                // When original didn't have time, compare exact timestamps
                s = start.timeIntervalSince1970
                e = end?.timeIntervalSince1970 ?? -1
            }
            
            return "a:\(id.uuidString)|mode:full|s:\(s)|e:\(e)|n:\(notes)"
        }

        let modelActivitySet = person.activities
            .sorted { $0.id.uuidString < $1.id.uuidString }
            .map { act in
                let hadTime = originalActivityTime[act.id] ?? false
                return activityKey(
                    id: act.id,
                    start: act.startDate,
                    end: act.endDate,
                    notes: act.notes ?? "",
                    originalHadTime: hadTime
                )
            }

        let draftActivitySet = activityDrafts
            .filter { !$0.isDeleted }
            .sorted { $0.id.uuidString < $1.id.uuidString }
            .map { draft in
                let hadTime = originalActivityTime[draft.id] ?? false
                return activityKey(
                    id: draft.id,
                    start: draft.startDate,
                    end: draft.endDate,
                    notes: draft.notes,
                    originalHadTime: hadTime
                )
            }

        if modelActivitySet != draftActivitySet {
            return true
        }

        return false
    }
}
