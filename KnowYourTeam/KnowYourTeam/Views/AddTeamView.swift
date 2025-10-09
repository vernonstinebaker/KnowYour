import SwiftUI
import KnowYourCore

/// View for adding a new team
struct AddTeamView: View {
    let onSave: (Team) -> Void
    
    @Environment(\.dismiss) private var dismiss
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
                    
                    TextField("Description (Optional)", text: $teamDescription, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Team Color") {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(TeamColor.allCases, id: \.self) { color in
                            ColorSelectionView(
                                color: color,
                                isSelected: selectedColor == color
                            ) {
                                selectedColor = color
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.l)
            .navigationTitle("Add Team")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTeam()
                    }
                    .disabled(!isFormValid)
                }
            }
            #else
            .toolbar {
                ToolbarItem {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem {
                    Button("Save") {
                        saveTeam()
                    }
                    .disabled(!isFormValid)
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
            teamDescription: teamDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : teamDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            color: selectedColor
        )
        
        onSave(team)
        dismiss()
    }
}

// MARK: - Color Selection View
private struct ColorSelectionView: View {
    let color: TeamColor
    let isSelected: Bool
    let onTap: () -> Void
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(color.color)
                        .frame(width: 40, height: 40)
                    
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .bold, for: dynamicTypeSize))
                            .foregroundColor(.white)
                    }
                }
                
                Text(color.displayName)
                    .font(.caption2)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
#Preview {
    AddTeamView { team in
        // Team added successfully
    }
}