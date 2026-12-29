import CryptoKit
@testable import KnowYourCore
import SwiftUI
import Testing

/// Lightweight textual snapshot testing for SwiftUI views.
/// Generates deterministic string representations of view hierarchies for regression testing.
/// Uses SwiftUI-native APIs to avoid UIKit/AppKit hierarchy manipulation.
enum SnapshotHelper {
    /// Configuration for snapshot generation
    struct Configuration {
        let includeAccessibilityIdentifiers: Bool
        let includeModifiers: Bool
        let sortAttributes: Bool

        static let `default` = Configuration(
            includeAccessibilityIdentifiers: true,
            includeModifiers: false, // Keep minimal for stability
            sortAttributes: true
        )
    }

    /// Generate a textual snapshot of a SwiftUI view using SwiftUI-native APIs
    @MainActor
    static func snapshot(
        of view: some View,
        configuration: Configuration = .default,
        file: StaticString = #file,
        line: UInt = #line
    ) -> String {
        // Use SwiftUI-native approach to avoid UIHostingController hierarchy issues
        generateSwiftUIViewDescription(
            for: view,
            configuration: configuration,
            level: 0
        )
    }

    /// Generate SwiftUI view description without accessing UIKit/AppKit internals
    private static func generateSwiftUIViewDescription<V: View>(
        for view: V,
        configuration: Configuration,
        level: Int
    ) -> String {
        let indent = String(repeating: "  ", count: level)
        var description = "\(indent)\(type(of: V.self))"

        // Extract view information using SwiftUI reflection
        let mirror = Mirror(reflecting: view)

        // Add accessibility identifier if present and configured
        if configuration.includeAccessibilityIdentifiers {
            // Try to extract accessibility identifier from the view's properties
            if let accessibilityId = extractAccessibilityIdentifier(from: mirror) {
                description += " [id: \(accessibilityId)]"
            }
        }

        // Add view type information
        description += " type: \(mirror.displayStyle.map(String.init(describing:)) ?? "unknown")"

        // Add child view information recursively
        if !mirror.children.isEmpty {
            description += " {\n"
            for (_, child) in mirror.children {
                if let childView = child as? any View {
                    let childDescription = generateSwiftUIViewDescription(
                        for: childView,
                        configuration: configuration,
                        level: level + 1
                    )
                    description += childDescription + "\n"
                }
            }
            description += "\(indent)}"
        }

        return description
    }

    /// Extract accessibility identifier from view mirror
    private static func extractAccessibilityIdentifier(from mirror: Mirror) -> String? {
        // Look for accessibility identifier in the view's properties
        for (_, value) in mirror.children {
            if let stringValue = value as? String, !stringValue.isEmpty {
                // This is a heuristic - in practice, we'd need more sophisticated
                // reflection to properly identify accessibility identifiers
                return stringValue
            }
        }
        return nil
    }

    /// Generate SHA256 hash of view snapshot for comparison
    @MainActor
    static func hash(
        of view: some View,
        configuration: Configuration = .default
    ) -> String {
        let snapshot = snapshot(of: view, configuration: configuration)
        return sha256(snapshot)
    }

    /// Assert that a view matches a known hash baseline
    @MainActor
    static func assertMatches(
        view: some View,
        expectedHash: String,
        configuration: Configuration = .default,
        file: StaticString = #file,
        line: UInt = #line
    ) {
        let actualHash = hash(of: view, configuration: configuration)

        #expect(
            actualHash == expectedHash,
            "View snapshot hash mismatch.\nExpected: \(expectedHash)\nActual: \(actualHash)",
            sourceLocation: SourceLocation(
                fileID: file.description,
                filePath: file.description,
                line: Int(line),
                column: 0
            )
        )
    }

    // MARK: - Private Implementation

    private static func sha256(_ string: String) -> String {
        let data = Data(string.utf8)
        let digest = SHA256.hash(data: data)
        return digest.compactMap { String(format: "%02x", $0) }.joined()
    }
}

// MARK: - Test Infrastructure Extensions

@MainActor
extension SnapshotHelper {
    /// Generate baseline snapshot for a view (use this to create initial hashes)
    static func generateBaseline(
        for view: some View,
        name: String,
        configuration: Configuration = .default
    ) -> String {
        let hash = hash(of: view, configuration: configuration)
        print("Baseline hash for '\(name)': \(hash)")
        return hash
    }
}
