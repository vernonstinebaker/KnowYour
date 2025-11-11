import XCTest
import SwiftUI
import Testing
import CryptoKit
@testable import KnowYourCore

/// Lightweight textual snapshot testing for SwiftUI views.
/// Generates deterministic string representations of view hierarchies for regression testing.
struct SnapshotHelper {
    
    /// Configuration for snapshot generation
    struct Configuration {
        let includeAccessibilityIdentifiers: Bool
        let includeModifiers: Bool  
        let sortAttributes: Bool
        
        static let `default` = Configuration(
            includeAccessibilityIdentifiers: true,
            includeModifiers: false,  // Keep minimal for stability
            sortAttributes: true
        )
    }
    
    /// Generate a textual snapshot of a SwiftUI view
    @MainActor
    static func snapshot<V: View>(
        of view: V,
        configuration: Configuration = .default,
        file: StaticString = #file,
        line: UInt = #line
    ) -> String {
        #if canImport(UIKit)
        let hostingController = UIHostingController(rootView: view)
        #else
        let hostingController = NSHostingController(rootView: view)
        #endif
        
        // Force view to render
        _ = hostingController.view
        
        // Generate textual representation
        let description = generateViewDescription(
            for: hostingController.view,
            configuration: configuration,
            level: 0
        )
        
        return description
    }
    
    /// Generate SHA256 hash of view snapshot for comparison
    @MainActor
    static func hash<V: View>(
        of view: V,
        configuration: Configuration = .default
    ) -> String {
        let snapshot = self.snapshot(of: view, configuration: configuration)
        return sha256(snapshot)
    }
    
    /// Assert that a view matches a known hash baseline
    @MainActor
    static func assertMatches<V: View>(
        view: V,
        expectedHash: String,
        configuration: Configuration = .default,
        file: StaticString = #file,
        line: UInt = #line
    ) {
        let actualHash = hash(of: view, configuration: configuration)
        
        #expect(
            actualHash == expectedHash,
            "View snapshot hash mismatch.\nExpected: \(expectedHash)\nActual: \(actualHash)",
            sourceLocation: SourceLocation(fileID: file.description, filePath: file.description, line: Int(line), column: 0)
        )
    }
    
    // MARK: - Private Implementation
    
    private static func generateViewDescription(
        for view: PlatformView?,
        configuration: Configuration,
        level: Int
    ) -> String {
        guard let view = view else { return "" }
        
        let indent = String(repeating: "  ", count: level)
        var description = "\(indent)\(type(of: view))"
        
        // Add accessibility identifier if present and configured
        if configuration.includeAccessibilityIdentifiers {
            let identifier = (view.accessibilityIdentifier as? String) ?? ""
            if !identifier.isEmpty {
                description += " [id: \(identifier)]"
            }
        }
        
        // Add frame info for layout regression detection
        let frame = view.frame
        description += " frame: \(formatFrame(frame))"
        
        // Add subviews recursively
        let subviews = view.subviews
        if !subviews.isEmpty {
            description += " {\n"
            for subview in subviews {
                let subDescription = generateViewDescription(
                    for: subview,
                    configuration: configuration,
                    level: level + 1
                )
                if !subDescription.isEmpty {
                    description += subDescription + "\n"
                }
            }
            description += "\(indent)}"
        }
        
        return description
    }
    
    private static func formatFrame(_ frame: PlatformRect) -> String {
        return "(\(Int(frame.origin.x)),\(Int(frame.origin.y)),\(Int(frame.size.width)),\(Int(frame.size.height)))"
    }
    
    private static func sha256(_ string: String) -> String {
        let data = Data(string.utf8)
        let digest = SHA256.hash(data: data)
        return digest.compactMap { String(format: "%02x", $0) }.joined()
    }
}

// MARK: - Platform Types

#if canImport(UIKit)
typealias PlatformView = UIView
typealias PlatformRect = CGRect
#else
typealias PlatformView = NSView
typealias PlatformRect = NSRect
#endif

// MARK: - Test Infrastructure Extensions

extension SnapshotHelper {
    /// Generate baseline snapshot for a view (use this to create initial hashes)
    @MainActor
    static func generateBaseline<V: View>(
        for view: V,
        name: String,
        configuration: Configuration = .default
    ) -> String {
        let hash = self.hash(of: view, configuration: configuration)
        print("Baseline hash for '\(name)': \(hash)")
        return hash
    }
}