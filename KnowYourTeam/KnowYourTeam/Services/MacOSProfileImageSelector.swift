#if os(macOS)
import SwiftUI
import AppKit
import UniformTypeIdentifiers
import KnowYourCore

/// macOS implementation of ProfileImageSelecting using NSOpenPanel
@MainActor
public final class MacOSProfileImageSelector: ProfileImageSelecting {
    
    public init() {}
    
    public var supportsCameraCapture: Bool {
        false // macOS doesn't typically have built-in cameras we can access via standard APIs
    }
    
    public func selectImage() async throws -> Data? {
        return try await withCheckedThrowingContinuation { continuation in
            let panel = NSOpenPanel()
            
            // Configure panel for image selection
            panel.allowsMultipleSelection = false
            panel.canChooseDirectories = false
            panel.canCreateDirectories = false
            panel.canChooseFiles = true
            panel.allowedContentTypes = [
                .image,
                .jpeg,
                .png,
                .heic,
                .tiff,
                .gif,
                .bmp
            ]
            panel.title = "Select Profile Image"
            panel.prompt = "Choose"
            
            // Present the panel
            panel.begin { response in
                switch response {
                case .OK:
                    guard let url = panel.url else {
                        continuation.resume(returning: nil)
                        return
                    }
                    
                    do {
                        let data = try Data(contentsOf: url)
                        
                        // Validate it's actually image data by trying to create NSImage
                        guard NSImage(data: data) != nil else {
                            continuation.resume(throwing: ProfileImageSelectionError.invalidImageData)
                            return
                        }
                        
                        // Optionally resize large images to reasonable size
                        if let image = NSImage(data: data),
                           let resizedImage = ImageProcessing.resizeImage(image, maxSize: 1024),
                           let optimizedData = ImageProcessing.imageToJPEGData(resizedImage, compressionQuality: 0.8) {
                            continuation.resume(returning: optimizedData)
                        } else {
                            continuation.resume(returning: data)
                        }
                        
                    } catch {
                        continuation.resume(throwing: ProfileImageSelectionError.unknownError(underlying: error))
                    }
                    
                case .cancel:
                    continuation.resume(returning: nil)
                    
                default:
                    continuation.resume(returning: nil)
                }
            }
        }
    }
    
    public func captureImage() async throws -> Data? {
        throw ProfileImageSelectionError.unsupportedOperation
    }
}

/// SwiftUI view for macOS image selection button
public struct MacOSImagePickerButton: View {
    private let title: String
    private let action: () -> Void
    
    public init(title: String = "Choose Image...", action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }
    
    public var body: some View {
        Button(title) {
            action()
        }
        .buttonStyle(.bordered)
    }
}

#endif