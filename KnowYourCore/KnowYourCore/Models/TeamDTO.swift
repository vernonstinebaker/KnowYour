import Foundation
import SwiftUI

/// Codable data transfer object for Team to enable import/export functionality
public struct TeamDTO: Codable, Identifiable {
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
public struct TeamDataExport: Codable {
    public let exportDate: Date
    public let version: String
    public let people: [PersonDTO]
    public let teams: [TeamDTO]
    public let settings: AppSettingsDTO?
    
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
    }
}