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
        teamService.assignMembersToTeam(personIds: Array(selectedPeople), teamId: teamId)
    }
    
    func deleteSelectedPeople(_ selectedPeople: Set<UUID>) async {
        logger.info("Deleting \(selectedPeople.count) selected people")
        
        let peopleToDelete = personService.people.filter { selectedPeople.contains($0.id) }
        
        for person in peopleToDelete {
            try? await personService.deletePerson(withId: person.id)
        }
    }
}

// MARK: - Selection Action Buttons

struct SelectionActionButtons: View {
    @Binding var selectedPeople: Set<UUID>
    @Binding var showingAddToTeamSheet: Bool
    @Binding var showingDeleteConfirmation: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            Button {
                showingAddToTeamSheet = true
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "person.3.sequence.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.accentColor)
                    Text("Add to Team")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(selectionButtonBackground)
            .overlay(selectionButtonOverlay(color: .white))
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            
            Button {
                showingDeleteConfirmation = true
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "trash")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.red)
                    Text("Delete")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.horizontal, 12)  
            .padding(.vertical, 8)
            .background(selectionButtonBackground)
            .overlay(selectionButtonOverlay(color: .red))
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
    }
    
    private var selectionButtonBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(.regularMaterial)
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.1),
                            Color.clear,
                            Color.black.opacity(0.05)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }
    
    private func selectionButtonOverlay(color: Color) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .stroke(color.opacity(0.25), lineWidth: 0.5)
    }
}