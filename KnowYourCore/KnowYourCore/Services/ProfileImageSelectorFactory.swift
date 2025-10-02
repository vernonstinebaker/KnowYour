import Foundation
import SwiftUI

/// Mock selector for testing or when no platform-specific implementation is available
@MainActor
public final class MockProfileImageSelector: ProfileImageSelecting {
    public var supportsCameraCapture: Bool = false
    public var mockImageData: Data?
    
    public init() {}
    
    public func selectImage() async throws -> Data? {
        return mockImageData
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