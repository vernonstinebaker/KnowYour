import SwiftUI
import KnowYourCore

// MARK: - DateFormatter Extension
extension DateFormatter {
    static let medium: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
}

/// Detail view showing expanded person information with 2/3 photo, 1/3 biographical info split
struct PersonDetailView: View {
    let person: Person
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var teamService: TeamService
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    // Top 2/3 - Photo and basic info
                    VStack(spacing: 20) {
                        // Profile image
                        if let profileImage = person.profileImage {
                            profileImage
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 200, height: 200)
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        #if os(iOS)
                                        .stroke(Color(.systemGray4), lineWidth: 2)
                                        #else
                                        .stroke(Color(nsColor: .systemGray), lineWidth: 2)
                                        #endif
                                )
                        } else {
                            ZStack {
                                Circle()
                                    #if os(iOS)
                                    .fill(Color(.systemGray5))
                                    #else
                                    .fill(Color(nsColor: .systemGray))
                                    #endif
                                    .frame(width: 200, height: 200)
                                
                                Image(systemName: "person.fill")
                                    .font(.system(size: 80))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        // Name and title
                        VStack(spacing: 8) {
                            Text(person.fullName)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)
                            
                            Text(person.currentTitle)
                                .font(.title3)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .frame(height: geometry.size.height * (2.0/3.0))
                    .frame(maxWidth: .infinity)
                    #if os(iOS)
                    .background(Color(.systemBackground))
                    #else
                    .background(Color(nsColor: .windowBackgroundColor))
                    #endif
                    
                    // Bottom 1/3 - Biographical information
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            BiographicalFieldView(
                                title: "Start Date", 
                                value: DateFormatter.medium.string(from: person.onboardDate)
                            )
                            
                            BiographicalFieldView(
                                title: "Years with Company", 
                                value: "\(person.yearsWithCompany) year\(person.yearsWithCompany == 1 ? "" : "s")"
                            )
                            
                            BiographicalFieldView(
                                title: "Starting Title", 
                                value: person.onboardTitle
                            )
                            
                            if let birthday = person.birthday {
                                BiographicalFieldView(
                                    title: "Birthday", 
                                    value: DateFormatter.medium.string(from: birthday)
                                )
                            }
                            
                            if let age = person.age {
                                BiographicalFieldView(
                                    title: "Age", 
                                    value: "\(age) years old"
                                )
                            }
                            
                            if !person.relationships.isEmpty {
                                BiographicalFieldView(
                                    title: "Relationships", 
                                    value: "\(person.relationships.count) relationship\(person.relationships.count == 1 ? "" : "s")"
                                )
                            }
                            
                            // Team memberships section
                            TeamMembershipsView(personId: person.id)
                        }
                        .padding()
                    }
                    .frame(height: geometry.size.height * (1.0/3.0))
                    #if os(iOS)
                    .background(Color(.secondarySystemBackground))
                    #else
                    .background(Color(nsColor: .textBackgroundColor))
                    #endif
                }
            }
            .navigationTitle("")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        // TODO: Show edit view
                    }
                }
            }
            #else
            .toolbar {
                ToolbarItem {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem {
                    Button("Edit") {
                        // TODO: Show edit view
                    }
                }
            }
            #endif
        }
        #if os(macOS)
        .frame(minWidth: 480, minHeight: 600)
        #endif
    }
}

/// View for displaying individual biographical fields
struct BiographicalFieldView: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(value)
                .font(.body)
                .foregroundColor(.primary)
        }
        .padding(.vertical, 4)
    }
}

/// View for displaying team memberships with swipe-to-delete functionality
struct TeamMembershipsView: View {
    let personId: UUID
    @EnvironmentObject var teamService: TeamService
    
    private var memberTeams: [Team] {
        teamService.teams(containing: personId)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Teams")
                .font(.headline)
                .foregroundColor(.primary)
            
            if memberTeams.isEmpty {
                Text("Not assigned to any teams")
                    .font(.body)
                    .foregroundColor(.secondary)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(memberTeams, id: \.id) { team in
                        HStack {
                            Circle()
                                .fill(team.color.color)
                                .frame(width: 8, height: 8)
                            
                            Text(team.name)
                                .font(.body)
                                .foregroundColor(.primary)
                            
                            Spacer()
                        }
                        .contentShape(Rectangle())
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button("Remove", role: .destructive) {
                                teamService.removePersonFromTeam(personId: personId, teamId: team.id)
                            }
                            .tint(.red)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview
#Preview {
    let samplePerson = Person(
        firstName: "Jane",
        lastName: "Smith",
        currentTitle: "Product Manager",
        onboardDate: Date(),
        onboardTitle: "Product Manager"
    )
    
    PersonDetailView(person: samplePerson)
}