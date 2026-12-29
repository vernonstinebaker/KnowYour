import Foundation
@testable import KnowYourCore
import SwiftData
import Testing

@MainActor
struct DataExportServiceOptionsTests {
    @Test func teamScopeFiltersPeopleAndTeams() async throws {
        // Setup services: use SwiftData for both people and teams to maintain consistency
        let container = try await TestModelContainerFactory.make()
        let teamService = TeamService(container: container)
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let settingsService = await SettingsService(persistenceService: persistence)
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        // Create two people
        let alice = Person(
            firstName: "Alice",
            lastName: "Anderson",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        let bob = Person(
            firstName: "Bob",
            lastName: "Baker",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Designer"
        )
        try await personService.savePerson(alice)
        try await personService.savePerson(bob)

        // Create two teams
        let teamA = Team(name: "Alpha", teamDescription: "", color: .blue)
        let teamB = Team(name: "Beta", teamDescription: "", color: .green)
        try await teamService.saveTeam(teamA)
        try await teamService.saveTeam(teamB)

        // Add Alice to teamA, Bob to teamB
        try teamService.addPersonToTeam(personId: alice.id, teamId: teamA.id)
        try teamService.addPersonToTeam(personId: bob.id, teamId: teamB.id)

        // Build export scoped to teamA
        let options = DataExportService.ExportOptions(scope: .team(teamA.id))
        let export = try await exportService.buildExport(options: options)

        #expect(export.teams.count == 1)
        #expect(export.teams.first?.id == teamA.id)
        #expect(export.people.count == 1)
        #expect(export.people.first?.id == alice.id)

        // Integrity metadata should reflect filtered counts
        #expect(export.peopleCount == 1)
        #expect(export.teamsCount == 1)
        #expect(export.validateIntegrity())
    }

    @Test func allScopeIncludesAllPeopleAndTeams() async throws {
        let container = try await TestModelContainerFactory.make()
        let teamService = TeamService(container: container)
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let settingsService = await SettingsService(persistenceService: persistence)
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        let p1 = Person(firstName: "A", lastName: "A", currentTitle: "One", onboardDate: Date(), onboardTitle: "One")
        let p2 = Person(firstName: "B", lastName: "B", currentTitle: "Two", onboardDate: Date(), onboardTitle: "Two")
        try await personService.savePerson(p1)
        try await personService.savePerson(p2)

        let t1 = Team(name: "T1", teamDescription: "", color: .blue)
        try await teamService.saveTeam(t1)
        try teamService.addPersonToTeam(personId: p1.id, teamId: t1.id)
        try teamService.addPersonToTeam(personId: p2.id, teamId: t1.id)

        let export = try await exportService.buildExport(options: .init(scope: .all))
        #expect(export.people.count == 2)
        #expect(export.teams.count == 1)
        #expect(export.peopleCount == 2)
        #expect(export.teamsCount == 1)
        #expect(export.validateIntegrity())
    }

    @Test func includeSettingsFalseOmitsSettingsPreservesIntegrity() async throws {
        let container = try await TestModelContainerFactory.make()
        let teamService = TeamService(container: container)
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let settingsService = await SettingsService(persistenceService: persistence)
        let exportService = DataExportService(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        )

        let p = Person(firstName: "C", lastName: "D", currentTitle: "X", onboardDate: Date(), onboardTitle: "X")
        try await personService.savePerson(p)
        let t = Team(name: "Solo", teamDescription: "", color: .indigo)
        try await teamService.saveTeam(t)
        try teamService.addPersonToTeam(personId: p.id, teamId: t.id)

        let withSettings = try await exportService.buildExport(options: .init(scope: .all, includeSettings: true))
        let withoutSettings = try await exportService.buildExport(options: .init(scope: .all, includeSettings: false))

        #expect(withSettings.settings != nil)
        #expect(withoutSettings.settings == nil)
        // Integrity counts & checksum unaffected by settings presence
        #expect(withSettings.peopleCount == withoutSettings.peopleCount)
        #expect(withSettings.teamsCount == withoutSettings.teamsCount)
        #expect(withSettings.checksum == withoutSettings.checksum)
        #expect(withSettings.validateIntegrity() && withoutSettings.validateIntegrity())
    }
}
