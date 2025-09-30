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
                        // Left side - Photo and basic info (40% width)
                        VStack(spacing: 16) {
                            Spacer()
                            
                            // Profile image with enhanced design
                            if let profileImage = person.profileImage {
                                profileImage
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 180, height: 180)
                                    .clipShape(Circle())
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [
                                                        Color.white.opacity(0.3),
                                                        Color.cyan.opacity(0.2)
                                                    ]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 3
                                            )
                                    )
                                    .shadow(color: .cyan.opacity(0.2), radius: 20, x: 0, y: 8)
                                    .shadow(color: .black.opacity(0.3), radius: 16, x: 0, y: 4)
                            } else {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    Color(red: 0.15, green: 0.15, blue: 0.25),
                                                    Color(red: 0.12, green: 0.16, blue: 0.28),
                                                    Color(red: 0.08, green: 0.12, blue: 0.22)
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .overlay(
                                            Circle()
                                                .fill(
                                                    LinearGradient(
                                                        gradient: Gradient(colors: [
                                                            Color.white.opacity(0.1),
                                                            Color.clear,
                                                            Color.black.opacity(0.05)
                                                        ]),
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                )
                                        )
                                        .overlay(
                                            Circle()
                                                .stroke(
                                                    LinearGradient(
                                                        gradient: Gradient(colors: [
                                                            Color.white.opacity(0.3),
                                                            Color.cyan.opacity(0.2)
                                                        ]),
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    ),
                                                    lineWidth: 2
                                                )
                                        )
                                        .shadow(color: .cyan.opacity(0.15), radius: 20, x: 0, y: 8)
                                        .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 4)
                                        .frame(width: 180, height: 180)
                                    
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 90))
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            // Name and title with enhanced typography
                            VStack(spacing: 8) {
                                Text(person.fullName)
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.white,
                                                Color.white.opacity(0.9)
                                            ]),
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                
                                Text(person.currentTitle)
                                    .font(.title3)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            
                            Spacer()
                        }
                        .frame(width: geometry.size.width * 0.4)
                        .frame(maxHeight: .infinity)
                        .background(.clear)
                        
                        // Right side - Biographical information (60% width)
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
                        .frame(width: geometry.size.width * 0.6)
                        .frame(maxHeight: .infinity)
                        .background(
                            ZStack {
                                // Base material layer
                                Rectangle()
                                    .fill(.regularMaterial)
                                
                                // Subtle gradient overlay
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.white.opacity(0.05),
                                        Color.clear,
                                        Color.black.opacity(0.1)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                
                                // Left border highlight
                                HStack {
                                    Rectangle()
                                        .fill(Color.white.opacity(0.2))
                                        .frame(width: 0.5)
                                    Spacer()
                                }
                            }
                        )
                    }
                    #else
                    // iOS: Conditional layout based on screen size
                    Group {
                        if geometry.size.width > 768 {
                            // iPad landscape: Use sidebar layout
                            HStack(spacing: 0) {
                                // Left side - Photo and basic info (40% width)
                                VStack(spacing: 16) {
                                    Spacer()
                                    
                                    // Profile image with enhanced design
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
                                    
                                    Spacer()
                                }
                                .frame(width: geometry.size.width * 0.4)
                                .frame(maxHeight: .infinity)
                                .background(Color(.systemBackground))
                                
                                // Right side - Biographical information (60% width)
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
                                .frame(width: geometry.size.width * 0.6)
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
                ToolbarItem(placement: .primaryAction) {
                    HStack(spacing: 16) {
                        Button("Edit") {
                            // TODO: Show edit view
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                        
                        Button("Done") {
                            dismiss()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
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
                        HStack(spacing: 12) {
                            Circle()
                                .fill(team.color.color)
                                .frame(width: 10, height: 10)
                            
                            Text(team.name)
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.white)
                            
                            Spacer()
                        }
                        .contentShape(Rectangle())
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            ZStack {
                                // Base glass layer
                                Capsule()
                                    .fill(.regularMaterial)
                                
                                // Team color overlay
                                Capsule()
                                    .fill(team.color.color.opacity(0.8))
                                
                                // Glass effect overlay
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.white.opacity(0.2),
                                                Color.clear,
                                                Color.black.opacity(0.08)
                                            ]),
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                            }
                        )
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
                        )
                        .shadow(color: team.color.color.opacity(0.2), radius: 4, x: 0, y: 2)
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