import Testing
import Foundation
@testable import KnowYourCore

struct PathUtilsTests {

    // MARK: - PathUtils Tests

    @Test func testApplicationSupportDirectoryCreation() async throws {
        let directoryURL = PathUtils.applicationSupportDirectory

        // Verify the URL is in the application support directory
        let appSupportURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        #expect(directoryURL.path.hasPrefix(appSupportURL.path))

        // Verify bundle identifier is appended
        if let bundleID = Bundle.main.bundleIdentifier {
            #expect(directoryURL.lastPathComponent == bundleID)
        }

        // Verify directory exists
        #expect(FileManager.default.fileExists(atPath: directoryURL.path))

        // Verify it's a directory
        var isDirectory: ObjCBool = false
        #expect(FileManager.default.fileExists(atPath: directoryURL.path, isDirectory: &isDirectory))
        #expect(isDirectory.boolValue)
    }

    @Test func testApplicationSupportDirectoryConsistency() async throws {
        let firstCall = PathUtils.applicationSupportDirectory
        let secondCall = PathUtils.applicationSupportDirectory

        // Multiple calls should return the same URL
        #expect(firstCall == secondCall)
    }

    @Test func testApplicationSupportDirectoryFallback() async throws {
        // This test verifies that even if bundle ID is missing, we get a valid URL
        // We can't easily test the nil bundle ID case without mocking Bundle.main

        let directoryURL = PathUtils.applicationSupportDirectory

        // In normal operation, we should have a bundle ID and get the app-specific directory
        #expect(directoryURL.pathComponents.contains(where: { $0 == Bundle.main.bundleIdentifier }))

        // The URL should be a valid file URL
        #expect(directoryURL.isFileURL)

        // Should be within user domain
        #expect(directoryURL.path.hasPrefix("/Users/") || directoryURL.path.hasPrefix(NSHomeDirectory()))
    }
}