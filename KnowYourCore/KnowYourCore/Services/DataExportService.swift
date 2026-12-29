import Foundation
import OSLog
import SwiftData

/// Service for exporting and sharing team data
public class DataExportService {
    private let personService: PersonService
    private let teamService: TeamService
    private let settingsService: SettingsService
    private let logger = Logger(subsystem: "plus.agility.knowyourteam", category: "DataExportService")

    public init(personService: PersonService, teamService: TeamService, settingsService: SettingsService) {
        self.personService = personService
        self.teamService = teamService
        self.settingsService = settingsService
    }

    private static let filenameDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HHmm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()

    /// Creates an export for specific team
    public enum ExportScope: Equatable, Hashable, Sendable {
        case all
        case team(UUID)
        case person(UUID)
    }

    public struct ExportOptions: Equatable, Sendable {
        public let scope: ExportScope
        public let includeSettings: Bool
        public let prettyPrint: Bool

        public init(scope: ExportScope = .all, includeSettings: Bool = true, prettyPrint: Bool = true) {
            self.scope = scope
            self.includeSettings = includeSettings
            self.prettyPrint = prettyPrint
        }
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

    /// Creates a temporary file for sharing with improved error handling
    public func createTemporaryFile(data: Data, fileName: String) throws -> URL {
        // Validate fileName
        guard !fileName.isEmpty else {
            throw DataExportError.temporaryFileCreationFailed
        }

        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)

        do {
            if !FileManager.default.fileExists(atPath: tempDir.path) {
                try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true, attributes: nil)
            }

            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.removeItem(at: fileURL)
            }

            try data.write(to: fileURL, options: [.atomic])
        } catch {
            throw DataExportError.temporaryFileCreationFailed
        }

        return fileURL
    }

    /// Creates shareable content optimized for iOS sharing (no file system dependency)
    public func createInMemoryShareContent(export: TeamDataExport) throws -> ShareContent {
        let jsonData = try exportAsJSON(export)
        let fileName = "KnowYourTeam-Export-\(DataExportService.filenameDateFormatter.string(from: Date())).json"
        return ShareContent(
            text: "KnowYourTeam Data Export - \(export.people.count) people, \(export.teams.count) teams",
            fileURL: nil,
            jsonData: jsonData,
            fileName: fileName,
            peopleCount: export.peopleCount,
            teamsCount: export.teamsCount,
            checksum: export.checksum
        )
    }

    // MARK: Unified Export Builder

    /// Progress callback for background operations
    public typealias ProgressCallback = @Sendable (Double) -> Void

    /// Builds export with background processing and optional progress indication
    public func buildExport(options: ExportOptions, progress: ProgressCallback? = nil) async throws -> TeamDataExport {
        // Phase 1: Capture data snapshots and create Sendable DTOs on main actor (SwiftData requirement)
        let snapshot = captureDataSnapshots(options: options, progress: progress)

        // Phase 2: Apply filtering and create final export off the main actor using only Sendable DTOs
        return await Task.detached {
            Self.processExportInBackground(
                snapshot: snapshot,
                options: options,
                progress: progress
            )
        }.value
    }

    // Legacy buildExportLegacy removed; use buildExport(options:) instead.

    // MARK: - Background Processing Helpers

    /// Data snapshot structure for thread-safe transfer
    private struct DataSnapshot: Sendable {
        let peopleData: [PersonDTO]
        let teamsData: [TeamDTO]
        let teamMemberships: [TeamMembershipDTO]
        let settingsDTO: AppSettingsDTO?
    }

    /// Captures data snapshots on main actor (required for SwiftData access)
    @MainActor
    private func captureDataSnapshots(options: ExportOptions, progress: ProgressCallback?) -> DataSnapshot {
        progress?(0.1) // 10% - Starting data capture

        let people = personService.people
        let teams = teamService.teams

        progress?(0.3) // 30% - Data captured, converting to DTOs

        // Convert to DTOs on main actor to avoid Sendable issues
        let personDTOs = people.map { PersonDTO(model: $0) }

        progress?(0.4) // 40% - Person DTOs created

        // Capture team membership history and convert to DTOs
        let membershipHistory = teamService.getMembershipHistory()
        let teamMembershipDTOs = membershipHistory.map { TeamMembershipDTO(model: $0) }

        let teamDTOs = teams.map { TeamDTO(model: $0) }

        progress?(0.6) // 60% - Team DTOs created

        let settingsDTO = options.includeSettings ? AppSettingsDTO(model: settingsService.settings) : nil

        progress?(0.7) // 70% - Ready for background processing

        return DataSnapshot(
            peopleData: personDTOs,
            teamsData: teamDTOs,
            teamMemberships: teamMembershipDTOs,
            settingsDTO: settingsDTO
        )
    }

    /// Processes export filtering and final assembly on background thread
    private nonisolated static func processExportInBackground(
        snapshot: DataSnapshot,
        options: ExportOptions,
        progress: ProgressCallback?
    ) -> TeamDataExport {
        progress?(0.8) // 80% - Starting background filtering

        let settingsDTO = snapshot.settingsDTO

        progress?(0.9) // 90% - Settings DTO ready

        // Apply scope filtering
        let result: TeamDataExport
        switch options.scope {
        case .all:
            result = TeamDataExport(
                people: snapshot.peopleData,
                teams: snapshot.teamsData,
                teamMemberships: snapshot.teamMemberships,
                settings: options.includeSettings ? settingsDTO : nil
            )
        case let .team(id):
            let filteredMemberships = snapshot.teamMemberships.filter { $0.teamId == id }
            let memberIds = Set(filteredMemberships.map(\.personId))
            let filteredPeople = snapshot.peopleData.filter { memberIds.contains($0.id) }
            let filteredTeams = snapshot.teamsData.filter { $0.id == id }
            let filteredSettings = options.includeSettings ? settingsDTO : nil
            result = TeamDataExport(
                people: filteredPeople,
                teams: filteredTeams,
                teamMemberships: filteredMemberships,
                settings: filteredSettings
            )
        case let .person(id):
            let filteredPeople = snapshot.peopleData.filter { $0.id == id }
            let filteredMemberships = snapshot.teamMemberships.filter { $0.personId == id }
            let teamIds = Set(filteredMemberships.map(\.teamId))
            let personTeams = snapshot.teamsData.filter { teamIds.contains($0.id) }
            let filteredSettings = options.includeSettings ? settingsDTO : nil
            result = TeamDataExport(
                people: filteredPeople,
                teams: personTeams,
                teamMemberships: filteredMemberships,
                settings: filteredSettings
            )
        }

        progress?(1.0) // 100% - Export complete

        return result
    }

    /// Updated share content factory using unified builder.
    /// - Parameter useTemporaryFile: When true (default), writes JSON to a temp file and returns its URL for platform
    /// share sheets that prefer a file (macOS & some iOS targets).
    ///                                When false, returns in-memory only (fileURL nil) for lightweight sharing /
    /// previews.
    public func createShareContent(
        export: TeamDataExport,
        useTemporaryFile: Bool = true,
        prettyPrinted: Bool = true
    ) throws -> ShareContent {
        let jsonData = try exportAsJSON(export, prettyPrinted: prettyPrinted)
        let fileName = "KnowYourTeam-Export-\(DataExportService.filenameDateFormatter.string(from: Date())).json"
        var fileURL: URL?
        if useTemporaryFile {
            // Best-effort temp file creation; fall back silently to in-memory if it fails
            if let url = try? createTemporaryFile(data: jsonData, fileName: fileName) {
                fileURL = url
            }
        }
        return ShareContent(
            text: "KnowYourTeam Data Export - \(export.people.count) people, \(export.teams.count) teams",
            fileURL: fileURL,
            jsonData: jsonData,
            fileName: fileName,
            peopleCount: export.peopleCount,
            teamsCount: export.teamsCount,
            checksum: export.checksum
        )
    }

    /// Imports team data from JSON
    public func importFromJSON(_ jsonData: Data) async throws -> TeamDataExport {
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
        // Clear existing data first (people, teams) to ensure true replacement
        // Delete people
        for existing in personService.people { // personService.people reflects last loaded state
            try? await personService.deletePerson(withId: existing.id)
        }
        // Delete teams
        for existingTeam in teamService.teams {
            teamService.deleteTeam(id: existingTeam.id)
        }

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

        // Restore team membership history from the exported data
        await MainActor.run {
            // First, import the full membership history if available
            if !export.teamMemberships.isEmpty {
                for membershipDTO in export.teamMemberships {
                    let membership = membershipDTO.toModel()
                    teamService.context.insert(membership)
                }
            }

            // Save all membership changes
            try? teamService.context.save()
        }

        // Apply settings if included
        if let settingsDTO = export.settings {
            let encoder = JSONEncoder()
            let settingsData = try encoder.encode(settingsDTO)
            try settingsService.importSettings(from: settingsData)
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

        // Restore team membership history from the exported data
        await MainActor.run {
            // First, import the full membership history if available
            if !export.teamMemberships.isEmpty {
                for membershipDTO in export.teamMemberships {
                    // Check if this membership already exists to avoid duplicates
                    let existingMembership = teamService.getTeamMembershipHistory(for: membershipDTO.personId)
                        .first { $0.teamId == membershipDTO.teamId && $0.startDate == membershipDTO.startDate }

                    if existingMembership == nil {
                        let membership = membershipDTO.toModel()
                        teamService.context.insert(membership)
                    }
                }
            }

            // Save all membership changes
            try? teamService.context.save()
        }
    }
}

/// Content prepared for sharing
public struct ShareContent {
    public let text: String
    public let fileURL: URL?
    public let jsonData: Data
    public let fileName: String
    // Integrity metadata surfaced for UI (optional for backward compatibility)
    public let peopleCount: Int?
    public let teamsCount: Int?
    public let checksum: String?

    public init(
        text: String,
        fileURL: URL?,
        jsonData: Data,
        fileName: String,
        peopleCount: Int?,
        teamsCount: Int?,
        checksum: String?
    ) {
        self.text = text
        self.fileURL = fileURL
        self.jsonData = jsonData
        self.fileName = fileName
        self.peopleCount = peopleCount
        self.teamsCount = teamsCount
        self.checksum = checksum
    }
}

/// Strategy for importing data
public enum ImportStrategy {
    case replace // Replace all existing data
    case merge // Merge with existing data
}

/// Errors that can occur during data export
public enum DataExportError: LocalizedError, Equatable {
    case teamNotFound
    case exportFailed(String)
    case importFailed(String)
    case fileAccessDenied
    case temporaryFileCreationFailed

    public var errorDescription: String? {
        switch self {
        case .teamNotFound:
            "The selected team could not be found."
        case let .exportFailed(message):
            "Export failed: \(message)"
        case let .importFailed(message):
            "Import failed: \(message)"
        case .fileAccessDenied:
            "Unable to access the selected file. Please ensure the app has permission to access this location."
        case .temporaryFileCreationFailed:
            "Unable to create temporary file. Please try using the copy or system share options instead."
        }
    }

    public var recoverySuggestion: String? {
        switch self {
        case .fileAccessDenied:
            "Try selecting a file from your Documents or iCloud Drive folder, or use the Files app to grant access."
        case .temporaryFileCreationFailed:
            "Use the 'Copy JSON' option to copy the data to your clipboard, or try the 'Share via System' option."
        default:
            nil
        }
    }

    public static func == (lhs: DataExportError, rhs: DataExportError) -> Bool {
        switch (lhs, rhs) {
        case (.teamNotFound, .teamNotFound), (.fileAccessDenied, .fileAccessDenied), (
            .temporaryFileCreationFailed,
            .temporaryFileCreationFailed
        ):
            true
        case let (.exportFailed(lm), .exportFailed(rm)):
            lm == rm
        case let (.importFailed(lm), .importFailed(rm)):
            lm == rm
        default:
            false
        }
    }
}
