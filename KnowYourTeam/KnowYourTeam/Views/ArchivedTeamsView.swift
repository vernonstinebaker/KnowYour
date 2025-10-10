import SwiftUI
import SwiftData
import KnowYourCore

/// View for restoring archived (soft deleted) teams
struct ArchivedTeamsView: View {
    @EnvironmentObject private var teamService: TeamService
    @Environment(\.dismiss) private var dismiss
    
    // Accessibility and layout environments
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var archivedTeams: [Team] = []
    @State private var isLoading = true
    @State private var selectedTeam: Team?
    @State private var showingRestoreAlert = false
    @State private var showingPermanentDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if isLoading {
                    ProgressView("Loading archived teams...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if archivedTeams.isEmpty {
                    emptyArchivedTeamsView
                } else {
                    archivedTeamsListView
                }
            }
            .navigationTitle("Archived Teams")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                loadArchivedTeams()
            }
            .alert("Restore Team", isPresented: $showingRestoreAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Restore") {
                    if let team = selectedTeam {
                        restoreTeam(team)
                    }
                }
            } message: {
                Text("Are you sure you want to restore this team? It will become active again and you can add members back to it.")
            }
            .alert("Permanently Delete Team", isPresented: $showingPermanentDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete Forever", role: .destructive) {
                    if let team = selectedTeam {
                        permanentlyDeleteTeam(team)
                    }
                }
            } message: {
                Text("Are you sure you want to permanently delete this team? This action cannot be undone and all team history will be lost.")
            }
        }
        .accessibilityIdentifier("archived.teams.root")
    }
    
    // MARK: - Empty State
    
    private var emptyArchivedTeamsView: some View {
        VStack(spacing: DesignTokens.Spacing.l) {
            Image(systemName: "archivebox")
                .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, for: dynamicTypeSize))
                .foregroundColor(.secondary)
            
            Text("No Archived Teams")
                .font(DesignTokens.Typography.title2)
                .fontWeight(.semibold)
            
            Text("When you archive teams, they'll appear here where you can restore or permanently delete them.")
                .font(DesignTokens.Typography.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityIdentifier("archived.teams.empty.state")
    }
    
    // MARK: - Teams List
    
    private var archivedTeamsListView: some View {
        List {
            ForEach(archivedTeams) { team in
                ArchivedTeamRowView(
                    team: team,
                    onRestore: { restoreTeamAction(team) },
                    onPermanentDelete: { permanentDeleteTeamAction(team) }
                )
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .padding(.vertical, DesignTokens.Spacing.xs)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
    
    // MARK: - Actions
    
    private func loadArchivedTeams() {
        isLoading = true
        archivedTeams = teamService.getArchivedTeams()
        isLoading = false
    }
    
    private func restoreTeamAction(_ team: Team) {
        selectedTeam = team
        showingRestoreAlert = true
    }
    
    private func permanentDeleteTeamAction(_ team: Team) {
        selectedTeam = team
        showingPermanentDeleteAlert = true
    }
    
    private func restoreTeam(_ team: Team) {
        // Use TeamService method to restore the team
        teamService.restoreTeam(id: team.id)
        
        // Remove from our local array
        archivedTeams.removeAll { $0.id == team.id }
    }
    
    private func permanentlyDeleteTeam(_ team: Team) {
        // Use the hard delete method from TeamService
        teamService.deleteTeam(id: team.id)
        
        // Remove from our local array
        archivedTeams.removeAll { $0.id == team.id }
    }
}

// MARK: - Archived Team Row Component

private struct ArchivedTeamRowView: View {
    let team: Team
    let onRestore: () -> Void
    let onPermanentDelete: () -> Void
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        VStack(spacing: DesignTokens.Spacing.m) {
            // Team info
            HStack(spacing: DesignTokens.Spacing.m) {
                TeamAvatarView(team: team, size: 44, font: DesignTokens.Typography.subheadline)
                
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    HStack {
                        Text(team.name)
                            .font(DesignTokens.Typography.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text("ARCHIVED")
                            .font(DesignTokens.Typography.caption2)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, DesignTokens.Spacing.s)
                            .padding(.vertical, DesignTokens.Spacing.xs)
                            .background(Color.secondary.opacity(0.1))
                            .clipShape(Capsule())
                    }
                    
                    if let description = team.teamDescription, !description.isEmpty {
                        Text(description)
                            .font(DesignTokens.Typography.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    if let deletedDate = team.deletedDate {
                        Text("Archived \(deletedDate, style: .relative)")
                            .font(DesignTokens.Typography.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            // Action buttons
            HStack(spacing: DesignTokens.Spacing.m) {
                Button("Restore") {
                    onRestore()
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("archived.team.restore.\(team.id)")
                
                Spacer()
                
                Button("Delete Forever") {
                    onPermanentDelete()
                }
                .buttonStyle(.bordered)
                .foregroundColor(.red)
                .accessibilityIdentifier("archived.team.delete.\(team.id)")
            }
        }
        .padding(DesignTokens.Spacing.m)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(DesignTokens.Opacity.shadowBase), radius: 2, x: 0, y: 1)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("archived.team.row.\(team.id)")
    }
}

#Preview {
    let schema = Schema([Person.self, Team.self, AppSettings.self, Relationship.self, Interest.self, EmploymentCompany.self, EmploymentRole.self] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let teamService = TeamService(container: container)
    
    // Create sample archived team
    let archivedTeam = Team(name: "Old Marketing Team", color: .orange)
    archivedTeam.isDeleted = true
    archivedTeam.deletedDate = Date().addingTimeInterval(-86400 * 7) // 7 days ago
    archivedTeam.teamDescription = "Previous marketing team that was restructured"
    container.mainContext.insert(archivedTeam)
    
    return ArchivedTeamsView()
        .environmentObject(teamService)
        .modelContainer(container)
}