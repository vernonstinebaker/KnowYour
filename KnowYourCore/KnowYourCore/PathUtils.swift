import Foundation

public struct PathUtils {
    public static var applicationSupportDirectory: URL {
        let fileManager = FileManager.default
        let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let bundleID = Bundle.main.bundleIdentifier!
        let appDirectoryURL = appSupportURL.appendingPathComponent(bundleID)

        if !fileManager.fileExists(atPath: appDirectoryURL.path) {
            try! fileManager.createDirectory(at: appDirectoryURL, withIntermediateDirectories: true, attributes: nil)
        }
        return appDirectoryURL
    }
}
