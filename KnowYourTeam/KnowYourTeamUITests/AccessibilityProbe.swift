import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Utilities for inspecting the accessibility tree of SwiftUI views during tests.
enum AccessibilityProbe {
    struct Element {
        let identifier: String?
        let label: String?
        let hint: String?
    }

    /// Collects all accessibility elements exposed by the provided SwiftUI view.
    /// - Parameters:
    ///   - view: The SwiftUI view under inspection.
    ///   - size: Layout size to render the view in for inspection.
    /// - Returns: Accessibility elements surfaced by the rendered hierarchy.
    @MainActor
    static func elements<V: View>(of view: V, size: CGSize = CGSize(width: 900, height: 620)) -> [Element] {
        #if os(iOS)
        let controller = UIHostingController(rootView: view)
        controller.view.frame = CGRect(origin: .zero, size: size)

        let window: UIWindow
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            window = UIWindow(windowScene: scene)
        } else {
            // Fallback for testing environments without active scenes
            if #available(iOS 26.0, *) {
                window = UIWindow()
                window.frame = CGRect(origin: .zero, size: size)
            } else {
                window = UIWindow(frame: CGRect(origin: .zero, size: size))
            }
        }
        window.frame = CGRect(origin: .zero, size: size)
        window.rootViewController = controller
        window.makeKeyAndVisible()

        controller.view.setNeedsLayout()
        controller.view.layoutIfNeeded()

        // Give SwiftUI & Accessibility a brief moment to populate elements.
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))

        let gathered = collect(from: controller.view)
        window.isHidden = true
        return gathered
        #elseif os(macOS)
        let hosting = NSHostingView(rootView: view)
        hosting.frame = CGRect(origin: .zero, size: size)
        hosting.layoutSubtreeIfNeeded()
        return collect(from: hosting)
        #else
        return []
        #endif
    }

    /// Convenience accessor for all non-empty accessibility identifiers.
    @MainActor
    static func identifiers<V: View>(of view: V, size: CGSize = CGSize(width: 900, height: 620)) -> Set<String> {
        Set(elements(of: view, size: size).compactMap { id in
            guard let value = id.identifier, !value.isEmpty else { return nil }
            return value
        })
    }

    /// Convenience accessor for all non-empty accessibility labels.
    @MainActor
    static func labels<V: View>(of view: V, size: CGSize = CGSize(width: 900, height: 620)) -> Set<String> {
        Set(elements(of: view, size: size).compactMap { element in
            guard let label = element.label, !label.isEmpty else { return nil }
            return label
        })
    }

    /// Convenience accessor for all non-empty accessibility hints.
    @MainActor
    static func hints<V: View>(of view: V, size: CGSize = CGSize(width: 900, height: 620)) -> Set<String> {
        Set(elements(of: view, size: size).compactMap { element in
            guard let hint = element.hint, !hint.isEmpty else { return nil }
            return hint
        })
    }

    #if os(iOS)
    private static func collect(from view: UIView) -> [Element] {
        var visited = Set<ObjectIdentifier>()
        visited.insert(ObjectIdentifier(view))
        return collect(object: view, visited: &visited)
    }

    private static func collect(object: NSObject, visited: inout Set<ObjectIdentifier>) -> [Element] {
        let identifier = (object as? UIAccessibilityIdentification)?.accessibilityIdentifier

        let label = object.accessibilityLabel
        let hint = object.accessibilityHint

        var elements: [Element] = []
        if object.isAccessibilityElement {
            elements.append(Element(identifier: identifier, label: label, hint: hint))
        }

        if let view = object as? UIView {
            for child in view.subviews {
                if visited.insert(ObjectIdentifier(child)).inserted {
                    elements.append(contentsOf: collect(object: child, visited: &visited))
                }
            }

            if let explicitChildren = view.accessibilityElements as? [NSObject] {
                for child in explicitChildren where visited.insert(ObjectIdentifier(child)).inserted {
                    elements.append(contentsOf: collect(object: child, visited: &visited))
                }
            }
        }

        if object.responds(to: NSSelectorFromString("accessibilityElementCount")) {
            let count = object.perform(NSSelectorFromString("accessibilityElementCount"))?.takeUnretainedValue() as? Int ?? 0
            if count > 0 {
                for index in 0..<count {
                    let selector = NSSelectorFromString("accessibilityElementAtIndex:")
                    if object.responds(to: selector),
                       let anyChild = object.perform(selector, with: index)?.takeUnretainedValue() as? NSObject {
                        if visited.insert(ObjectIdentifier(anyChild)).inserted {
                            elements.append(contentsOf: collect(object: anyChild, visited: &visited))
                        }
                    }
                }
            }
        }

        if elements.isEmpty && (identifier != nil || label != nil || hint != nil) {
            elements.append(Element(identifier: identifier, label: label, hint: hint))
        }

        return elements
    }
    #elseif os(macOS)
    private static func collect(from view: NSView) -> [Element] {
        var visited = Set<ObjectIdentifier>()
        visited.insert(ObjectIdentifier(view))
        return collect(object: view, visited: &visited)
    }

    private static func collect(object: NSObject, visited: inout Set<ObjectIdentifier>) -> [Element] {
        let identifier = getAXIdentifier(object)
        let label = getAXLabel(object)
        let hint = getAXHint(object)

        var elements: [Element] = []
        if identifier != nil || label != nil || hint != nil {
            elements.append(Element(identifier: identifier, label: label, hint: hint))
        }

        if let view = object as? NSView {
            for child in view.subviews {
                if visited.insert(ObjectIdentifier(child)).inserted {
                    elements.append(contentsOf: collect(object: child, visited: &visited))
                }
            }
        }

        if object.responds(to: NSSelectorFromString("accessibilityChildren")),
           let children = object.value(forKey: "accessibilityChildren") as? [AnyObject] {
            for child in children {
                guard let childObject = child as? NSObject else { continue }
                if visited.insert(ObjectIdentifier(childObject)).inserted {
                    elements.append(contentsOf: collect(object: childObject, visited: &visited))
                }
            }
        }

        return elements
    }

    private static func getAXIdentifier(_ obj: NSObject) -> String? {
        if let view = obj as? NSView, let raw = view.identifier?.rawValue, !raw.isEmpty {
            return raw
        }
        if obj.responds(to: NSSelectorFromString("accessibilityIdentifier")),
           let identifier = obj.value(forKey: "accessibilityIdentifier") as? String,
           !identifier.isEmpty {
            return identifier
        }
        if obj.responds(to: NSSelectorFromString("AXIdentifier")),
           let identifier = obj.value(forKey: "AXIdentifier") as? String,
           !identifier.isEmpty {
            return identifier
        }
        return nil
    }

    private static func getAXLabel(_ obj: NSObject) -> String? {
        if obj.responds(to: NSSelectorFromString("accessibilityLabel")),
           let label = obj.value(forKey: "accessibilityLabel") as? String,
           !label.isEmpty {
            return label
        }
        if obj.responds(to: NSSelectorFromString("accessibilityTitle")),
           let title = obj.value(forKey: "accessibilityTitle") as? String,
           !title.isEmpty {
            return title
        }
        if obj.responds(to: NSSelectorFromString("AXDescription")),
           let description = obj.value(forKey: "AXDescription") as? String,
           !description.isEmpty {
            return description
        }
        return nil
    }

    private static func getAXHint(_ obj: NSObject) -> String? {
        if obj.responds(to: NSSelectorFromString("accessibilityHint")),
           let hint = obj.value(forKey: "accessibilityHint") as? String,
           !hint.isEmpty {
            return hint
        }
        if obj.responds(to: NSSelectorFromString("accessibilityHelp")),
           let help = obj.value(forKey: "accessibilityHelp") as? String,
           !help.isEmpty {
            return help
        }
        if obj.responds(to: NSSelectorFromString("AXHelp")),
           let axHelp = obj.value(forKey: "AXHelp") as? String,
           !axHelp.isEmpty {
            return axHelp
        }
        return nil
    }
    #endif
}