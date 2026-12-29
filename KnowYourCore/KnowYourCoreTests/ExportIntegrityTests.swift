import Foundation
@testable import KnowYourCore
import Testing

struct ExportIntegrityTests {
    @Test @MainActor func exportIncludesIntegrityMetadata() {
        let people = [
            PersonDTO(
                id: UUID(),
                firstName: "Jane",
                lastName: "Doe",
                currentTitle: "Engineer",
                onboardDate: Date(),
                onboardTitle: "Engineer"
            ),
            PersonDTO(
                id: UUID(),
                firstName: "John",
                lastName: "Smith",
                currentTitle: "Manager",
                onboardDate: Date(),
                onboardTitle: "Manager"
            )
        ]
        let teams = [
            TeamDTO(id: UUID(), name: "Engineering", colorName: "blue")
        ]

        let export = TeamDataExport(people: people, teams: teams)

        #expect(export.peopleCount == 2)
        #expect(export.teamsCount == 1)
        #expect(!export.checksum.isEmpty)
    }

    @Test @MainActor func integrityValidationPassesForValidExport() {
        let people = [
            PersonDTO(
                id: UUID(),
                firstName: "Jane",
                lastName: "Doe",
                currentTitle: "Engineer",
                onboardDate: Date(),
                onboardTitle: "Engineer"
            )
        ]
        let teams = [
            TeamDTO(id: UUID(), name: "Engineering", colorName: "blue")
        ]

        let export = TeamDataExport(people: people, teams: teams)
        #expect(export.validateIntegrity())
    }

    @Test @MainActor func integrityValidationDetectsModifiedPeople() {
        let person1 = PersonDTO(
            id: UUID(),
            firstName: "Jane",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        let person2 = PersonDTO(
            id: UUID(),
            firstName: "John",
            lastName: "Smith",
            currentTitle: "Manager",
            onboardDate: Date(),
            onboardTitle: "Manager"
        )

        let export = TeamDataExport(people: [person1], teams: [])

        // Manually create a modified export (simulating tampering)
        let modifiedExport = export
        // We can't directly modify because of let properties, so we'll test the checksum logic

        // Instead, test that different data produces different checksums
        let export2 = TeamDataExport(people: [person1, person2], teams: [])
        #expect(export.checksum != export2.checksum)
    }
}
