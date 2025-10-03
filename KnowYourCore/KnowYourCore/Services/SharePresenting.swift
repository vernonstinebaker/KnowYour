import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// Protocol for platform-agnostic share presentation
public protocol SharePresenting {
    /// Presents a share sheet for the given content
    func presentShareSheet(for content: ShareContent) async
    
    /// Presents a file save dialog for the given content
    func presentSaveDialog(for content: ShareContent) async -> URL?
    
    /// Copies the content to the clipboard
    func copyToClipboard(_ content: ShareContent)
}

/// Default implementation that provides platform-specific behavior
public struct DefaultSharePresenter: SharePresenting {
    public init() {}
    
    public func presentShareSheet(for content: ShareContent) async {
        #if os(iOS)
        await presentIOSShareSheet(for: content)
        #else
        await presentMacShareSheet(for: content)
        #endif
    }
    
    public func presentSaveDialog(for content: ShareContent) async -> URL? {
        #if os(iOS)
        return await presentIOSSaveDialog(for: content)
        #else
        return await presentMacSaveDialog(for: content)
        #endif
    }
    
    public func copyToClipboard(_ content: ShareContent) {
        #if os(iOS)
        copyToIOSClipboard(content)
        #else
        copyToMacClipboard(content)
        #endif
    }
}

// MARK: - Platform-specific implementations

#if os(iOS)
import UIKit

private extension DefaultSharePresenter {
    func presentIOSShareSheet(for content: ShareContent) async {
        await MainActor.run {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let rootViewController = windowScene.windows.first?.rootViewController else {
                return
            }
            
            let activityItems: [Any]
            if let fileURL = content.fileURL {
                activityItems = [fileURL]
            } else {
                activityItems = [content.jsonData]
            }
            
            let activityVC = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
            rootViewController.present(activityVC, animated: true)
        }
    }
    
    func presentIOSSaveDialog(for content: ShareContent) async -> URL? {
        // iOS uses document picker which requires UI presentation
        // This would need to be implemented with a callback-based approach
        // For now, return nil and handle in UI layer
        return nil
    }
    
    func copyToIOSClipboard(_ content: ShareContent) {
        if let jsonString = String(data: content.jsonData, encoding: .utf8) {
            UIPasteboard.general.string = jsonString
        }
    }
}

#else
import AppKit

private extension DefaultSharePresenter {
    func presentMacShareSheet(for content: ShareContent) async {
        await MainActor.run {
            guard let window = NSApplication.shared.keyWindow else { return }
            
            let picker = NSSharingServicePicker(items: [content.jsonData])
            picker.show(relativeTo: .zero, of: window.contentView!, preferredEdge: .minY)
        }
    }
    
    func presentMacSaveDialog(for content: ShareContent) async -> URL? {
        await MainActor.run {
            let savePanel = NSSavePanel()
            savePanel.allowedContentTypes = [.json]
            savePanel.nameFieldStringValue = content.fileName
            
            if savePanel.runModal() == .OK {
                return savePanel.url
            }
            return nil
        }
    }
    
    func copyToMacClipboard(_ content: ShareContent) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(String(data: content.jsonData, encoding: .utf8) ?? "", forType: .string)
    }
}
#endif