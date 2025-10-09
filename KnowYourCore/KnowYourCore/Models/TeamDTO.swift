import Foundation
import SwiftUI
import CryptoKit

/// Codable data transfer object for Team to enable import/export functionality
public struct TeamDTO: Codable, Identifiable, Sendable {
    public let id: UUID
    public let name: String
    public let teamDescription: String
    public let colorName: String
    public let memberIds: [UUID]
    
    public init(
        id: UUID = UUID(),
        name: String,
        teamDescription: String = "",
        colorName: String,
        memberIds: [UUID] = []
    ) {
        self.id = id
        self.name = name
        self.teamDescription = teamDescription
        self.colorName = colorName
        self.memberIds = memberIds
    }
    
    public init(model: Team, memberIds: [UUID] = []) {
        self.id = model.id
        self.name = model.name
        self.teamDescription = model.teamDescription ?? ""
        self.colorName = model.color.rawValue
        self.memberIds = memberIds
    }
    
    public func toModel() -> Team {
        let team = Team(
            name: name,
            teamDescription: teamDescription,
            color: TeamColor(rawValue: colorName) ?? .blue
        )
        team.id = id
        return team
    }
}


/// Complete export structure containing all team data
public struct TeamDataExport: Codable, Sendable {
    public let exportDate: Date
    public let version: String
    public let people: [PersonDTO]
    public let teams: [TeamDTO]
    public let settings: AppSettingsDTO?
    
    // Integrity metadata (optional for backward compatibility)
    public let peopleCount: Int?
    public let teamsCount: Int?
    public let checksum: String?
    
    public init(
        exportDate: Date = Date(),
        version: String = "1.0",
        people: [PersonDTO],
        teams: [TeamDTO],
        settings: AppSettingsDTO? = nil
    ) {
        self.exportDate = exportDate
        self.version = version
        self.people = people
        self.teams = teams
        self.settings = settings
        
        // Compute integrity fields
        self.peopleCount = people.count
        self.teamsCount = teams.count
        self.checksum = Self.computeChecksum(people: people, teams: teams)
    }
    
    /// Compute SHA256 checksum from sorted IDs for integrity verification
    private static func computeChecksum(people: [PersonDTO], teams: [TeamDTO]) -> String {
        let sortedPeopleIds = people.map { $0.id.uuidString }.sorted()
        let sortedTeamIds = teams.map { $0.id.uuidString }.sorted()
        let combined = (sortedPeopleIds + sortedTeamIds).joined(separator: ",")
        
        guard let data = combined.data(using: .utf8) else { return "" }
        return data.sha256Hash
    }
    
    /// Validate export integrity (returns true if metadata missing for backward compat)
    public func validateIntegrity() -> Bool {
        guard let peopleCount = peopleCount,
              let teamsCount = teamsCount,
              let checksum = checksum else {
            // No integrity metadata present (old format)
            return true
        }
        
        return peopleCount == people.count &&
               teamsCount == teams.count &&
               checksum == Self.computeChecksum(people: people, teams: teams)
    }
}

// MARK: - SHA256 Helper
private extension Data {
    var sha256Hash: String {
        let hashed = SHA256.hash(data: self)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }
}