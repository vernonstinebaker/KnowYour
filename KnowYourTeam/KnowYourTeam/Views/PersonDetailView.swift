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
    @EnvironmentObject private var personService: PersonService
    @State private var showingEdit = false
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    #if os(iOS)
                    // iOS Background
                    Color(.systemBackground)
                        .ignoresSafeArea()
                    #else
                    // Premium macOS background with Liquid Glass design
                    ZStack {
                        // Rich gradient foundation
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.05, green: 0.05, blue: 0.12),
                                Color(red: 0.08, green: 0.12, blue: 0.20),
                                Color(red: 0.12, green: 0.08, blue: 0.25),
                                Color(red: 0.06, green: 0.08, blue: 0.15)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .ignoresSafeArea()
                        
                        // Accent light overlay
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.blue.opacity(0.1),
                                Color.cyan.opacity(0.08),
                                Color.clear
                            ]),
                            center: .center,
                            startRadius: 100,
                            endRadius: 400
                        )
                        .ignoresSafeArea()
                        
                        // Glass material overlay
                        Rectangle()
                            .fill(.ultraThinMaterial.opacity(0.4))
                            .ignoresSafeArea()
                    }
                    #endif
                    
                    // Conditional layout: Sidebar for desktop/tablet, vertical for iPhone
                    #if os(macOS)
                    // macOS: Always use sidebar layout
                    HStack(spacing: 0) {
                        let sidebarWidth = max(220, geometry.size.width * 0.25)
                        // Left side - Photo and basic info (25% width, top-aligned)
                        VStack(alignment: .leading, spacing: 20) {
                            // Profile image (square, 150px) top-left
                            Group {
                                if let profileImage = person.profileImage {
                                    profileImage
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 150, height: 150)
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                .stroke(Color.white.opacity(0.25), lineWidth: 1)
                                        )
                                } else {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [
                                                        Color(red: 0.16, green: 0.17, blue: 0.22),
                                                        Color(red: 0.12, green: 0.14, blue: 0.20)
                                                    ]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
                                            )
                                            .frame(width: 150, height: 150)
                                        Image(systemName: "person.fill")
                                            .font(.system(size: 72))
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                            .accessibilityIdentifier("profile.image.display")
                            
                            // Name and title left-aligned
                            VStack(alignment: .leading, spacing: 6) {
                                Text(person.fullName)
                                    .font(.title.weight(.semibold))
                                if !person.currentTitle.isEmpty {
                                    Text(person.currentTitle)
                                        .font(.body)
                                        .foregroundColor(.secondary)
                                }
#if os(macOS)
                                Button {
                                    showingEdit = true
                                } label: {
                                    Text("Edit")
                                }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                                .accessibilityIdentifier("profile.edit.inline.button")
                                .padding(.top, 4)
#endif
                            }
                            Spacer()
                        }
                        .padding(.top, 24)
                        .padding(.horizontal, 20)
                        .frame(width: sidebarWidth, alignment: .topLeading)
                        .frame(maxHeight: .infinity, alignment: .topLeading)
                        .background(.clear)
                        
                        // Right side - Biographical information (remaining width)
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
                            .padding(.top, 32)
                            .padding(.horizontal, 32)
                            .padding(.bottom, 48)
                        }
                        .frame(width: geometry.size.width - sidebarWidth)
                        .frame(maxHeight: .infinity)
                        .background(
                            ZStack {
                                Rectangle().fill(.regularMaterial)
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.white.opacity(0.05),
                                        Color.clear,
                                        Color.black.opacity(0.1)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                HStack {
                                    Rectangle()
                                        .fill(Color.white.opacity(0.15))
                                        .frame(width: 0.5)
                                    Spacer()
                                }
                            }
                        )
                    }
                    #else
                    // iOS: Conditional layout based on screen size and device type
                    Group {
                        if UIDevice.current.userInterfaceIdiom == .pad || geometry.size.width > 768 {
                            // iPad landscape: Use sidebar layout
                            HStack(spacing: 0) {
                                let sidebarWidth = max(220, geometry.size.width * 0.25)
                                // Left side - Photo and basic info (25% width, top-aligned)
                                VStack(alignment: .leading, spacing: 20) {
                                    Group {
                                        if let profileImage = person.profileImage {
                                            profileImage
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                                .frame(width: 150, height: 150)
                                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                        .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                                                )
                                        } else {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                    .fill(Color(.systemGray5))
                                                    .frame(width: 150, height: 150)
                                                Image(systemName: "person.fill")
                                                    .font(.system(size: 72))
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                    }
                                    .accessibilityIdentifier("profile.image.display")
                                    
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(person.fullName)
                                            .font(.title.weight(.semibold))
                                        if !person.currentTitle.isEmpty {
                                            Text(person.currentTitle)
                                                .font(.body)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    Spacer()
                                }
                                .padding(.top, 24)
                                .padding(.horizontal, 20)
                                .frame(width: sidebarWidth, alignment: .topLeading)
                                .frame(maxHeight: .infinity, alignment: .topLeading)
                                .background(Color(.systemBackground))
                                
                                // Right side - Biographical information (remaining width)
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
                                    .padding(.top, 32)
                                    .padding(.horizontal, 32)
                                    .padding(.bottom, 48)
                                }
                                .frame(width: geometry.size.width - sidebarWidth)
                                .frame(maxHeight: .infinity)
                                .background(Color(.secondarySystemBackground))
                            }
                        } else {
                            // iPhone: Use vertical layout
                            VStack(spacing: 0) {
                                // Top 40% - Photo and basic info
                                VStack(spacing: 16) {
                                    // Profile image
                                    if let profileImage = person.profileImage {
                                        profileImage
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: 160, height: 160)
                                            .clipShape(Circle())
                                            .overlay(
                                                Circle()
                                                    .stroke(Color(.systemGray4), lineWidth: 2)
                                            )
                                    } else {
                                        ZStack {
                                            Circle()
                                                .fill(Color(.systemGray5))
                                                .frame(width: 160, height: 160)
                                            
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
                                .frame(height: geometry.size.height * 0.4)
                                .frame(maxWidth: .infinity)
                                .background(Color(.systemBackground))
                                
                                // Bottom 60% - Biographical information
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
                                .frame(height: geometry.size.height * 0.6)
                                .background(Color(.secondarySystemBackground))
                            }
                        }
                    }
                    #endif
                }
            }
            .navigationTitle("")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") { showingEdit = true }
                        .accessibilityIdentifier("profile.edit.button")
                }
            }
            .sheet(isPresented: $showingEdit) {
                EditPersonView(person: person)
                    .environmentObject(personService)
            }
            #else
            .toolbar {
                // Use separate toolbar items for macOS to avoid layout compression hiding Edit button
                ToolbarItem(placement: .navigation) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") { showingEdit = true }
                        .accessibilityIdentifier("profile.edit.button")
                }
            }
            .sheet(isPresented: $showingEdit) {
                EditPersonView(person: person)
                    .frame(minWidth: 820, minHeight: 640)
                    .environmentObject(personService)
            }
            #endif
        }
        #if os(macOS)
        .frame(minWidth: 520, minHeight: 640)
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
        #if os(macOS)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            ZStack {
                // Base material layer
                RoundedRectangle(cornerRadius: 8)
                    .fill(.regularMaterial.opacity(0.6))
                
                // Subtle gradient overlay
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.1),
                                Color.clear,
                                Color.black.opacity(0.05)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                
                // Border highlight
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
            }
        )
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        #endif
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
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(memberTeams, id: \.id) { team in
                        TeamPillView(team: team, isSelected: true) {
                            // Show confirmation alert or directly remove
                            teamService.removePersonFromTeam(personId: personId, teamId: team.id)
                        }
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