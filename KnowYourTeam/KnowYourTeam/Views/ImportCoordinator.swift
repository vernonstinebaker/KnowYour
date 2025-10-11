import Combine
import SwiftUI
import KnowYourCore
import UniformTypeIdentifiers

@MainActor
class ImportCoordinator: ObservableObject {
    @Published var showingImportPicker = false
    @Published var loadedImportData: TeamDataExport?
    @Published var importErrorMessage: String?

    private let personService: PersonService
    private let teamService: TeamService
    private let settingsService: SettingsService
    
    private var isFileAccessing: URL?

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
        case .success(let url):
            loadImportData(from: url)
        case .failure(let error):
            if let cocoaError = error as? CocoaError, cocoaError.code == .userCancelled {
                // no-op on cancel
            } else {
                importErrorMessage = "File selection failed: \(error.localizedDescription)"
            }
        }
    }

    private func loadImportData(from url: URL) {
        Task {
            do {
                guard url.startAccessingSecurityScopedResource() else {
                    importErrorMessage = "Failed to access selected file"
                    return
                }
                self.isFileAccessing = url
                
                let jsonData = try Data(contentsOf: url)
                let service = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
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
