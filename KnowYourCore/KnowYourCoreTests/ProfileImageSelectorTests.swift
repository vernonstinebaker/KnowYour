import Foundation
@testable import KnowYourCore
import SwiftUI
import Testing

struct ProfileImageSelectorTests {
    // MARK: - ProfileImageSelectionError Tests

    @Test func profileImageSelectionErrorLocalizedDescriptions() {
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
        let underlyingError = NSError(
            domain: "TestDomain",
            code: 123,
            userInfo: [NSLocalizedDescriptionKey: "Test error"]
        )
        let unknownError = ProfileImageSelectionError.unknownError(underlying: underlyingError)
        #expect(unknownError.errorDescription == "An unexpected error occurred: Test error")
    }

    // MARK: - ImageSelectionResult Tests

    @Test func imageSelectionResultInitialization() throws {
        // Create test data
        let testData = Data([1, 2, 3, 4, 5])

        #if os(iOS)
            let testImage = try #require(PlatformImage(systemName: "person.fill"))
        #elseif os(macOS)
            let testImage = try #require(PlatformImage(systemSymbolName: "person.fill", accessibilityDescription: nil))
        #endif

        let result = ImageSelectionResult(imageData: testData, platformImage: testImage)

        #expect(result.imageData == testData)
        #expect(result.platformImage.size.width > 0) // Basic validation that image exists
    }

    // MARK: - ImageProcessing Tests

    @Test func imageProcessingJPEGConversion() throws {
        #if os(iOS)
            let testImage = try #require(UIImage(systemName: "person.fill"))
        #elseif os(macOS)
            let testImage = try #require(NSImage(systemSymbolName: "person.fill", accessibilityDescription: nil))
        #endif

        let jpegData = ImageProcessing.imageToJPEGData(testImage, compressionQuality: 0.8)
        let nonNilJPEG = try #require(jpegData)
        #expect(!nonNilJPEG.isEmpty)

        // Verify we can recreate the image from the data
        let recreatedImage = ImageProcessing.imageFromData(nonNilJPEG)
        #expect(recreatedImage != nil)
    }

    @Test func imageProcessingImageFromData() throws {
        #if os(iOS)
            let originalImage = try #require(PlatformImage(systemName: "person.fill"))
            let imageData = try #require(originalImage.pngData())
        #elseif os(macOS)
            let originalImage = try #require(PlatformImage(
                systemSymbolName: "person.fill",
                accessibilityDescription: nil
            ))
            let imageData = try #require(originalImage.tiffRepresentation)
        #endif

        let recreatedImage = ImageProcessing.imageFromData(imageData)
        let nonNilImage = try #require(recreatedImage)
        #expect(nonNilImage.size.width > 0)
    }

    @Test func imageProcessingResizeImage() throws {
        #if os(iOS)
            let originalImage = try #require(PlatformImage(systemName: "person.fill"))
        #elseif os(macOS)
            let originalImage = try #require(PlatformImage(
                systemSymbolName: "person.fill",
                accessibilityDescription: nil
            ))
        #endif

        let maxSize: CGFloat = 50.0
        let resizedImage = try #require(ImageProcessing.resizeImage(originalImage, maxSize: maxSize))

        // Verify the resized image is within bounds
        let size = resizedImage.size
        #expect(size.width <= maxSize || size.height <= maxSize)

        // If the original was smaller, it should not have been resized
        let originalSize = originalImage.size
        if originalSize.width <= maxSize, originalSize.height <= maxSize {
            #expect(size == originalSize)
        }
    }

    @Test func imageProcessingResizeImageNoChangeNeeded() throws {
        #if os(iOS)
            let smallImage = try #require(PlatformImage(systemName: "person.fill"))
        #elseif os(macOS)
            let smallImage = try #require(PlatformImage(systemSymbolName: "person.fill", accessibilityDescription: nil))
        #endif

        // Use a very large max size so no resizing occurs
        let maxSize: CGFloat = 1000.0
        let resizedImage = try #require(ImageProcessing.resizeImage(smallImage, maxSize: maxSize))

        // Should return the original image if no resizing needed
        #expect(resizedImage.size == smallImage.size)
    }

    // MARK: - MockProfileImageSelector Tests

    @Test @MainActor func mockProfileImageSelectorDefaultBehavior() async throws {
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

    @Test @MainActor func mockProfileImageSelectorWithMockData() async throws {
        let selector = MockProfileImageSelector()
        let testData = Data([1, 2, 3, 4, 5])
        selector.mockImageData = testData

        // Test selectImage returns configured mock data
        let result = try await selector.selectImage()
        #expect(result == testData)
    }

    @Test @MainActor func mockProfileImageSelectorCameraSupport() async throws {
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

    @Test @MainActor func profileImageSelectorEnvironmentKey() {
        let defaultValue = EnvironmentValues().profileImageSelector
        let secondDefaultValue = EnvironmentValues().profileImageSelector

        // Default value should be a stable shared MockProfileImageSelector instance
        #expect(defaultValue is MockProfileImageSelector)
        #expect(!defaultValue.supportsCameraCapture)
        #expect(defaultValue === secondDefaultValue)
    }

    @Test @MainActor func environmentValuesExtension() {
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
