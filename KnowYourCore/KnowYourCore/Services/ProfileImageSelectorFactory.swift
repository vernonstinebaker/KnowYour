import Foundation
import SwiftUI

/// Mock selector for testing or when no platform-specific implementation is available
@MainActor
public final class MockProfileImageSelector: ProfileImageSelecting {
    public var supportsCameraCapture: Bool = false
    public var mockImageData: Data?

    public static let sharedDefault = MockProfileImageSelector()

    public init() {}

    public func selectImage() async throws -> Data? {
        mockImageData
    }

    public func captureImage() async throws -> Data? {
        throw ProfileImageSelectionError.unsupportedOperation
    }
}

public extension EnvironmentValues {
    @Entry var profileImageSelector: ProfileImageSelecting = MockProfileImageSelector.sharedDefault
}

/// Factory and configuration utilities for resolving the appropriate ProfileImageSelecting implementation.
public enum ProfileImageSelectorFactory {
    /// Returns the default profile image selector for the current platform.
    /// Callers can override via the `profileImageSelector` environment value.
    public static func makeDefaultSelector() -> ProfileImageSelecting {
        MockProfileImageSelector()
    }
}
