import SwiftUI
import SwiftData
import KnowYourCore

/// Section for managing teams including deletion
struct TeamManagementSection: View {
    @EnvironmentObject private var teamService: TeamService
    @State private var teamToDelete: Team?
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        Group {
            if teamService.teams.isEmpty {
                Text("No teams created yet")
                    .foregroundColor(.secondary)
            } else {
                ForEach(teamService.teams) { team in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(team.name)
                            if let description = team.teamDescription, !description.isEmpty {
                                Text(description)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                        }
                        Spacer()
                        Button(role: .destructive) {
                            teamToDelete = team
                            showingDeleteConfirmation = true
                        } label: {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Delete team \(team.name)")
                    }
                }
            }
        }
        .confirmationDialog(
            "Delete Team",
            isPresented: $showingDeleteConfirmation,
            presenting: teamToDelete
        ) { team in
            Button("Delete \(team.name)", role: .destructive) {
                teamService.deleteTeam(id: team.id)
                teamToDelete = nil
            }
            Button("Cancel", role: .cancel) {
                teamToDelete = nil
            }
        } message: { team in
            Text("Are you sure you want to delete the team ‘\(team.name)’? This action cannot be undone.")
        }
    }
}

#Preview {
    let schema = Schema([
        Team.self
    ] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    return Form { TeamManagementSection().environmentObject(teamService) }
}

                    }
                    Spacer()
                    Button(role: .destructive) {
                        teamToDelete = team
                        showingDeleteConfirmation = true
                    } label: {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel("Delete team \(team.name)")
                }
            }
        }
        .confirmationDialog(
            "Delete Team",
            isPresented: $showingDeleteConfirmation,
            presenting: teamToDelete
        ) { team in
            Button("Delete \(team.name)", role: .destructive) {
                teamService.deleteTeam(id: team.id)
                teamToDelete = nil
            }
            Button("Cancel", role: .cancel) {
                teamToDelete = nil
            }
        } message: { team in
            Text("Are you sure you want to delete the team ‘\(team.name)’? This action cannot be undone.")
        }
    }
}

#Preview {
    let schema = Schema([
        Team.self
    ] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    return Form { TeamManagementSection().environmentObject(teamService) }
}
