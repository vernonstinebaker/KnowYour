import Foundation

#if os(iOS)
import UIKit
public typealias PlatformImage = UIImage
#elseif os(macOS)
import AppKit
public typealias PlatformImage = NSImage
#endif

/// Protocol for abstracting profile image selection across platforms
@MainActor
public protocol ProfileImageSelecting: AnyObject {
    /// Present image selection interface and return selected image data
    func selectImage() async throws -> Data?
    
    /// Whether camera capture is available on this platform
    var supportsCameraCapture: Bool { get }
    
    /// Present camera capture interface (if supported)
    func captureImage() async throws -> Data?
}

/// Errors that can occur during image selection
public enum ProfileImageSelectionError: Error, LocalizedError {
    case cancelled
    case unsupportedOperation
    case invalidImageData
    case accessDenied
    case unknownError(underlying: Error)
    
    public var errorDescription: String? {
        switch self {
        case .cancelled:
            return "Image selection was cancelled"
        case .unsupportedOperation:
            return "This operation is not supported on this platform"
        case .invalidImageData:
            return "The selected image could not be processed"
        case .accessDenied:
            return "Access to photos was denied"
        case .unknownError(let error):
            return "An unexpected error occurred: \(error.localizedDescription)"
        }
    }
}

/// Result of image selection operations
public struct ImageSelectionResult {
    public let imageData: Data
    public let platformImage: PlatformImage
    
    public init(imageData: Data, platformImage: PlatformImage) {
        self.imageData = imageData
        self.platformImage = platformImage
    }
}

/// Utility functions for image processing
public enum ImageProcessing {
    /// Convert platform image to optimized JPEG data
    public static func imageToJPEGData(_ image: PlatformImage, compressionQuality: CGFloat = 0.8) -> Data? {
        #if os(iOS)
        return image.jpegData(compressionQuality: compressionQuality)
        #elseif os(macOS)
        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData) else { return nil }
        return bitmap.representation(using: .jpeg, properties: [.compressionFactor: compressionQuality])
        #endif
    }
    
    /// Create platform image from data
    public static func imageFromData(_ data: Data) -> PlatformImage? {
        #if os(iOS)
        return UIImage(data: data)
        #elseif os(macOS)
        return NSImage(data: data)
        #endif
    }
    
    /// Resize image to maximum dimensions while preserving aspect ratio
    public static func resizeImage(_ image: PlatformImage, maxSize: CGFloat) -> PlatformImage? {
        let size = image.size
        let aspectRatio = size.width / size.height
        
        var newSize: CGSize
        if size.width > size.height {
            newSize = CGSize(width: maxSize, height: maxSize / aspectRatio)
        } else {
            newSize = CGSize(width: maxSize * aspectRatio, height: maxSize)
        }
        
        // Only resize if actually larger
        if size.width <= newSize.width && size.height <= newSize.height {
            return image
        }
        
        #if os(iOS)
        UIGraphicsBeginImageContextWithOptions(newSize, false, 0.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resizedImage
        #elseif os(macOS)
        let resizedImage = NSImage(size: newSize)
        resizedImage.lockFocus()
        image.draw(in: CGRect(origin: .zero, size: newSize))
        resizedImage.unlockFocus()
        return resizedImage
        #endif
    }
}