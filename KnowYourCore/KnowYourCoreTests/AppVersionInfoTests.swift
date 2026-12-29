import Foundation
@testable import KnowYourCore
import Testing

struct AppVersionInfoTests {
    @Test func formattedCombinesVersionBuildAndCommit() {
        let info = AppVersionInfo(
            shortVersion: "2026.12.29",
            buildNumber: "2026122905",
            gitCommit: "a1b2c3d"
        )
        #expect(info.formatted == "2026.12.29 (2026122905, a1b2c3d)")
    }

    @Test func readsKeysFromInfoDictionary() {
        let dict: [String: Any] = [
            "CFBundleShortVersionString": "2026.1.5",
            "CFBundleVersion": "2026010501",
            "GitCommit": "deadbeef"
        ]
        let info = AppVersionInfo(infoDictionary: dict)
        #expect(info.shortVersion == "2026.1.5")
        #expect(info.buildNumber == "2026010501")
        #expect(info.gitCommit == "deadbeef")
        #expect(info.formatted == "2026.1.5 (2026010501, deadbeef)")
    }

    @Test func missingOrEmptyKeysUseCleanFallbacks() {
        let info = AppVersionInfo(infoDictionary: [
            "CFBundleShortVersionString": "",
            "CFBundleVersion": "   "
        ])
        #expect(info.shortVersion == "0.0.0")
        #expect(info.buildNumber == "0")
        #expect(info.gitCommit == "unknown")
        #expect(info.formatted == "0.0.0 (0, unknown)")
    }
}
