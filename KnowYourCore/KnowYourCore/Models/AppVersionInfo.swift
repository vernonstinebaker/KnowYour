import Foundation

/// Fleet version metadata stamped by the conditional `Inject Git Version` build phase.
/// Displays as `YYYY.M.D (YYYYMMDDNN, shortHash)`.
public struct AppVersionInfo: Equatable, Sendable {
    public let shortVersion: String
    public let buildNumber: String
    public let gitCommit: String

    public init(shortVersion: String, buildNumber: String, gitCommit: String) {
        self.shortVersion = shortVersion
        self.buildNumber = buildNumber
        self.gitCommit = gitCommit
    }

    public init(infoDictionary: [String: Any]?) {
        func value(for key: String, fallback: String) -> String {
            guard let raw = infoDictionary?[key] as? String else { return fallback }
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? fallback : trimmed
        }

        shortVersion = value(for: "CFBundleShortVersionString", fallback: "0.0.0")
        buildNumber = value(for: "CFBundleVersion", fallback: "0")
        gitCommit = value(for: "GitCommit", fallback: "unknown")
    }

    public static var current: AppVersionInfo {
        AppVersionInfo(infoDictionary: Bundle.main.infoDictionary)
    }

    public var formatted: String {
        "\(shortVersion) (\(buildNumber), \(gitCommit))"
    }
}
