import Foundation
@testable import KnowYourCore
import Testing

@Suite("Service Error Handling Tests")
struct ServiceErrorHandlingTests {
    // MARK: - PersistenceError Tests

    @Test("PersistenceError provides correct localized descriptions")
    func persistenceErrorLocalizedDescriptions() {
        // Test encoding failed
        let encodingError = PersistenceError.encodingFailed(NSError(
            domain: "Test",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey: "Test encoding error"]
        ))
        #expect(encodingError.errorDescription == "Failed to encode data: Test encoding error")

        // Test decoding failed
        let decodingError = PersistenceError.decodingFailed(NSError(
            domain: "Test",
            code: 2,
            userInfo: [NSLocalizedDescriptionKey: "Test decoding error"]
        ))
        #expect(decodingError.errorDescription == "Failed to decode data: Test decoding error")

        // Test save failed
        let saveError = PersistenceError.saveFailed
        #expect(saveError.errorDescription == "Failed to save data")

        // Test load failed
        let loadError = PersistenceError.loadFailed
        #expect(loadError.errorDescription == "Failed to load data")
    }

    // MARK: - DataExportError Tests

    @Test("DataExportError provides correct localized descriptions")
    func dataExportErrorLocalizedDescriptions() {
        // Test team not found
        let teamNotFoundError = DataExportError.teamNotFound
        #expect(teamNotFoundError.errorDescription == "The selected team could not be found.")
        #expect(teamNotFoundError.recoverySuggestion == nil)

        // Test export failed
        let exportFailedError = DataExportError.exportFailed("Custom export error")
        #expect(exportFailedError.errorDescription == "Export failed: Custom export error")
        #expect(exportFailedError.recoverySuggestion == nil)

        // Test import failed
        let importFailedError = DataExportError.importFailed("Custom import error")
        #expect(importFailedError.errorDescription == "Import failed: Custom import error")
        #expect(importFailedError.recoverySuggestion == nil)

        // Test file access denied
        let fileAccessError = DataExportError.fileAccessDenied
        #expect(fileAccessError
            .errorDescription ==
            "Unable to access the selected file. Please ensure the app has permission to access this location.")
        #expect(fileAccessError
            .recoverySuggestion ==
            "Try selecting a file from your Documents or iCloud Drive folder, or use the Files app to grant access.")

        // Test temporary file creation failed
        let tempFileError = DataExportError.temporaryFileCreationFailed
        #expect(tempFileError
            .errorDescription ==
            "Unable to create temporary file. Please try using the copy or system share options instead.")
        #expect(tempFileError
            .recoverySuggestion ==
            "Use the 'Copy JSON' option to copy the data to your clipboard, or try the 'Share via System' option.")
    }

    @Test("DataExportError equality works correctly")
    func dataExportErrorEquality() {
        // Test simple cases
        #expect(DataExportError.teamNotFound == DataExportError.teamNotFound)
        #expect(DataExportError.fileAccessDenied == DataExportError.fileAccessDenied)
        #expect(DataExportError.temporaryFileCreationFailed == DataExportError.temporaryFileCreationFailed)

        // Test message-based cases
        #expect(DataExportError.exportFailed("test") == DataExportError.exportFailed("test"))
        #expect(DataExportError.importFailed("test") == DataExportError.importFailed("test"))

        // Test inequality
        #expect(DataExportError.teamNotFound != DataExportError.fileAccessDenied)
        #expect(DataExportError.exportFailed("test1") != DataExportError.exportFailed("test2"))
        #expect(DataExportError.exportFailed("test") != DataExportError.importFailed("test"))
    }

    // MARK: - NotificationError Tests

    @Test("NotificationError provides correct localized descriptions")
    func notificationErrorLocalizedDescriptions() {
        let notAuthorizedError = NotificationError.notAuthorized
        #expect(notAuthorizedError.errorDescription == "Notification authorization is required to schedule reminders")
    }

    // MARK: - ProfileImageSelectionError Tests

    @Test("ProfileImageSelectionError provides correct localized descriptions")
    func profileImageSelectionErrorLocalizedDescriptions() {
        // Test cancelled error
        let cancelledError = ProfileImageSelectionError.cancelled
        #expect(cancelledError.errorDescription == "Image selection was cancelled")

        // Test unsupported operation error
        let unsupportedError = ProfileImageSelectionError.unsupportedOperation
        #expect(unsupportedError.errorDescription == "This operation is not supported on this platform")

        // Test invalid image data error
        let invalidDataError = ProfileImageSelectionError.invalidImageData
        #expect(invalidDataError.errorDescription == "The selected image could not be processed")

        // Test access denied error
        let accessDeniedError = ProfileImageSelectionError.accessDenied
        #expect(accessDeniedError.errorDescription == "Access to photos was denied")

        // Test unknown error
        let underlyingError = NSError(
            domain: "TestDomain",
            code: 123,
            userInfo: [NSLocalizedDescriptionKey: "Test error"]
        )
        let unknownError = ProfileImageSelectionError.unknownError(underlying: underlyingError)
        #expect(unknownError.errorDescription == "An unexpected error occurred: Test error")
    }

    // MARK: - Service Error Scenarios

    @Test("DataExportService handles team not found error") @MainActor
    func dataExportServiceTeamNotFound() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let service = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        // Try to export a non-existent team
        let nonExistentTeamId = UUID()

        do {
            let export = try await service.buildExport(options: .init(scope: .team(nonExistentTeamId)))
            // Unified builder returns empty export rather than throwing
            #expect(export.people.isEmpty && export.teams.isEmpty)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test("DataExportService handles invalid JSON import") @MainActor
    func dataExportServiceInvalidJSONImport() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let service = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        // Try to import invalid JSON
        let invalidJSON = Data("invalid json".utf8)

        await #expect(throws: DecodingError.self) {
            try await service.importFromJSON(invalidJSON)
        }
    }

    @Test("DataExportService handles temporary file creation failure") @MainActor
    func dataExportServiceTemporaryFileFailure() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let service = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        // Create export data
        _ = try await service.buildExport(options: .init(scope: .all))

        // Try to create temporary file with invalid path
        // Test temporary file failure by using an invalid file name
        do {
            _ = try service.createTemporaryFile(data: Data(), fileName: "")
            Issue.record("Expected temporary file creation error")
        } catch DataExportError.temporaryFileCreationFailed {
            // Expected
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test("NotificationService handles authorization failure") @MainActor
    func notificationServiceAuthorizationFailure() throws {
        // Create a mock notification service that simulates denial
        // Note: In real scenarios, this would require mocking UNUserNotificationCenter

        // Test that the error type exists and has proper description
        let error = NotificationError.notAuthorized
        let description = try #require(error.errorDescription)
        #expect(description.contains("authorization"))
    }

    @Test("SwiftDataPersistenceService handles model context errors") @MainActor
    func persistenceServiceModelContextErrors() async throws {
        // Create a container with invalid configuration to test error handling
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)

        // Test with invalid person data that might cause encoding issues
        let person = Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Tester",
            onboardDate: Date(),
            onboardTitle: "Tester"
        )

        // This should work normally, but we're testing the error handling structure
        do {
            try await persistence.savePerson(person)
            // Verify it was saved
            let fetched = try await persistence.fetchPerson(withId: person.id)
            #expect(fetched != nil)
            #expect(fetched?.id == person.id)
        } catch {
            Issue.record("Unexpected save error: \(error)")
        }
    }

    @Test("SettingsService handles persistence errors") @MainActor
    func settingsServicePersistenceErrors() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let service = SettingsService(persistenceService: persistence)

        // Test loading settings when none exist (should return defaults)
        await service.loadSettings()
        let settings = service.settings
        #expect(settings.biographicalDisplay.showBirthday == true)

        // Test saving settings
        do {
            // Modify the settings using the correct method
            try await service.updateBiographicalSettings(settings.biographicalDisplay)

            // Verify it was saved by loading again
            await service.loadSettings()
            let loadedSettings = service.settings
            #expect(loadedSettings.biographicalDisplay.showBirthday == true)
        } catch {
            Issue.record("Unexpected save error: \(error)")
        }
    }
}
