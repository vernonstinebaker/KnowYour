import SwiftUI
import KnowYourCore

// Temporary simplified Person model for demo


/// A card view displaying a team member's photo, name, and title
struct PersonCard: View {
    let person: Person
    let onTap: () -> Void
    
    private let cardSize: CGFloat = 160
    private let imageSize: CGFloat = 120
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Profile image or placeholder
                if let profileImage = person.profileImage {
                    profileImage
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: cardSize, height: cardSize)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    // Default placeholder
                    RoundedRectangle(cornerRadius: 12)
                        #if os(iOS)
                        .fill(Color(.systemGray5))
                        #else
                        .fill(Color(nsColor: .systemGray))
                        #endif
                        .frame(width: cardSize, height: cardSize)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.secondary)
                        )
                }
                
                // Gradient overlay for text readability
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.black.opacity(0),
                                Color.black.opacity(0.7)
                            ]),
                            startPoint: .center,
                            endPoint: .bottom
                        )
                    )
                
                // Name and title overlay
                VStack {
                    Spacer()
                    VStack(spacing: 4) {
                        Text("\(person.firstName) \(person.lastName)")
                            .font(.system(.subheadline, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        
                        Text(person.currentTitle)
                            .font(.system(.caption))
                            .foregroundColor(.white.opacity(0.9))
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.9)
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 16)
                }
            }
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .frame(width: cardSize, height: cardSize)
        .buttonStyle(PersonCardButtonStyle())
    }
}

// MARK: - Button Style
struct PersonCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Preview
#Preview {
    let samplePerson = Person(
        firstName: "Sarah",
        lastName: "Chen",
        currentTitle: "Senior Software Engineer",
        onboardDate: Calendar.current.date(byAdding: .month, value: -8, to: Date()) ?? Date(),
        onboardTitle: "Software Engineer"
    )
    
    return PersonCard(person: samplePerson) {
        print("Person card tapped")
    }
    .padding()
}