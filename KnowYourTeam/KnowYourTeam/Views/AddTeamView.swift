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
                    VStack(spacing: DesignTokens.Spacing.m) {
                        // First row: Blue, Green, Orange, Red, Purple
                        HStack(spacing: DesignTokens.Spacing.s) {
                            ForEach([TeamColor.blue, TeamColor.green, TeamColor.orange, TeamColor.red, TeamColor.purple], id: \.self) { color in
                                ColorSelectionView(
                                    color: color,
                                    isSelected: selectedColor == color
                                ) {
                                    selectedColor = color
                                }
                            }
                            Spacer() // Ensures even spacing
                        }
                        
                        // Second row: Yellow, Pink, Indigo, Teal, Mint
                        HStack(spacing: DesignTokens.Spacing.s) {
                            ForEach([TeamColor.yellow, TeamColor.pink, TeamColor.indigo, TeamColor.teal, TeamColor.mint], id: \.self) { color in
                                ColorSelectionView(
                                    color: color,
                                    isSelected: selectedColor == color
                                ) {
                                    selectedColor = color
                                }
                            }
                            Spacer() // Ensures even spacing
                        }
                    }
                    .padding(.vertical, DesignTokens.Spacing.xs)
                }
            }
            .padding(DesignTokens.Spacing.xxl)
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
                        .frame(width: 30, height: 30)
                    
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(DesignTokens.Typography.scaledSystem(size: 12, weight: .bold, for: dynamicTypeSize))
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