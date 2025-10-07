import SwiftUI
import KnowYourCore



/// A card view displaying a team member's photo, name, and title
struct PersonCard: View {
    let person: Person
    let isSelected: Bool
     let onTap: () -> Void
     
     @Environment(\.accessibilityReduceMotion) private var reduceMotion
     @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    #if os(macOS)
    @State private var isHovered = false
    #endif
    
    #if os(iOS)
    // Adaptive sizing based on device - larger for iPad
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    private var cardWidth: CGFloat {
        // Use size class to detect iPad-sized screens
        return horizontalSizeClass == .regular ? 160 : 110
    }
    private var cardHeight: CGFloat {
        return horizontalSizeClass == .regular ? 200 : 145
    }
    #else
    // Even larger cards for macOS with better proportions
    private let cardWidth: CGFloat = 180
    private let cardHeight: CGFloat = 220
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
                        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
                } else {
                    // Default placeholder with enhanced macOS design
                    RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                        .cardMaterial()
                        .frame(width: cardWidth, height: cardHeight)
                        .overlay(
                            Image(systemName: "person.fill")
                                #if os(iOS)
                                 .font(DesignTokens.Typography.scaledSystem(size: 40, weight: .regular, for: dynamicTypeSize))
                                #else
                                 .font(DesignTokens.Typography.scaledSystem(size: 50, weight: .regular, for: dynamicTypeSize))
                                #endif
                                .foregroundColor(.secondary)
                        )
                }
                
                // Gradient overlay for text readability
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.black.opacity(0),
                                Color.black.opacity(DesignTokens.Opacity.cardTextOverlay)
                            ]),
                            startPoint: .center,
                            endPoint: .bottom
                        )
                    )
                
                // Name and title overlay
                VStack {
                    Spacer()
                    VStack(spacing: DesignTokens.Spacing.xs) {
                        Text("\(person.firstName) \(person.lastName)")
                             .font(DesignTokens.Typography.subheadline.weight(.semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        
                        Text(person.currentTitle)
                             .font(DesignTokens.Typography.caption)
                            .foregroundColor(.white.opacity(DesignTokens.Opacity.secondaryText))
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.9)
                    }
                    .padding(.horizontal, DesignTokens.Spacing.m)
                    .padding(.bottom, DesignTokens.Spacing.l)
                }
                
                // Selection indicator overlay
                if isSelected {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                 .font(DesignTokens.Typography.scaledSystem(size: 20, weight: .regular, for: dynamicTypeSize))
                                .foregroundColor(.green)
                                .background(Color.white, in: Circle())
                                .padding(.trailing, 6)
                                .padding(.top, 6)
                        }
                        Spacer()
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
            #if os(iOS)
            // Apple Photos-level iOS shadows
            .shadow(
                color: DesignTokens.Shadows.cardSecondary.color,
                radius: DesignTokens.Shadows.cardSecondary.radius,
                x: DesignTokens.Shadows.cardSecondary.x,
                y: DesignTokens.Shadows.cardSecondary.y
            )
            .shadow(
                color: DesignTokens.Shadows.card.color,
                radius: DesignTokens.Shadows.card.radius,
                x: DesignTokens.Shadows.card.x,
                y: DesignTokens.Shadows.card.y
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                    .stroke(DesignTokens.Gradients.cardStroke, lineWidth: 0.5)
            )
            #else
            // Apple Photos-level macOS shadows and borders
            .shadow(
                color: .cyan.opacity(isHovered ? DesignTokens.Opacity.hoverShadowCyan : DesignTokens.Opacity.hoverShadowCyanInactive),
                radius: isHovered ? 16 : 6,
                x: 0,
                y: isHovered ? 8 : 2
            )
            .shadow(
                color: .black.opacity(isHovered ? DesignTokens.Opacity.hoverShadowBlack : DesignTokens.Opacity.hoverShadowBlackInactive),
                radius: isHovered ? 12 : 8,
                x: 0,
                y: isHovered ? 6 : 4
            )
            .shadow(
                color: DesignTokens.Shadows.card.color,
                radius: 3,
                x: 0,
                y: 1
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                    .stroke(isHovered ? DesignTokens.Gradients.cardStrokeHover : DesignTokens.Gradients.cardStroke, lineWidth: isHovered ? 1.2 : 0.8)
            )
            .scaleEffect(isHovered ? 1.02 : 1.0)
            .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.75), value: isHovered)
            .onHover { hovering in
                isHovered = hovering
            }
            #endif
        }
        .frame(width: cardWidth, height: cardHeight)
        .buttonStyle(PersonCardButtonStyle())
        .accessibilityLabel("\(person.firstName) \(person.lastName)")
        .accessibilityValue(person.currentTitle)
        .accessibilityHint("Double tap to view profile details")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("person.card.\(person.id)")
    }
}

// MARK: - Button Style
struct PersonCardButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            #if os(iOS)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: configuration.isPressed)
            #else
            // Enhanced macOS button style with subtle press animation
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: configuration.isPressed)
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