import SwiftUI
import KnowYourCore

struct AddToTeamSheet: View {
    let selectedPeople: [UUID]
    let teams: [Team]
    let onAssignToTeam: (UUID) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Unified liquid glass background for stylistic consistency
                LiquidGlassSheetBackground()
                    .transition(.opacity)
                
                List {
                    Section {
                        ForEach(teams) { team in
                            AssignTeamRowView(team: team) {
                                onAssignToTeam(team.id)
                                dismiss()
                            }
                        }
                    } header: {
                        Text("Select Team")
                    } footer: {
                        Text("Assign \(selectedPeople.count) selected people to a team.")
                    }
                    
                    if teams.isEmpty {
                        Section {
                            VStack(spacing: 12) {
                                Image(systemName: "person.3.sequence.fill")
                                    .font(.title2)
                                    .foregroundColor(.secondary)
                                Text("No Teams Available")
                                    .font(.headline)
                                Text("Create a team first to assign people to it.")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding()
                        }
                    }
                }
                #if os(iOS)
                .listStyle(.insetGrouped)
                #else
                .listStyle(.sidebar)
                #endif
                .scrollContentBackground(.hidden)
            }
            #if os(macOS)
            // Provide a predictable, scroll-friendly size on macOS
            .frame(minWidth: 420, idealWidth: 480, maxWidth: 520, minHeight: 380, idealHeight: 480, maxHeight: 640)
            #endif
            }
            .navigationTitle("Add to Team")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: {
                    #if os(iOS)
                    .navigationBarTrailing
                    #else
                    .primaryAction
                    #endif
                }()) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

private struct AssignTeamRowView: View {
    let team: Team
    let onAssign: () -> Void

    var body: some View {
        Button(action: onAssign) {
            HStack(spacing: 12) {
                Circle()
                    .fill(team.color.color.gradient)
                    .frame(width: 24, height: 24)
                    .overlay(
                        Text(String(team.name.prefix(1).uppercased()))
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(.white)
                    )
                VStack(alignment: .leading, spacing: 2) {
                    Text(team.name)
                        .font(.body)
                        .foregroundColor(.primary)
                    if let description = team.teamDescription, !description.isEmpty {
                        Text(description)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer()
                if team.memberIds.count > 0 {
                    Text("\(team.memberIds.count)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("\(team.memberIds.count) members")
                }
            }
            .contentShape(Rectangle())
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Assign to team: \(team.name). \(team.memberIds.count) members.")
    }
}

#Preview {
    let sampleTeams = [
        Team(name: "Engineering", color: .blue),
        Team(name: "Design", color: .purple),
        Team(name: "Marketing", color: .green)
    ]
    
    AddToTeamSheet(
        selectedPeople: [UUID(), UUID()],
        teams: sampleTeams,
        onAssignToTeam: { _ in }
    )
}