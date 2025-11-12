import Foundation
import SwiftUI

/// Mock selector for testing or when no platform-specific implementation is available
@MainActor
public final class MockProfileImageSelector: ProfileImageSelecting {
    public var supportsCameraCapture: Bool = false
    public var mockImageData: Data?
    
    public init() {}
    
    public func selectImage() async throws -> Data? {
        mockImageData
    }
    
    public func captureImage() async throws -> Data? {
        throw ProfileImageSelectionError.unsupportedOperation
    }
}

/// Environment key for dependency injection of ProfileImageSelecting
public struct ProfileImageSelectorKey: EnvironmentKey {
    public static let defaultValue: ProfileImageSelecting = MockProfileImageSelector()
}

public extension EnvironmentValues {
    var profileImageSelector: ProfileImageSelecting {
        get { self[ProfileImageSelectorKey.self] }
        set { self[ProfileImageSelectorKey.self] = newValue }
    }
}

/// Factory and configuration utilities for resolving the appropriate ProfileImageSelecting implementation.
public enum ProfileImageSelectorFactory {
    /// Returns the default profile image selector for the current platform.
    /// Callers can override via the `profileImageSelector` environment value.
    public static func makeDefaultSelector() -> ProfileImageSelecting {
        MockProfileImageSelector()
    }
}
