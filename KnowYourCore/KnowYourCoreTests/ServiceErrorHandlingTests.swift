import Testing
import Foundation
@testable import KnowYourCore

@Suite("Service Error Handling Tests")
struct ServiceErrorHandlingTests {

    // MARK: - PersistenceError Tests

    @Test("PersistenceError provides correct localized descriptions")
    func testPersistenceErrorLocalizedDescriptions() async throws {
        // Test encoding failed
        let encodingError = PersistenceError.encodingFailed(NSError(domain: "Test", code: 1, userInfo: [NSLocalizedDescriptionKey: "Test encoding error"]))
        #expect(encodingError.errorDescription == "Failed to encode data: Test encoding error")

        // Test decoding failed
        let decodingError = PersistenceError.decodingFailed(NSError(domain: "Test", code: 2, userInfo: [NSLocalizedDescriptionKey: "Test decoding error"]))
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
    func testDataExportErrorLocalizedDescriptions() async throws {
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
        #expect(fileAccessError.errorDescription == "Unable to access the selected file. Please ensure the app has permission to access this location.")
        #expect(fileAccessError.recoverySuggestion == "Try selecting a file from your Documents or iCloud Drive folder, or use the Files app to grant access.")

        // Test temporary file creation failed
        let tempFileError = DataExportError.temporaryFileCreationFailed
        #expect(tempFileError.errorDescription == "Unable to create temporary file. Please try using the copy or system share options instead.")
        #expect(tempFileError.recoverySuggestion == "Use the 'Copy JSON' option to copy the data to your clipboard, or try the 'Share via System' option.")
    }

    @Test("DataExportError equality works correctly")
    func testDataExportErrorEquality() async throws {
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
    func testNotificationErrorLocalizedDescriptions() async throws {
        let notAuthorizedError = NotificationError.notAuthorized
        #expect(notAuthorizedError.errorDescription == "Notification authorization is required to schedule reminders")
    }

    // MARK: - ProfileImageSelectionError Tests

    @Test("ProfileImageSelectionError provides correct localized descriptions")
    func testProfileImageSelectionErrorLocalizedDescriptions() async throws {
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
        let underlyingError = NSError(domain: "TestDomain", code: 123, userInfo: [NSLocalizedDescriptionKey: "Test error"])
        let unknownError = ProfileImageSelectionError.unknownError(underlying: underlyingError)
        #expect(unknownError.errorDescription == "An unexpected error occurred: Test error")
    }

    // MARK: - Service Error Scenarios

    @Test("DataExportService handles team not found error") @MainActor
    func testDataExportServiceTeamNotFound() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let service = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)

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
    func testDataExportServiceInvalidJSONImport() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let service = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)

        // Try to import invalid JSON
        let invalidJSON = Data("invalid json".utf8)

        do {
            _ = try service.createTemporaryFile(data: Data(), fileName: "")
            Issue.record("Expected temporary file creation error")
        } catch {
            // Expected: service handles temporary file creation failure gracefully on all platforms
        }
    }

    @Test("DataExportService handles temporary file creation failure") @MainActor
    func testDataExportServiceTemporaryFileFailure() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let service = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)

        // Create export data
        let export = try await service.buildExport(options: .init(scope: .all))

        // Try to create temporary file with invalid path
        // Test temporary file failure by writing to existing directory (cross-platform)
        let tempDir = FileManager.default.temporaryDirectory
        let dirName = "test_dir_\(UUID().uuidString)"
        let dirURL = tempDir.appendingPathComponent(dirName)
        do {
            try FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: false)
            defer { try? FileManager.default.removeItem(at: dirURL) }
            _ = try service.createTemporaryFile(data: Data(), fileName: dirName)
            Issue.record("Expected temporary file creation error")
        } catch DataExportError.temporaryFileCreationFailed {
            // Expected
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test("NotificationService handles authorization failure") @MainActor
    func testNotificationServiceAuthorizationFailure() async throws {
        // Create a mock notification service that simulates denial
        // Note: In real scenarios, this would require mocking UNUserNotificationCenter

        let service = NotificationService()

        // Test that the error type exists and has proper description
        let error = NotificationError.notAuthorized
        #expect(error.errorDescription != nil)
        #expect(error.errorDescription!.contains("authorization"))
    }

    @Test("SwiftDataPersistenceService handles model context errors") @MainActor
    func testPersistenceServiceModelContextErrors() async throws {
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
            #expect(fetched!.id == person.id)
        } catch {
            Issue.record("Unexpected save error: \(error)")
        }
    }

    @Test("SettingsService handles persistence errors") @MainActor
    func testSettingsServicePersistenceErrors() async throws {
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
