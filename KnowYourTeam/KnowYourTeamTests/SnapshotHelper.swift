import Foundation
import SwiftUI
#if os(iOS)
import UIKit
#elif os(macOS)
import AppKit
#endif
#if canImport(CryptoKit)
import CryptoKit
#endif

/// Lightweight textual snapshot of a SwiftUI view hierarchy.
/// Focuses on accessibility identifiers/labels and basic view class names for stability.
enum SnapshotHelper {
    /// Renders a SwiftUI view and returns a textual hierarchy snapshot.
    /// - Parameters:
    ///   - view: The SwiftUI view to snapshot
    ///   - size: The target size for layout. Defaults to a medium sheet size.
    ///   - includeLabels: Whether to include accessibility labels/titles in the textual snapshot. Defaults to true.
    /// - Returns: A stable textual representation of the platform view hierarchy focusing on accessibility metadata.
    @MainActor
    static func snapshot<V: View>(_ view: V, size: CGSize = CGSize(width: 900, height: 620), includeLabels: Bool = true) -> String {
        #if os(iOS)
        let hosting = UIHostingController(rootView: view)
        hosting.view.frame = CGRect(origin: .zero, size: size)
        hosting.view.setNeedsLayout()
        hosting.view.layoutIfNeeded()
        return describe(view: hosting.view, includeLabels: includeLabels)
        #elseif os(macOS)
        let hosting = NSHostingView(rootView: view)
        hosting.frame = CGRect(origin: .zero, size: size)
        hosting.layoutSubtreeIfNeeded()
        return describe(view: hosting, includeLabels: includeLabels)
        #else
        return "unsupported-platform"
        #endif
    }

    /// Produces a SHA256 hash of the snapshot for compact regression checks.
    @MainActor
    static func hash<V: View>(_ view: V, size: CGSize = CGSize(width: 900, height: 620), includeLabels: Bool = true) -> String {
        let text = snapshot(view, size: size, includeLabels: includeLabels)
        return sha256(text)
    }

    // MARK: - Private helpers

    private static func sha256(_ text: String) -> String {
        let data = Data(text.utf8)
        #if canImport(CryptoKit)
        let digest = SHA256.hash(data: data)
        return digest.compactMap { String(format: "%02x", $0) }.joined()
        #else
        // Minimal inline SHA256 to avoid external deps (fallback):
        // For environments without CryptoKit, return a simple checksum placeholder
        // Note: Tests should not rely solely on the hash in that case
        return String(data.count, radix: 16)
        #endif
    }

    #if os(iOS)
    private static func describe(view: UIView, depth: Int = 0, includeLabels: Bool) -> String {
        let indent = String(repeating: "  ", count: depth)
        let cls = String(describing: type(of: view))
        let id = view.accessibilityIdentifier
        let label = view.accessibilityLabel
        var line = "\(indent)\(cls)"
        if let id = id, !id.isEmpty { line += " id=\(id)" }
        if includeLabels, let label = label, !label.isEmpty { line += " label=\(label)" }
        var parts = [line]
        for sub in view.subviews {
            parts.append(describe(view: sub, depth: depth + 1, includeLabels: includeLabels))
        }
        return parts.joined(separator: "\n")
    }
    #elseif os(macOS)
    private static func getAXIdentifier(_ any: AnyObject) -> String? {
        if let view = any as? NSView {
            if let raw = view.identifier?.rawValue, !raw.isEmpty { return raw }
        }
        if let id = any.value(forKey: "accessibilityIdentifier") as? String, !id.isEmpty { return id }
        if let id = any.value(forKey: "AXIdentifier") as? String, !id.isEmpty { return id }
        return nil
    }

    private static func getAXLabel(_ any: AnyObject) -> String? {
        if let label = any.value(forKey: "accessibilityLabel") as? String, !label.isEmpty { return label }
        if let title = any.value(forKey: "accessibilityTitle") as? String, !title.isEmpty { return title }
        if let desc = any.value(forKey: "AXDescription") as? String, !desc.isEmpty { return desc }
        return nil
    }

    private static func describe(view: NSView, depth: Int = 0, includeLabels: Bool) -> String {
        let indent = String(repeating: "  ", count: depth)
        let cls = String(describing: type(of: view))
        // Try multiple strategies to extract identifiers/labels for SwiftUI-hosted views
        let id = getAXIdentifier(view as AnyObject) ?? ""
        let label = getAXLabel(view as AnyObject) ?? ""
        var line = "\(indent)\(cls)"
        if !id.isEmpty { line += " id=\(id)" }
        if includeLabels, !label.isEmpty { line += " label=\(label)" }
        var parts = [line]
        // Include direct accessibility children (SwiftUI often exposes elements here)
        if let axChildren = (view as AnyObject).value(forKey: "accessibilityChildren") as? [AnyObject] {
            for child in axChildren {
                let childId = getAXIdentifier(child) ?? ""
                let childLabel = getAXLabel(child) ?? ""
                if !childId.isEmpty || (!childLabel.isEmpty && includeLabels) {
                    var axLine = "\(indent)  AXElement"
                    if !childId.isEmpty { axLine += " id=\(childId)" }
                    if includeLabels, !childLabel.isEmpty { axLine += " label=\(childLabel)" }
                    parts.append(axLine)
                } else if !childId.isEmpty {
                    // If labels are excluded but there's an id, still record the element
                    var axLine = "\(indent)  AXElement id=\(childId)"
                    parts.append(axLine)
                }
            }
        }
        // Recurse into subviews
        for sub in view.subviews {
            parts.append(describe(view: sub, depth: depth + 1, includeLabels: includeLabels))
        }
        return parts.joined(separator: "\n")
    }
    #endif
}


    /// Produces a SHA256 hash of the snapshot for compact regression checks.
    @MainActor
    static func hash<V: View>(_ view: V, size: CGSize = CGSize(width: 900, height: 620)) -> String {
        let text = snapshot(view, size: size)
        return sha256(text)
    }

    // MARK: - Private helpers

    private static func sha256(_ text: String) -> String {
        let data = Data(text.utf8)
        #if canImport(CryptoKit)
        let digest = SHA256.hash(data: data)
        return digest.compactMap { String(format: "%02x", $0) }.joined()
        #else
        // Minimal inline SHA256 to avoid external deps (fallback):
        // For environments without CryptoKit, return a simple checksum placeholder
        // Note: Tests should not rely solely on the hash in that case
        return String(data.count, radix: 16)
        #endif
    }

    #if os(iOS)
    private static func describe(view: UIView, depth: Int = 0) -> String {
        let indent = String(repeating: "  ", count: depth)
        let cls = String(describing: type(of: view))
        let id = view.accessibilityIdentifier
        let label = view.accessibilityLabel
        var line = "\(indent)\(cls)"
        if let id = id, !id.isEmpty { line += " id=\(id)" }
        if let label = label, !label.isEmpty { line += " label=\(label)" }
        var parts = [line]
        for sub in view.subviews {
            parts.append(describe(view: sub, depth: depth + 1))
        }
        return parts.joined(separator: "\n")
    }
    #elseif os(macOS)
    private static func getAXIdentifier(_ any: AnyObject) -> String? {
        if let view = any as? NSView {
            if let raw = view.identifier?.rawValue, !raw.isEmpty { return raw }
        }
        if let id = any.value(forKey: "accessibilityIdentifier") as? String, !id.isEmpty { return id }
        if let id = any.value(forKey: "AXIdentifier") as? String, !id.isEmpty { return id }
        return nil
    }

    private static func getAXLabel(_ any: AnyObject) -> String? {
        if let label = any.value(forKey: "accessibilityLabel") as? String, !label.isEmpty { return label }
        if let title = any.value(forKey: "accessibilityTitle") as? String, !title.isEmpty { return title }
        if let desc = any.value(forKey: "AXDescription") as? String, !desc.isEmpty { return desc }
        return nil
    }

    private static func describe(view: NSView, depth: Int = 0) -> String {
        let indent = String(repeating: "  ", count: depth)
        let cls = String(describing: type(of: view))
        // Try multiple strategies to extract identifiers/labels for SwiftUI-hosted views
        let id = getAXIdentifier(view as AnyObject) ?? ""
        let label = getAXLabel(view as AnyObject) ?? ""
        var line = "\(indent)\(cls)"
        if !id.isEmpty { line += " id=\(id)" }
        if !label.isEmpty { line += " label=\(label)" }
        var parts = [line]
        // Include direct accessibility children (SwiftUI often exposes elements here)
        if let axChildren = (view as AnyObject).value(forKey: "accessibilityChildren") as? [AnyObject] {
            for child in axChildren {
                let childId = getAXIdentifier(child) ?? ""
                let childLabel = getAXLabel(child) ?? ""
                if !childId.isEmpty || !childLabel.isEmpty {
                    var axLine = "\(indent)  AXElement"
                    if !childId.isEmpty { axLine += " id=\(childId)" }
                    if !childLabel.isEmpty { axLine += " label=\(childLabel)" }
                    parts.append(axLine)
                }
            }
        }
        // Recurse into subviews
        for sub in view.subviews {
            parts.append(describe(view: sub, depth: depth + 1))
        }
        return parts.joined(separator: "\n")
    }
    #endif
}
