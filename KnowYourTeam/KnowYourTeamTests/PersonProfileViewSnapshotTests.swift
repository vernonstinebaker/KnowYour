import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct PersonProfileViewSnapshotTests {
    @Test @MainActor
    func testPersonProfileViewOverviewSnapshot() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Create a sample person with relationships, employment, interests, activity
        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Senior Developer",
            onboardDate: Date().addingTimeInterval(-365*24*3600), // 1 year ago
            onboardTitle: "Junior Developer"
        )
        person.birthday = Calendar.current.date(from: DateComponents(year: 1990, month: 1, day: 1))

        // Add relationships (name-based per current model)
        person.relationships.append(Relationship(
            type: .spouse,
            name: "Jane Doe",
            anniversary: Calendar.current.date(from: DateComponents(year: 2015, month: 6, day: 20))
        ))

        // Add employment
        let company = EmploymentCompany(companyName: "Tech Corp", startDate: Date().addingTimeInterval(-2*365*24*3600))
        company.endDate = Date().addingTimeInterval(-30*24*3600) // ended 30 days ago
        person.employmentHistory.append(company)
        let currentCompany = EmploymentCompany(companyName: "Innovate Inc", startDate: Date().addingTimeInterval(-30*24*3600), isCurrent: true)
        person.employmentHistory.append(currentCompany)

        // Add interests
        person.interests.append(Interest(name: "Swift Programming"))
        person.interests.append(Interest(name: "Hiking"))

        // Add activity
        person.activities.append(Activity(
            startDate: Date().addingTimeInterval(-7*24*3600),
            endDate: Date().addingTimeInterval(-6*24*3600),
            notes: "Team building event"
        ))

        try await personService.savePerson(person)

        let view = PersonProfileView(person: person)
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)

        // Compute snapshot hash for overview tab (default)
        let hash = SnapshotHelper.hash(view)
        #expect(!hash.isEmpty)

        // Also produce plain snapshot text for anchor checks
        let text = SnapshotHelper.snapshot(view)
        // Verify presence of key accessibility identifiers
        #expect(text.contains("profile.hero.name"))
        #expect(text.contains("profile.hero.title"))
        #expect(text.contains("profile.tab.overview"))
        #expect(text.contains("profile.edit.button"))
        #expect(text.contains("profile.image.display"))
    }

    @Test @MainActor
    func testPersonProfileViewRelationshipsTabSnapshot() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Create a sample person with relationships
        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Developer",
            onboardDate: Date().addingTimeInterval(-200*24*3600),
            onboardTitle: "Developer"
        )
        person.relationships.append(Relationship(type: .spouse, name: "Jane Doe"))
        try await personService.savePerson(person)

        let view = PersonProfileView(person: person)
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)

        // For relationships tab, we need to simulate tab selection
        // Since it's internal state, test the default overview and note that tab testing would require view inspection or state injection
        let hash = SnapshotHelper.hash(view)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(view)
        #expect(text.contains("profile.tab.relationships"))
    }

    @Test @MainActor
    func testPersonProfileViewEmploymentTabSnapshot() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Create a sample person with employment
        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Developer",
            onboardDate: Date().addingTimeInterval(-400*24*3600),
            onboardTitle: "Developer"
        )
        let company = EmploymentCompany(companyName: "Tech Corp", startDate: Date().addingTimeInterval(-365*24*3600))
        person.employmentHistory.append(company)
        try await personService.savePerson(person)

        let view = PersonProfileView(person: person)
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)

        let hash = SnapshotHelper.hash(view)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(view)
        #expect(text.contains("profile.tab.employment"))
    }

    @Test @MainActor
    func testPersonProfileViewActivityTabSnapshot() async throws {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)

        // Create a sample person with activity
        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Developer",
            onboardDate: Date().addingTimeInterval(-100*24*3600),
            onboardTitle: "Developer"
        )
        person.activities.append(Activity(
            startDate: Date().addingTimeInterval(-7*24*3600),
            notes: "Conference attendance"
        ))
        try await personService.savePerson(person)

        let view = PersonProfileView(person: person)
            .environmentObject(personService)
            .environmentObject(teamService)
            .environmentObject(settingsService)

        let hash = SnapshotHelper.hash(view)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(view)
        #expect(text.contains("profile.tab.activity"))
    }
}
