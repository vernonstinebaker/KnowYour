import SwiftUI
import KnowYourCore



/// A card view displaying a team member's photo, name, and title
struct PersonCard: View {
    let person: Person
    let isSelected: Bool
    let onTap: () -> Void
    
    #if os(macOS)
    @State private var isHovered = false
    #endif
    
    #if os(iOS)
    private let cardWidth: CGFloat = 110
    private let cardHeight: CGFloat = 140
    #else
    // Larger cards for macOS mouse interaction
    private let cardWidth: CGFloat = 140
    private let cardHeight: CGFloat = 180
    #endif
    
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
                    // Default placeholder with enhanced macOS design
                    RoundedRectangle(cornerRadius: 12)
                        #if os(iOS)
                        .fill(Color(.systemGray5))
                        #else
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(NSColor.controlBackgroundColor),
                                    Color(NSColor.controlBackgroundColor).opacity(0.8)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        #endif
                        .frame(width: cardWidth, height: cardHeight)
                        .overlay(
                            Image(systemName: "person.fill")
                                #if os(iOS)
                                .font(.system(size: 40))
                                #else
                                .font(.system(size: 50))
                                #endif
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
            #if os(iOS)
            .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.white.opacity(0.2), lineWidth: 0.5)
            )
            #else
            // Enhanced macOS shadow and border with hover effects
            .shadow(
                color: .black.opacity(isHovered ? 0.25 : 0.15),
                radius: isHovered ? 16 : 12,
                x: 0,
                y: isHovered ? 8 : 6
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        Color.white.opacity(isHovered ? 0.4 : 0.2),
                        lineWidth: isHovered ? 1 : 0.5
                    )
            )
            .scaleEffect(isHovered ? 1.02 : 1.0)
            .animation(.easeOut(duration: 0.2), value: isHovered)
            .onHover { hovering in
                isHovered = hovering
            }
            #endif
        }
        .frame(width: cardWidth, height: cardHeight)
        .buttonStyle(PersonCardButtonStyle())
    }
}

// MARK: - Button Style
struct PersonCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            #if os(iOS)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
            #else
            // Enhanced macOS button style with subtle press animation
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
            #endif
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