import Foundation
import SwiftUI
import CryptoKit

/// Codable data transfer object for Team to enable import/export functionality
public struct TeamDTO: Codable, Identifiable, Sendable {
    public let id: UUID
    public let name: String
    public let teamDescription: String
    public let colorName: String

    public init(
        id: UUID = UUID(),
        name: String,
        teamDescription: String = "",
        colorName: String
    ) {
        self.id = id
        self.name = name
        self.teamDescription = teamDescription
        self.colorName = colorName
    }

    public init(model: Team) {
        self.id = model.id
        self.name = model.name
        self.teamDescription = model.teamDescription ?? ""
        self.colorName = model.color.rawValue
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

// MARK: - Codable Conformance
extension TeamDTO {
    private enum CodingKeys: String, CodingKey {
        case id, name, teamDescription = "description", colorName
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.teamDescription = try container.decodeIfPresent(String.self, forKey: .teamDescription) ?? ""
        let decodedColorName = try container.decode(String.self, forKey: .colorName)
        guard TeamColor(rawValue: decodedColorName) != nil else {
            throw DecodingError.dataCorruptedError(
                forKey: .colorName,
                in: container,
                debugDescription: "Invalid team color name \(decodedColorName)"
            )
        }
        self.colorName = decodedColorName
    }
}

/// Codable data transfer object for TeamMembership to enable import/export functionality
public struct TeamMembershipDTO: Codable, Identifiable, Sendable {
    public let id: UUID
    public let personId: UUID
    public let teamId: UUID
    public let startDate: Date
    public let endDate: Date?
    public let isActive: Bool

    public init(
        id: UUID = UUID(),
        personId: UUID,
        teamId: UUID,
        startDate: Date = Date(),
        endDate: Date? = nil
    ) {
        self.id = id
        self.personId = personId
        self.teamId = teamId
        self.startDate = startDate
        self.endDate = endDate
        self.isActive = endDate == nil
    }

    public init(model: TeamMembership) {
        self.id = model.id
        self.personId = model.personId
        self.teamId = model.teamId
        self.startDate = model.startDate
        self.endDate = model.endDate
        self.isActive = model.isActive
    }

    public func toModel() -> TeamMembership {
        let membership = TeamMembership(
            personId: personId,
            teamId: teamId,
            startDate: startDate,
            endDate: endDate
        )
        membership.id = id
        return membership
    }
}

/// Complete export structure containing all team data
public struct TeamDataExport: Codable, Sendable, Identifiable {
    public let id: UUID = UUID()
    public let exportDate: Date
    public let version: String
    public let people: [PersonDTO]
    public let teams: [TeamDTO]
    public let teamMemberships: [TeamMembershipDTO]
    public let settings: AppSettingsDTO?

    public let peopleCount: Int
    public let teamsCount: Int
    public let checksum: String

    public init(
        exportDate: Date = Date(),
        version: String = "2.0",
        people: [PersonDTO],
        teams: [TeamDTO],
        teamMemberships: [TeamMembershipDTO] = [],
        settings: AppSettingsDTO? = nil
    ) {
        self.exportDate = exportDate
        self.version = version
        self.people = people
        self.teams = teams
        self.teamMemberships = teamMemberships
        self.settings = settings

        // Compute integrity fields
        self.peopleCount = people.count
        self.teamsCount = teams.count
        self.checksum = Self.computeChecksum(people: people, teams: teams, teamMemberships: teamMemberships)
    }

    private enum CodingKeys: String, CodingKey {
        case exportDate
        case version
        case people
        case teams
        case teamMemberships
        case settings
        case peopleCount
        case teamsCount
        case checksum
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.exportDate = try container.decode(Date.self, forKey: .exportDate)
        self.version = try container.decode(String.self, forKey: .version)
        self.people = try container.decode([PersonDTO].self, forKey: .people)
        self.teams = try container.decode([TeamDTO].self, forKey: .teams)
        self.teamMemberships = try container.decode([TeamMembershipDTO].self, forKey: .teamMemberships)
        self.settings = try container.decodeIfPresent(AppSettingsDTO.self, forKey: .settings)

        // Compute integrity fields from content
        self.peopleCount = people.count
        self.teamsCount = teams.count
        self.checksum = Self.computeChecksum(people: people, teams: teams, teamMemberships: teamMemberships)
    }

    /// Compute SHA256 checksum from sorted IDs for integrity verification
    private static func computeChecksum(people: [PersonDTO], teams: [TeamDTO], teamMemberships: [TeamMembershipDTO] = []) -> String {
        let sortedPeopleIds = people.map { $0.id.uuidString }.sorted()
        let sortedTeamIds = teams.map { $0.id.uuidString }.sorted()
        let sortedMembershipIds = teamMemberships.map { $0.id.uuidString }.sorted()
        let combined = (sortedPeopleIds + sortedTeamIds + sortedMembershipIds).joined(separator: ",")

        guard let data = combined.data(using: .utf8) else { return "" }
        return data.sha256Hash
    }

    public func validateIntegrity() -> Bool {
        return peopleCount == people.count &&
               teamsCount == teams.count &&
               checksum == Self.computeChecksum(people: people, teams: teams, teamMemberships: teamMemberships)
    }
}

// MARK: - SHA256 Helper
private extension Data {
    var sha256Hash: String {
        let hashed = SHA256.hash(data: self)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }
}
