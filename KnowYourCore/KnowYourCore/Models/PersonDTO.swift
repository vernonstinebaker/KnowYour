import Foundation

/// Codable data transfer object for Person to enable import/export functionality
public struct PersonDTO: Codable, Identifiable {
    public let id: UUID
    public let firstName: String
    public let lastName: String
    public let currentTitle: String
    public let onboardDate: Date
    public let onboardTitle: String
    public let profileImageBase64: String?
    public let customFields: [String: String]
    public let titleHistory: [TitleHistoryEntryDTO]
    
    public init(
        id: UUID = UUID(),
        firstName: String,
        lastName: String,
        currentTitle: String,
        onboardDate: Date,
        onboardTitle: String,
        profileImageBase64: String? = nil,
        customFields: [String: String] = [:],
        titleHistory: [TitleHistoryEntryDTO] = []
    ) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.currentTitle = currentTitle
        self.onboardDate = onboardDate
        self.onboardTitle = onboardTitle
        self.profileImageBase64 = profileImageBase64
        self.customFields = customFields
        self.titleHistory = titleHistory
    }
    
    public init(model: Person) {
        self.id = model.id
        self.firstName = model.firstName
        self.lastName = model.lastName
        self.currentTitle = model.currentTitle
        self.onboardDate = model.onboardDate
        self.onboardTitle = model.onboardTitle
        self.profileImageBase64 = model.profileImageData?.base64EncodedString()
        self.customFields = model.customFields.mapValues { $0.displayValue }
        self.titleHistory = model.titleHistory.map { TitleHistoryEntryDTO(model: $0) }
    }
    
    public func toModel() -> Person {
        let profileImageData = profileImageBase64?.data(using: .utf8).flatMap { Data(base64Encoded: $0) }
        
        let person = Person(
            firstName: firstName,
            lastName: lastName,
            currentTitle: currentTitle,
            onboardDate: onboardDate,
            onboardTitle: onboardTitle,
            profileImageData: profileImageData
        )
        
        // Set the ID to match the DTO
        person.id = id
        person.customFields = customFields.mapValues { CustomFieldValue.text($0) }
        person.titleHistory = titleHistory.map { $0.toModel() }
        
        return person
    }
}

/// Codable data transfer object for TitleHistoryEntry
public struct TitleHistoryEntryDTO: Codable, Identifiable {
    public let id: UUID
    public let title: String
    public let startDate: Date
    public let endDate: Date?
    
    public init(id: UUID = UUID(), title: String, startDate: Date, endDate: Date? = nil) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
    }
    
    public init(model: TitleHistoryEntry) {
        self.id = model.id
        self.title = model.title
        self.startDate = model.startDate
        self.endDate = model.endDate
    }
    
    public func toModel() -> TitleHistoryEntry {
        let entry = TitleHistoryEntry(
            id: id,
            title: title,
            startDate: startDate,
            endDate: endDate ?? Date()
        )
        return entry
    }
}