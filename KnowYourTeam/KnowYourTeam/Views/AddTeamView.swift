import KnowYourCore
import SwiftUI

/// View for adding a new team
struct AddTeamView: View {
    let onSave: (Team) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var name = ""
    @State private var teamDescription = ""
    @State private var selectedColor: TeamColor = .blue

    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Team Information") {
                    TextField("Team Name", text: $name)
                        .textContentType(.organizationName)
                        .accessibilityIdentifier("add.team.name.field")

                    TextField("Description (Optional)", text: $teamDescription, axis: .vertical)
                        .lineLimit(3 ... 6)
                }

                Section("Team Color") {
                    TeamColorSelectionView(selectedColor: selectedColor) { color in
                        selectedColor = color
                    }
                }
            }
            .padding(DesignTokens.Spacing.xxl)
            .background(.ultraThinMaterial)
            .navigationTitle("Add Team")
            #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") {
                            dismiss()
                        }
                        .accessibilityIdentifier("add.team.cancel.button")
                    }

                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Save") {
                            saveTeam()
                        }
                        .disabled(!isFormValid)
                        .accessibilityIdentifier("add.team.save.button")
                    }
                }
            #else
                .toolbar {
                    ToolbarItem {
                        Button("Cancel") {
                            dismiss()
                        }
                        .accessibilityIdentifier("add.team.cancel.button")
                    }

                    ToolbarItem {
                        Button("Save") {
                            saveTeam()
                        }
                        .disabled(!isFormValid)
                        .accessibilityIdentifier("add.team.save.button")
                    }
                }
            #endif
        }
        #if os(macOS)
        .frame(minWidth: 450, minHeight: 350)
        #endif
    }

    private func saveTeam() {
        let team = Team(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            teamDescription: teamDescription.trimmingCharacters(in: .whitespacesAndNewlines)
                .isEmpty ? nil : teamDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            color: selectedColor
        )

        onSave(team)
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    AddTeamView { _ in
        // Team added successfully
    }
}
