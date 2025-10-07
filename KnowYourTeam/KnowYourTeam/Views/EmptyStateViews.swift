import SwiftUI
import KnowYourCore

// MARK: - Empty State Views

struct CombinedNoTeamsAndMembersEmptyState: View {
    @Binding var showingAddPerson: Bool
     @Binding var showingAddTeam: Bool
     let searchText: String
     @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        VStack(spacing: DesignTokens.Spacing.xxxl) {
             // No Team Members Section
             VStack(spacing: DesignTokens.Spacing.l) {
                 Image(systemName: "person.fill")
                     .font(DesignTokens.Typography.scaledSystem(size: 60, weight: .regular, for: dynamicTypeSize))
                     .foregroundColor(.secondary)
                    .accessibilityHidden(true)
                 VStack(spacing: DesignTokens.Spacing.s) {
                     Text("No Team Members")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text(searchText.isEmpty ? "Add your first team member to get started" : "No members match your search")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                if searchText.isEmpty {
                    Button("Add Team Member") { showingAddPerson = true }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("empty.state.add.member.button")
                }
            }
            .padding(.horizontal)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("empty.state.no.members")

             // No Teams Section
             VStack(spacing: DesignTokens.Spacing.l) {
                 Image(systemName: "person.3.fill")
                     .font(DesignTokens.Typography.scaledSystem(size: 60, weight: .regular, for: dynamicTypeSize))
                     .foregroundColor(.secondary)
                    .accessibilityHidden(true)
                 VStack(spacing: DesignTokens.Spacing.s) {
                     Text("No Teams")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text("Create your first team to organize your team members")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                Button("Add Team") { showingAddTeam = true }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("empty.state.add.team.button")
            }
            .padding(.horizontal)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("empty.state.no.teams")
            Spacer()
        }
        .padding(.top, DesignTokens.Spacing.profileTopPadding)
    }
}

struct NoTeamMembersEmptyState: View {
     @Binding var showingAddPerson: Bool
     let searchText: String
     @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
     var body: some View {
         VStack(spacing: DesignTokens.Spacing.l) {
             Image(systemName: "person.fill")
                 .font(DesignTokens.Typography.scaledSystem(size: 60, weight: .regular, for: dynamicTypeSize))
                 .foregroundColor(.secondary)
                .accessibilityHidden(true)
            
             VStack(spacing: DesignTokens.Spacing.s) {
                 Text("No Team Members")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text(searchText.isEmpty ? "Add your first team member to get started" : "No members match your search")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if searchText.isEmpty {
                Button("Add Team Member") {
                    showingAddPerson = true
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("empty.state.add.member.button")
            }
        }
        .padding()
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("empty.state.no.members")
        Spacer()
    }
}