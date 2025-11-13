import Foundation

public struct PathUtils {
    public static var applicationSupportDirectory: URL {
        let fileManager = FileManager.default
        guard
            let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first,
            let bundleID = Bundle.main.bundleIdentifier
        else {
            // These should be available in a normal app environment; if not, fail loudly in debug and fall back to the documents directory.
            assertionFailure("Unable to resolve Application Support directory or bundle identifier")
            return fileManager.urls(for: .documentDirectory, in: .userDomainMask).first ?? fileManager.temporaryDirectory
        }

        let appDirectoryURL = appSupportURL.appendingPathComponent(bundleID)

        if !fileManager.fileExists(atPath: appDirectoryURL.path) {
            do {
                try fileManager.createDirectory(at: appDirectoryURL, withIntermediateDirectories: true, attributes: nil)
            } catch {
                assertionFailure("Failed to create application support directory: \(error)")
                return appSupportURL
            }
        }

        return appDirectoryURL
    }
}
