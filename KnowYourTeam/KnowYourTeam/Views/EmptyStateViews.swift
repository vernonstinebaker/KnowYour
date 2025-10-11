import SwiftUI
import KnowYourCore

// MARK: - Empty State Views

struct CombinedNoTeamsAndMembersEmptyState: View {
    @Binding var showingAddPerson: Bool
    @Binding var showingAddTeam: Bool
    let searchText: String
    
    var body: some View {
        CombinedEmptyStateComponent(
            showingAddPerson: $showingAddPerson,
            showingAddTeam: $showingAddTeam,
            searchText: searchText
        )
    }
}

struct NoTeamMembersEmptyState: View {
    @Binding var showingAddPerson: Bool
    let searchText: String
    
    var body: some View {
        VStack {
            EmptyStateComponent(configuration: .noMembers(
                searchText: searchText,
                onAddPerson: { showingAddPerson = true }
            ))
            .padding()
            
            Spacer()
        }
    }
}