import Testing
import Foundation
import SwiftUI
@testable import KnowYourCore

struct ProfileImageSelectorTests {
    
    // MARK: - ProfileImageSelectionError Tests
    
    @Test func testProfileImageSelectionErrorLocalizedDescriptions() async throws {
        // Test cancelled error
        let cancelledError = ProfileImageSelectionError.cancelled
        #expect(cancelledError.errorDescription == "Image selection was cancelled")
        
        // Test unsupported operation error
        let unsupportedError = ProfileImageSelectionError.unsupportedOperation
        #expect(unsupportedError.errorDescription == "This operation is not supported on this platform")
        
        // Test invalid image data error
        let invalidDataError = ProfileImageSelectionError.invalidImageData
        #expect(invalidDataError.errorDescription == "The selected image could not be processed")
        
        // Test access denied error
        let accessDeniedError = ProfileImageSelectionError.accessDenied
        #expect(accessDeniedError.errorDescription == "Access to photos was denied")
        
        // Test unknown error
        let underlyingError = NSError(domain: "TestDomain", code: 123, userInfo: [NSLocalizedDescriptionKey: "Test error"])
        let unknownError = ProfileImageSelectionError.unknownError(underlying: underlyingError)
        #expect(unknownError.errorDescription == "An unexpected error occurred: Test error")
    }
    
    // MARK: - ImageSelectionResult Tests
    
    @Test func testImageSelectionResultInitialization() async throws {
        // Create test data
        let testData = Data([1, 2, 3, 4, 5])
        
        #if os(iOS)
        let testImage = PlatformImage(systemName: "person.fill")!
        #elseif os(macOS)
        let testImage = PlatformImage(systemSymbolName: "person.fill", accessibilityDescription: nil)!
        #endif
        
        let result = ImageSelectionResult(imageData: testData, platformImage: testImage)
        
        #expect(result.imageData == testData)
        #expect(result.platformImage.size.width > 0) // Basic validation that image exists
    }
    
    // MARK: - ImageProcessing Tests
    
    @Test func testImageProcessingJPEGConversion() async throws {
        #if os(iOS)
        let testImage = UIImage(systemName: "person.fill")!
        #elseif os(macOS)
        let testImage = NSImage(systemSymbolName: "person.fill", accessibilityDescription: nil)!
        #endif
        
        let jpegData = ImageProcessing.imageToJPEGData(testImage, compressionQuality: 0.8)
        #expect(jpegData != nil)
        #expect(!jpegData!.isEmpty)
        
        // Verify we can recreate the image from the data
        let recreatedImage = ImageProcessing.imageFromData(jpegData!)
        #expect(recreatedImage != nil)
    }
    
    @Test func testImageProcessingImageFromData() async throws {
        #if os(iOS)
        let originalImage = PlatformImage(systemName: "person.fill")!
        let imageData = originalImage.pngData()!
        #elseif os(macOS)
        let originalImage = PlatformImage(systemSymbolName: "person.fill", accessibilityDescription: nil)!
        let imageData = originalImage.tiffRepresentation!
        #endif
        
        let recreatedImage = ImageProcessing.imageFromData(imageData)
        #expect(recreatedImage != nil)
        #expect(recreatedImage!.size.width > 0)
    }
    
    @Test func testImageProcessingResizeImage() async throws {
        #if os(iOS)
        let originalImage = PlatformImage(systemName: "person.fill")!
        #elseif os(macOS)
        let originalImage = PlatformImage(systemSymbolName: "person.fill", accessibilityDescription: nil)!
        #endif
        
        let maxSize: CGFloat = 50.0
        let resizedImage = ImageProcessing.resizeImage(originalImage, maxSize: maxSize)
        
        #expect(resizedImage != nil)
        
        // Verify the resized image is within bounds
        let size = resizedImage!.size
        #expect(size.width <= maxSize || size.height <= maxSize)
        
        // If the original was smaller, it should not have been resized
        let originalSize = originalImage.size
        if originalSize.width <= maxSize && originalSize.height <= maxSize {
            #expect(size == originalSize)
        }
    }
    
    @Test func testImageProcessingResizeImageNoChangeNeeded() async throws {
        #if os(iOS)
        let smallImage = PlatformImage(systemName: "person.fill")!
        #elseif os(macOS)
        let smallImage = PlatformImage(systemSymbolName: "person.fill", accessibilityDescription: nil)!
        #endif
        
        // Use a very large max size so no resizing occurs
        let maxSize: CGFloat = 1000.0
        let resizedImage = ImageProcessing.resizeImage(smallImage, maxSize: maxSize)
        
        #expect(resizedImage != nil)
        // Should return the original image if no resizing needed
        #expect(resizedImage!.size == smallImage.size)
    }
    
    // MARK: - MockProfileImageSelector Tests
    
    @Test @MainActor func testMockProfileImageSelectorDefaultBehavior() async throws {
        let selector = MockProfileImageSelector()
        
        // Test default properties
        #expect(!selector.supportsCameraCapture)
        #expect(selector.mockImageData == nil)
        
        // Test selectImage returns mock data
        let result = try await selector.selectImage()
        #expect(result == nil)
        
        // Test captureImage throws unsupported operation
        do {
            _ = try await selector.captureImage()
            Issue.record("Expected unsupported operation error")
        } catch ProfileImageSelectionError.unsupportedOperation {
            // Expected
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }
    
    @Test @MainActor func testMockProfileImageSelectorWithMockData() async throws {
        let selector = MockProfileImageSelector()
        let testData = Data([1, 2, 3, 4, 5])
        selector.mockImageData = testData
        
        // Test selectImage returns configured mock data
        let result = try await selector.selectImage()
        #expect(result == testData)
    }
    
    @Test @MainActor func testMockProfileImageSelectorCameraSupport() async throws {
        let selector = MockProfileImageSelector()
        selector.supportsCameraCapture = true
        
        #expect(selector.supportsCameraCapture)
        
        // Even with camera support enabled, captureImage still throws unsupported
        // because this is a mock implementation
        do {
            _ = try await selector.captureImage()
            Issue.record("Expected unsupported operation error")
        } catch ProfileImageSelectionError.unsupportedOperation {
            // Expected
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }
    
    // MARK: - Environment Key Tests
    
    @Test @MainActor func testProfileImageSelectorEnvironmentKey() async throws {
        let key = ProfileImageSelectorKey.self
        let defaultValue = key.defaultValue
        
        // Default value should be a MockProfileImageSelector
        #expect(defaultValue is MockProfileImageSelector)
        #expect(!defaultValue.supportsCameraCapture)
    }
    
    @Test @MainActor func testEnvironmentValuesExtension() async throws {
        // Test that we can get and set the environment value
        var environment = EnvironmentValues()
        
        // Default should be MockProfileImageSelector
        let defaultSelector = environment.profileImageSelector
        #expect(defaultSelector is MockProfileImageSelector)
        
        // Create a custom selector
        let customSelector = MockProfileImageSelector()
        customSelector.supportsCameraCapture = true
        
        // Set custom selector
        environment.profileImageSelector = customSelector
        
        // Verify it's set
        let retrievedSelector = environment.profileImageSelector
        #expect(retrievedSelector.supportsCameraCapture)
    }
}