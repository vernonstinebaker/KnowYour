import Foundation
@testable import KnowYourCore

/// Shared lightweight factories for the UITests target.
/// Keep signatures minimal and stable for smoke-level instantiation.
enum PersonFactory {
    static func make(
        first: String = "Test",
        last: String = "User",
        title: String = "Engineer",
        onboard: Date = Date(timeIntervalSince1970: 0),
        imageData: Data? = nil
    ) -> Person {
        Person(
            firstName: first,
            lastName: last,
            currentTitle: title,
            onboardDate: onboard,
            onboardTitle: title,
            profileImageData: imageData
        )
    }
}

enum TeamFactory {
    static func make(
        name: String = "Team",
        color: TeamColor = .blue,
        members: [UUID] = []
    ) -> Team {
        let team = Team(name: name, color: color)
        for id in members { team.addMember(id) }
        return team
    }
}
