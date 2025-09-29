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
                // Liquid glass background
                Color.clear
                    .background(.ultraThinMaterial)
                    .ignoresSafeArea()
                
                List {
                Section {
                    ForEach(teams) { team in
                        Button {
                            onAssignToTeam(team.id)
                            dismiss()
                        } label: {
                            HStack {
                                Circle()
                                    .fill(team.color.color)
                                    .frame(width: 12, height: 12)
                                
                                Text(team.name)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                Text("\(team.memberIds.count) members")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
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
            .listStyle(.bordered)
            #endif
            .scrollContentBackground(.hidden)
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