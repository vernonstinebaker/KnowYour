import Foundation
@testable import KnowYourCore

/// Lightweight factory utilities for constructing valid Person instances with minimal boilerplate.
/// Intentionally avoids randomness in default values (except IDs) to keep tests deterministic.
enum PersonFactory {
    static func make(
        first: String = "Test",
        last: String = "User",
        title: String = "Engineer",
        onboard: Date = Date(timeIntervalSince1970: 0),
        preferred: String? = nil,
        teamId: UUID? = nil,
        imageData: Data? = nil
    ) -> Person {
        Person(
            firstName: first,
            lastName: last,
            currentTitle: title,
            onboardDate: onboard,
            onboardTitle: title,
            teamId: teamId,
            profileImageData: imageData
        )
    }
    
    static func many(count: Int, title: String = "Engineer") -> [Person] {
        (1...count).map { idx in
            make(first: "Person\(idx)", last: "Last\(idx)", title: title, onboard: Date(timeIntervalSince1970: TimeInterval(idx)))
        }
    }
}

// Backward-compatible helpers for legacy tests referencing PersonFactoryHelper
enum PersonFactoryHelper {
    static func createPerson(
        firstName: String = "Test",
        lastName: String = "User",
        title: String = "Engineer",
        onboard: Date = Date(timeIntervalSince1970: 0),
        preferred: String? = nil,
        teamId: UUID? = nil,
        imageData: Data? = nil
    ) -> Person {
        PersonFactory.make(
            first: firstName,
            last: lastName,
            title: title,
            onboard: onboard,
            preferred: preferred,
            teamId: teamId,
            imageData: imageData
        )
    }
}
