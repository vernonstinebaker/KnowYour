import SwiftUI
import KnowYourCore

// Temporary simplified Person model for demo


/// A card view displaying a team member's photo, name, and title
struct PersonCard: View {
    let person: Person
    let isSelected: Bool
    let onTap: () -> Void
    
    private let cardWidth: CGFloat = 110
    private let cardHeight: CGFloat = 140
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Profile image or placeholder
                if let profileImage = person.profileImage {
                    profileImage
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: cardWidth, height: cardHeight)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    // Default placeholder
                    RoundedRectangle(cornerRadius: 12)
                        #if os(iOS)
                        .fill(Color(.systemGray5))
                        #else
                        .fill(Color(nsColor: .systemGray))
                        #endif
                        .frame(width: cardWidth, height: cardHeight)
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
                
                // Selection indicator overlay
                if isSelected {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.green)
                                .background(Color.white, in: Circle())
                                .padding(.trailing, 6)
                                .padding(.top, 6)
                        }
                        Spacer()
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.white.opacity(0.2), lineWidth: 0.5)
            )
        }
        .frame(width: cardWidth, height: cardHeight)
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
    
    return PersonCard(person: samplePerson, isSelected: false) {
        print("Person card tapped")
    }
    .padding()
}