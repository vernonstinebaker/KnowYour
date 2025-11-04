import Foundation
import SwiftData
import OSLog

/// Service for exporting and sharing team data
public class DataExportService {
    private let personService: PersonService
    private let teamService: TeamService
    private let settingsService: SettingsService
    private let logger = Logger(subsystem: "com.knowyourteam", category: "DataExportService")
    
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
    
    /// Creates a complete export of all team data
    @available(*, deprecated, message: "Use buildExport(options:) instead")
    public func createFullExport() async throws -> TeamDataExport {
        let people = personService.people
        let teams = teamService.teams

        let personDTOs = people.map { PersonDTO(model: $0) }
        let teamDTOs = teams.map { team in
            let memberIds = teamService.getTeamMembers(teamId: team.id)
            return TeamDTO(model: team, memberIds: memberIds)
        }

        // Capture team membership history
        let membershipHistory = teamService.getMembershipHistory()
        let teamMembershipDTOs = membershipHistory.map { TeamMembershipDTO(model: $0) }

        let settingsDTO = AppSettingsDTO(model: settingsService.settings)

        return TeamDataExport(
            people: personDTOs,
            teams: teamDTOs,
            teamMemberships: teamMembershipDTOs,
            settings: settingsDTO
        )
    }
    
    /// Creates an export for specific team
    public enum ExportScope: Equatable, Hashable {
        case all
        case team(UUID)
        case person(UUID)
    }
    
    public struct ExportOptions: Equatable {
        public let scope: ExportScope
        public let includeSettings: Bool
        public let prettyPrint: Bool
        
        public init(scope: ExportScope = .all, includeSettings: Bool = true, prettyPrint: Bool = true) {
            self.scope = scope
            self.includeSettings = includeSettings
            self.prettyPrint = prettyPrint
        }
    }
    
    /// Legacy method retained until call sites migrated; prefer buildExport(options:)
    @available(*, deprecated, message: "Use buildExport(options:) with .team scope instead")
    public func createTeamExport(teamId: UUID) throws -> TeamDataExport {
        let memberIds = teamService.getTeamMembers(teamId: teamId)
        let teamMembers = personService.people.filter { memberIds.contains($0.id) }
        let team = teamService.teams.first { $0.id == teamId }
        
        guard let team = team else {
            throw DataExportError.teamNotFound
        }
        
        let personDTOs = teamMembers.map { PersonDTO(model: $0) }
        let teamDTO = TeamDTO(model: team, memberIds: memberIds)
        
        // Capture team membership history for this team
        let membershipHistory = teamService.getMembershipHistory()
        let teamMembershipDTOs = membershipHistory.filter { $0.teamId == teamId }.map { TeamMembershipDTO(model: $0) }
        
        return TeamDataExport(
            people: personDTOs,
            teams: [teamDTO],
            teamMemberships: teamMembershipDTOs,
            settings: nil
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
    
    /// Creates a temporary file for sharing with improved error handling
    public func createTemporaryFile(data: Data, fileName: String) throws -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)
        
        // Ensure the temporary directory exists
        if !FileManager.default.fileExists(atPath: tempDir.path) {
            try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true, attributes: nil)
        }
        
        // Remove existing file if it exists
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
        }
        
        // Write the data with error context
        do {
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            throw DataExportError.exportFailed("Failed to write temporary file: \(error.localizedDescription)")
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
        // Phase 1: Capture data snapshots and create DTOs on main thread (SwiftData requirement)
        let (dataSnapshot, settings) = await captureDataSnapshots(options: options, progress: progress)
        
        // Phase 2: Apply filtering and create final export on background thread
        return await Task.detached {
            await self.processExportInBackground(
                snapshot: dataSnapshot,
                settings: settings,
                options: options,
                progress: progress
            )
        }.value
    }
    
    /// Legacy method for backward compatibility
    public func buildExportLegacy(options: ExportOptions) async throws -> TeamDataExport {
        let people = personService.people
        let teams = teamService.teams

        let personDTOs = people.map { PersonDTO(model: $0) }
        let teamDTOs = teams.map { team in
            let memberIds = teamService.getTeamMembers(teamId: team.id)
            return TeamDTO(model: team, memberIds: memberIds)
        }

        // Capture team membership history for legacy compatibility
        let membershipHistory = teamService.getMembershipHistory()
        let teamMembershipDTOs = membershipHistory.map { TeamMembershipDTO(model: $0) }

        let settingsDTO = AppSettingsDTO(model: settingsService.settings)

        switch options.scope {
        case .all:
            let full = TeamDataExport(people: personDTOs, teams: teamDTOs, teamMemberships: teamMembershipDTOs, settings: settingsDTO)
            if options.includeSettings { return full }
            return TeamDataExport(people: personDTOs, teams: teamDTOs, teamMemberships: teamMembershipDTOs, settings: nil)
        case .team(let id):
            let memberIds = teamDTOs.first { $0.id == id }?.memberIds ?? []
            let filteredPeople = personDTOs.filter { memberIds.contains($0.id) }
            let filteredTeams = teamDTOs.filter { $0.id == id }
            let filteredMemberships = teamMembershipDTOs.filter { $0.teamId == id }
            let settings = options.includeSettings ? settingsDTO : nil
            return TeamDataExport(people: filteredPeople, teams: filteredTeams, teamMemberships: filteredMemberships, settings: settings)
        case .person(let id):
            let filteredPeople = personDTOs.filter { $0.id == id }
            // Include teams that this person is a member of
            let personTeams = teamDTOs.filter { team in
                team.memberIds.contains(id)
            }
            // Include membership history for this person
            let filteredMemberships = teamMembershipDTOs.filter { $0.personId == id }
            let settings = options.includeSettings ? settingsDTO : nil
            return TeamDataExport(people: filteredPeople, teams: personTeams, teamMemberships: filteredMemberships, settings: settings)
        }
    }
    
    // MARK: - Background Processing Helpers
    
    /// Data snapshot structure for thread-safe transfer
    private struct DataSnapshot: Sendable {
        let peopleData: [PersonDTO]
        let teamsData: [TeamDTO]
        let teamMemberships: [TeamMembershipDTO]
    }
    
    /// Captures data snapshots on main thread (required for SwiftData access)
    @MainActor
    private func captureDataSnapshots(options: ExportOptions, progress: ProgressCallback?) async -> (DataSnapshot, AppSettings?) {
        progress?(0.1) // 10% - Starting data capture
        
        let people = personService.people
        let teams = teamService.teams
        
        progress?(0.3) // 30% - Data captured, converting to DTOs
        
        // Convert to DTOs on main thread to avoid Sendable issues
        let personDTOs = people.map { PersonDTO(model: $0) }
        
        progress?(0.4) // 40% - Person DTOs created
        
        // Capture team membership history and convert to DTOs
        let membershipHistory = teamService.getMembershipHistory()
        let teamMembershipDTOs = membershipHistory.map { TeamMembershipDTO(model: $0) }
        
        // Also capture current memberships for TeamDTO compatibility
        let currentMemberships: [UUID: [UUID]] = teams.reduce(into: [:]) { result, team in
            result[team.id] = teamService.getTeamMembers(teamId: team.id)
        }
        
        let teamDTOs = teams.map { team in
            let memberIds = currentMemberships[team.id] ?? []
            return TeamDTO(model: team, memberIds: memberIds)
        }
        
        progress?(0.6) // 60% - Team DTOs created
        
        let settings = options.includeSettings ? settingsService.settings : nil
        
        progress?(0.7) // 70% - Ready for background processing
        
        let snapshot = DataSnapshot(
            peopleData: personDTOs,
            teamsData: teamDTOs,
            teamMemberships: teamMembershipDTOs
        )
        
        return (snapshot, settings)
    }
    
    /// Processes export filtering and final assembly on background thread
    private func processExportInBackground(
        snapshot: DataSnapshot,
        settings: AppSettings?,
        options: ExportOptions,
        progress: ProgressCallback?
    ) async -> TeamDataExport {
        progress?(0.8) // 80% - Starting background filtering
        
        let settingsDTO = settings.map { AppSettingsDTO(model: $0) }
        
        progress?(0.9) // 90% - Settings DTO created
        
        // Apply scope filtering
        let result: TeamDataExport
        switch options.scope {
        case .all:
            let full = TeamDataExport(people: snapshot.peopleData, teams: snapshot.teamsData, teamMemberships: snapshot.teamMemberships, settings: settingsDTO)
            result = options.includeSettings ? full : TeamDataExport(people: snapshot.peopleData, teams: snapshot.teamsData, teamMemberships: snapshot.teamMemberships, settings: nil)
        case .team(let id):
            let memberIds = snapshot.teamsData.first { $0.id == id }?.memberIds ?? []
            let filteredPeople = snapshot.peopleData.filter { memberIds.contains($0.id) }
            let filteredTeams = snapshot.teamsData.filter { $0.id == id }
            let filteredMemberships = snapshot.teamMemberships.filter { $0.teamId == id }
            let filteredSettings = options.includeSettings ? settingsDTO : nil
            result = TeamDataExport(people: filteredPeople, teams: filteredTeams, teamMemberships: filteredMemberships, settings: filteredSettings)
        case .person(let id):
            let filteredPeople = snapshot.peopleData.filter { $0.id == id }
            // Include teams that this person is a member of
            let personTeams = snapshot.teamsData.filter { team in
                team.memberIds.contains(id)
            }
            // Include membership history for this person
            let filteredMemberships = snapshot.teamMemberships.filter { $0.personId == id }
            let filteredSettings = options.includeSettings ? settingsDTO : nil
            result = TeamDataExport(people: filteredPeople, teams: personTeams, teamMemberships: filteredMemberships, settings: filteredSettings)
        }
        
        progress?(1.0) // 100% - Export complete
        
        return result
    }
    
    /// Updated share content factory using unified builder.
    /// - Parameter useTemporaryFile: When true (default), writes JSON to a temp file and returns its URL for platform share sheets that prefer a file (macOS & some iOS targets).
    ///                                When false, returns in-memory only (fileURL nil) for lightweight sharing / previews.
    public func createShareContent(export: TeamDataExport, useTemporaryFile: Bool = true, prettyPrinted: Bool = true) throws -> ShareContent {
        let jsonData = try exportAsJSON(export, prettyPrinted: prettyPrinted)
        let fileName = "KnowYourTeam-Export-\(DataExportService.filenameDateFormatter.string(from: Date())).json"
        var fileURL: URL? = nil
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
        
        // Validate memberIds cache consistency after import
        try await validateMemberIdsConsistency()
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

        // Associate people with teams
        for teamDTO in export.teams {
            let team = teams.first { $0.id == teamDTO.id }
            let members = people.filter { teamDTO.memberIds.contains($0.id) }
            if let team = team {
                for member in members {
                    do {
                        try teamService.addPersonToTeam(personId: member.id, teamId: team.id)
                    } catch {
                        logger.error("Failed to add person \(member.id) to team \(team.id) during import: \(error)")
                        // Continue with other members rather than failing the entire import
                    }
                }
            }
        }
        
        // Restore team membership history from the exported data
        await MainActor.run {
            // First, import the full membership history if available
            if !export.teamMemberships.isEmpty {
                for membershipDTO in export.teamMemberships {
                    let membership = membershipDTO.toModel()
                    teamService.context.insert(membership)
                }
            } else {
                // Fallback for legacy exports without membership history
                // Create membership records with fallback dates for current team assignments
                let fallbackDate = Date.distantPast // Use distant past for unknown start dates
                for teamDTO in export.teams {
                    for memberId in teamDTO.memberIds {
                        let membership = TeamMembership(
                            personId: memberId,
                            teamId: teamDTO.id,
                            startDate: fallbackDate,
                            endDate: nil
                        )
                        teamService.context.insert(membership)
                    }
                }
            }
            
            // Save all membership changes
            try? teamService.context.save()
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

        // Associate people with teams
        for teamDTO in export.teams {
            let team = importedTeams.first { $0.id == teamDTO.id }
            let members = importedPeople.filter { teamDTO.memberIds.contains($0.id) }
            if let team = team {
                for member in members {
                    do {
                        try teamService.addPersonToTeam(personId: member.id, teamId: team.id)
                    } catch {
                        logger.error("Failed to add person \(member.id) to team \(team.id) during merge import: \(error)")
                        // Continue with other members rather than failing the entire import
                    }
                }
            }
        }
        
        // Restore team membership history from the exported data
        await MainActor.run {
            var teamsToUpdate = Set<UUID>()
            
            // First, import the full membership history if available
            if !export.teamMemberships.isEmpty {
                for membershipDTO in export.teamMemberships {
                    // Check if this membership already exists to avoid duplicates
                    let existingMembership = teamService.getTeamMembershipHistory(for: membershipDTO.personId)
                        .first { $0.teamId == membershipDTO.teamId && $0.startDate == membershipDTO.startDate }
                    
                    if existingMembership == nil {
                        let membership = membershipDTO.toModel()
                        teamService.context.insert(membership)
                        
                        // Track teams that need memberIds updated
                        if membership.isActive {
                            teamsToUpdate.insert(membership.teamId)
                        }
                    }
                }
            } else {
                // Fallback for legacy exports without membership history
                // Create membership records with fallback dates for current team assignments
                let fallbackDate = Date.distantPast // Use distant past for unknown start dates
                for teamDTO in export.teams {
                    for memberId in teamDTO.memberIds {
                        // Only add if the person exists and isn't already a member
                        if personService.people.contains(where: { $0.id == memberId }) {
                            let existingMembers = teamService.getTeamMembers(teamId: teamDTO.id)
                            if !existingMembers.contains(memberId) {
                                let membership = TeamMembership(
                                    personId: memberId,
                                    teamId: teamDTO.id,
                                    startDate: fallbackDate,
                                    endDate: nil
                                )
                                teamService.context.insert(membership)
                                
                                // Track teams that need memberIds updated
                                teamsToUpdate.insert(teamDTO.id)
                            }
                        }
                    }
                }
            }
            
            // Update memberIds for all affected teams
            for teamId in teamsToUpdate {
                if let team = try? teamService.context.fetch(FetchDescriptor<Team>(predicate: #Predicate<Team> { $0.id == teamId })).first {
                    // Get current active members from membership records
                    let activeMembers = teamService.getTeamMembers(teamId: teamId)
                    team.memberIds = Set(activeMembers)
                }
            }
            
            // Save all membership changes
            try? teamService.context.save()
        }
    }
    
    /// Validates that Team.memberIds cache is consistent with active TeamMembership records
    private func validateMemberIdsConsistency() async throws {
        let teams = teamService.teams
        
        for team in teams {
            let expectedMembers = teamService.getTeamMembers(teamId: team.id)
            let expectedMemberIds = Set(expectedMembers)
            
            if team.memberIds != expectedMemberIds {
                // Log inconsistency and fix it
                logger.warning("Team \(team.id) memberIds cache inconsistent. Expected: \(expectedMemberIds), Found: \(team.memberIds)")
                
                // Fix the inconsistency
                team.memberIds = expectedMemberIds
                team.updateModifiedDate()
                
                do {
                    try teamService.context.save()
                } catch {
                    throw DataExportError.importFailed("Failed to fix memberIds cache inconsistency: \(error.localizedDescription)")
                }
            }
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
    
    public init(text: String, fileURL: URL?, jsonData: Data, fileName: String, peopleCount: Int?, teamsCount: Int?, checksum: String?) {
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
    case replace  // Replace all existing data
    case merge    // Merge with existing data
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
            return "The selected team could not be found."
        case .exportFailed(let message):
            return "Export failed: \(message)"
        case .importFailed(let message):
            return "Import failed: \(message)"
        case .fileAccessDenied:
            return "Unable to access the selected file. Please ensure the app has permission to access this location."
        case .temporaryFileCreationFailed:
            return "Unable to create temporary file. Please try using the copy or system share options instead."
        }
    }
    
    public var recoverySuggestion: String? {
        switch self {
        case .fileAccessDenied:
            return "Try selecting a file from your Documents or iCloud Drive folder, or use the Files app to grant access."
        case .temporaryFileCreationFailed:
            return "Use the 'Copy JSON' option to copy the data to your clipboard, or try the 'Share via System' option."
        default:
            return nil
        }
    }
    
    public static func ==(lhs: DataExportError, rhs: DataExportError) -> Bool {
        switch (lhs, rhs) {
        case (.teamNotFound, .teamNotFound), (.fileAccessDenied, .fileAccessDenied), (.temporaryFileCreationFailed, .temporaryFileCreationFailed):
            return true
        case (.exportFailed(let lm), .exportFailed(let rm)):
            return lm == rm
        case (.importFailed(let lm), .importFailed(let rm)):
            return lm == rm
        default:
            return false
        }
    }
}

