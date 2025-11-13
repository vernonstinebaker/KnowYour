import SwiftUI
import KnowYourCore

// MARK: - Empty State Views

struct CombinedNoTeamsAndMembersEmptyState: View {
    let onAddPerson: () -> Void
    let onAddTeam: () -> Void
    let searchText: String

    var body: some View {
        CombinedEmptyStateComponent(
            onAddPerson: onAddPerson,
            onAddTeam: onAddTeam,
            searchText: searchText
        )
    }
}

struct NoTeamMembersEmptyState: View {
    let onAddPerson: () -> Void
    let searchText: String

    var body: some View {
        VStack {
            EmptyStateComponent(configuration: .noMembers(
                searchText: searchText,
                onAddPerson: onAddPerson
            ))
            .padding()

            Spacer()
        }
    }
}
