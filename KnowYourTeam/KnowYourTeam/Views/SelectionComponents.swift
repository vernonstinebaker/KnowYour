import SwiftUI
import KnowYourCore
import os.log

// MARK: - Selection Management Component

struct SelectionManager {
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "SelectionManager")
    private let personService: PersonService
    private let teamService: TeamService

    init(personService: PersonService, teamService: TeamService) {
        self.personService = personService
        self.teamService = teamService
    }

    func assignSelectedPeopleToTeam(_ selectedPeople: Set<UUID>, teamId: UUID) async {
        logger.info("Assigning \(selectedPeople.count) people to team \(teamId)")
        do {
            try teamService.assignMembersToTeam(personIds: Array(selectedPeople), teamId: teamId)
        } catch {
            logger.error("Failed to assign people to team: \(error)")
            // TODO: Show user error feedback
        }
    }

    func deleteSelectedPeople(_ selectedPeople: Set<UUID>) async {
        logger.info("Deleting \(selectedPeople.count) selected people")

        let peopleToDelete = personService.people.filter { selectedPeople.contains($0.id) }

        for person in peopleToDelete {
            try? await personService.deletePerson(withId: person.id)
        }
    }
}
