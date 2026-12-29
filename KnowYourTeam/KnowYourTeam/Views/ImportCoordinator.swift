import KnowYourCore
import Observation
import SwiftUI
import UniformTypeIdentifiers

@MainActor
@Observable
final class ImportCoordinator {
    var showingImportPicker = false
    var loadedImportData: TeamDataExport?
    var importErrorMessage: String?

    @ObservationIgnored private let personService: PersonService
    @ObservationIgnored private let teamService: TeamService
    @ObservationIgnored private let settingsService: SettingsService

    @ObservationIgnored private var isFileAccessing: URL?

    init(personService: PersonService, teamService: TeamService, settingsService: SettingsService) {
        self.personService = personService
        self.teamService = teamService
        self.settingsService = settingsService
    }

    func startImport() {
        showingImportPicker = true
    }

    func handleImportSelection(_ result: Result<URL, Error>) {
        switch result {
        case let .success(url):
            loadImportData(from: url)
        case let .failure(error):
            if let cocoaError = error as? CocoaError, cocoaError.code == .userCancelled {
                return
            }
            importErrorMessage = "File selection failed: \(error.localizedDescription)"
        }
    }

    private func loadImportData(from url: URL) {
        Task {
            do {
                guard url.startAccessingSecurityScopedResource() else {
                    importErrorMessage = "Failed to access selected file"
                    return
                }
                isFileAccessing = url

                let jsonData = try Data(contentsOf: url)
                let service = DataExportService(
                    personService: personService,
                    teamService: teamService,
                    settingsService: settingsService
                )
                let export = try await service.importFromJSON(jsonData)

                loadedImportData = export
            } catch {
                importErrorMessage = "Failed to read file: \(error.localizedDescription)"
            }
        }
    }

    func cleanup() {
        if let url = isFileAccessing {
            url.stopAccessingSecurityScopedResource()
            isFileAccessing = nil
        }
    }
}
