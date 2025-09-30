import Foundation
import SwiftUI

/// Service for exporting and sharing team data
public class DataExportService {
    private let personService: PersonService
    private let teamService: TeamService
    private let settingsService: SettingsService
    
    public init(personService: PersonService, teamService: TeamService, settingsService: SettingsService) {
        self.personService = personService
        self.teamService = teamService
        self.settingsService = settingsService
    }
    
    /// Creates a complete export of all team data
    public func createFullExport() throws -> TeamDataExport {
        let personDTOs = personService.people.map { PersonDTO(model: $0) }
        let teamDTOs = teamService.teams.map { team in
            let memberIds = teamService.getTeamMembers(teamId: team.id)
            return TeamDTO(model: team, memberIds: memberIds)
        }
        let settingsDTO = await MainActor.run {
            AppSettingsDTO(model: settingsService.settings)
        }
        
        return TeamDataExport(
            people: personDTOs,
            teams: teamDTOs,
            settings: settingsDTO
        )
    }
    
    /// Creates an export for specific team
    public func createTeamExport(teamId: UUID) throws -> TeamDataExport {
        let memberIds = teamService.getTeamMembers(teamId: teamId)
        let teamMembers = personService.people.filter { memberIds.contains($0.id) }
        let team = teamService.teams.first { $0.id == teamId }
        
        guard let team = team else {
            throw DataExportError.teamNotFound
        }
        
        let personDTOs = teamMembers.map { PersonDTO(model: $0) }
        let teamDTO = TeamDTO(model: team, memberIds: memberIds)
        
        return TeamDataExport(
            people: personDTOs,
            teams: [teamDTO]
        )
    }
    
    /// Exports data as JSON
    public func exportAsJSON(_ export: TeamDataExport, prettyPrinted: Bool = true) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if prettyPrinted {
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        }
        return try encoder.encode(export)
    }
    
    /// Creates a temporary file for sharing
    public func createTemporaryFile(data: Data, fileName: String) throws -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)
        try data.write(to: fileURL)
        return fileURL
    }
    
    /// Creates shareable content for different sharing methods
    public func createShareContent(export: TeamDataExport) throws -> ShareContent {
        let jsonData = try exportAsJSON(export)
        let fileName = "KnowYourTeam-Export-\(DateFormatter.filenameDateFormatter.string(from: Date())).json"
        let fileURL = try createTemporaryFile(data: jsonData, fileName: fileName)
        
        return ShareContent(
            text: "KnowYourTeam Data Export - \(export.people.count) people, \(export.teams.count) teams",
            fileURL: fileURL,
            jsonData: jsonData
        )
    }
    
    /// Imports team data from JSON
    public func importFromJSON(_ jsonData: Data) throws -> TeamDataExport {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(TeamDataExport.self, from: jsonData)
    }
    
    /// Imports and applies team data from export
    public func importAndApplyData(_ export: TeamDataExport, mergeStrategy: ImportStrategy = .replace) async throws {
        switch mergeStrategy {
        case .replace:
            // Clear existing data and replace with imported data
            try await replaceAllData(with: export)
        case .merge:
            // Merge imported data with existing data
            try await mergeData(with: export)
        }
    }
    
    private func replaceAllData(with export: TeamDataExport) async throws {
        // Convert DTOs back to models and save
        let people = export.people.map { $0.toModel() }
        let teams = export.teams.map { $0.toModel() }
        
        // Save imported data
        for person in people {
            try await personService.savePerson(person)
        }
        
        for team in teams {
            try await teamService.saveTeam(team)
        }
        
        // Apply settings if included
        if let settingsDTO = export.settings {
            let encoder = JSONEncoder()
            let settingsData = try encoder.encode(settingsDTO)
            await MainActor.run {
                do {
                    try settingsService.importSettings(from: settingsData)
                } catch {
                    // Handle import error silently for now
                }
            }
            try await settingsService.saveSettings()
        }
    }
    
    private func mergeData(with export: TeamDataExport) async throws {
        // Convert DTOs to models and merge with existing data
        let importedPeople = export.people.map { $0.toModel() }
        let importedTeams = export.teams.map { $0.toModel() }
        
        // Merge people (savePerson handles both create and update)
        for person in importedPeople {
            try await personService.savePerson(person)
        }
        
        // Merge teams
        for team in importedTeams {
            if teamService.teams.contains(where: { $0.id == team.id }) {
                // Update existing team
                teamService.updateTeam(team)
            } else {
                // Add new team
                try await teamService.saveTeam(team)
            }
        }
    }
}

/// Content prepared for sharing
public struct ShareContent {
    public let text: String
    public let fileURL: URL
    public let jsonData: Data
}

/// Strategy for importing data
public enum ImportStrategy {
    case replace  // Replace all existing data
    case merge    // Merge with existing data
}

/// Errors that can occur during data export
public enum DataExportError: LocalizedError {
    case teamNotFound
    case exportFailed(String)
    case importFailed(String)
    
    public var errorDescription: String? {
        switch self {
        case .teamNotFound:
            return "The selected team could not be found."
        case .exportFailed(let message):
            return "Export failed: \(message)"
        case .importFailed(let message):
            return "Import failed: \(message)"
        }
    }
}

extension DateFormatter {
    static let filenameDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HHmm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
}