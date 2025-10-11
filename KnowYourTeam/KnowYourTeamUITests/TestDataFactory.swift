import Foundation
@testable import KnowYourCore

@MainActor
enum TestDataFactory {
    static func createSampleExport() async throws -> TeamDataExport {
        let people = [
            Person(firstName: "Alice", lastName: "Smith", currentTitle: "Engineer", onboardDate: Date(), onboardTitle: "Engineer"),
            Person(firstName: "Bob", lastName: "Jones", currentTitle: "Designer", onboardDate: Date(), onboardTitle: "Designer"),
            Person(firstName: "Carol", lastName: "Wilson", currentTitle: "Manager", onboardDate: Date(), onboardTitle: "Manager"),
            Person(firstName: "David", lastName: "Brown", currentTitle: "Developer", onboardDate: Date(), onboardTitle: "Developer"),
            Person(firstName: "Eve", lastName: "Davis", currentTitle: "Analyst", onboardDate: Date(), onboardTitle: "Analyst")
        ]
        
        let team = Team(name: "Test Team", color: .blue)
        
        let personDTOs = people.map { PersonDTO(model: $0) }
        let teamDTO = TeamDTO(model: team, memberIds: people.map { $0.id })
        
        return TeamDataExport(people: personDTOs, teams: [teamDTO])
    }
}
