import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Unified component for displaying person information in various layouts
public struct PersonRowComponent: View {
    public let person: Person
    public let style: Style
    public let isSelected: Bool
    public let showSelectionIndicator: Bool
    public let onTap: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    #if os(macOS)
    @State private var isHovered = false
    #endif

    public init(
        person: Person,
        style: Style,
        isSelected: Bool = false,
        showSelectionIndicator: Bool = false,
        onTap: @escaping () -> Void = {}
    ) {
        self.person = person
        self.style = style
        self.isSelected = isSelected
        self.showSelectionIndicator = showSelectionIndicator
        self.onTap = onTap
    }

    public var body: some View {
        Group {
            switch style.buttonStyleType {
            case .personCard:
                Button(action: onTap) {
                    content
                }
                .accessibilityLabel(accessibilityLabel)
                .accessibilityValue(accessibilityValue)
                .accessibilityHint(accessibilityHint)
                .accessibilityAddTraits(accessibilityTraits)
                .accessibilityIdentifier("person.row.\(person.id)")
                .accessibilityIdentifier("person.\(person.firstName).\(person.lastName)")
                .buttonStyle(PersonCardButtonStyle())
            case .plain:
                Button(action: onTap) {
                    content
                        .accessibilityLabel(accessibilityLabel)
                        .accessibilityValue(accessibilityValue)
                        .accessibilityHint(accessibilityHint)
                        .accessibilityAddTraits(accessibilityTraits)
                .accessibilityIdentifier("person.card.\(person.id)")
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch style {
        case .card:
            cardContent
        case .row:
            rowContent
        case .compact:
            compactContent
        }
    }

    // MARK: - Card Style (PersonCard replacement)
    private var cardContent: some View {
        ZStack {
            profileImageView
                .frame(width: style.cardSize.width, height: style.cardSize.height)
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))

            textOverlayGradient

            textContentView

            if showSelectionIndicator && isSelected {
                selectionIndicator
            }
        }
        .frame(width: style.cardSize.width, height: style.cardSize.height)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card))
        .cardShadows()
        .cardBorder()
        #if os(macOS)
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(
            reduceMotion ? nil : DesignTokens.Animation.springGentle,
            value: isHovered
        )
        .onHover { hovering in
            isHovered = hovering
        }
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                .stroke(isHovered ? DesignTokens.Gradients.cardStrokeHover : DesignTokens.Gradients.cardStroke, lineWidth: isHovered ? 1.2 : 0.8)
        )
        #endif
    }

    // MARK: - Row Style (TeamMemberRowView replacement)
    private var rowContent: some View {
        HStack(spacing: DesignTokens.Spacing.s) {
            profileImageView
                .frame(width: DesignTokens.IconSize.medium, height: DesignTokens.IconSize.medium)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.secondary.opacity(DesignTokens.Opacity.strokeSecondary), lineWidth: 1)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(person.fullName)
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(.primary)

                if !person.currentTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(person.currentTitle)
                        .font(DesignTokens.Typography.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            if showSelectionIndicator {
                selectionCheckbox
            }
        }
        .padding(.vertical, DesignTokens.Spacing.s)
        .padding(.horizontal, DesignTokens.Spacing.m)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                .fill(isSelected && showSelectionIndicator ? Color.accentColor.opacity(DesignTokens.Opacity.cardTextOverlay) : Color.clear)
        )
        .contentShape(Rectangle())
    }

    // MARK: - Compact Style (MenuBarContent replacement)
    private var compactContent: some View {
        HStack {
            profileImageView
                .frame(width: 20, height: 20)
                .clipShape(Circle())

            Text(person.displayName)
            Spacer()
            Text(person.currentTitle)
                .foregroundStyle(.secondary)
                .font(.caption2)
        }
    }

    // MARK: - Shared Components
    @ViewBuilder
    private var profileImageView: some View {
        if let profileImage = person.profileImage {
            profileImage
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else {
            placeholderView
        }
    }

    private var placeholderView: some View {
        Group {
            switch style {
            case .card:
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                    .background(Color.secondary)
                    .overlay(
                        Image.safeSystemName("person.fill")
                            .font(DesignTokens.Typography.scaledSystem(size: style.iconSize, weight: .regular, dynamicTypeSize: dynamicTypeSize))
                            .foregroundColor(.secondary)
                    )
            case .row, .compact:
                Image.safeSystemName("person.circle.fill")
                    .resizable()
            }
        }
    }

    private var textOverlayGradient: some View {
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
    }

    private var textContentView: some View {
        VStack {
            Spacer()
            VStack(spacing: DesignTokens.Spacing.xs) {
                Text(person.fullName)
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
    }

    private var selectionIndicator: some View {
        VStack {
            HStack {
                Spacer()
                Image.safeSystemName("checkmark.circle.fill")
                    .font(DesignTokens.Typography.scaledSystem(size: 20, weight: .regular, dynamicTypeSize: dynamicTypeSize))
                    .foregroundColor(.green)
                    .background(Color.white, in: Circle())
                    .padding(.trailing, 6)
                    .padding(.top, 6)
            }
            Spacer()
        }
    }

    private var selectionCheckbox: some View {
        Group {
            if isSelected {
                Image.safeSystemName("checkmark.circle.fill")
                    .foregroundColor(.accentColor)
            } else {
                Image.safeSystemName("circle")
                    .foregroundColor(.secondary)
            }
        }
        .font(DesignTokens.Typography.scaledSystem(size: DesignTokens.IconSize.small, weight: .regular, dynamicTypeSize: dynamicTypeSize))
        .transition(.scale.combined(with: .opacity))
    }

    // MARK: - Accessibility
    private var accessibilityLabel: String {
        "\(person.fullName)\(!person.currentTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? ", \(person.currentTitle)" : "")"
    }

    private var accessibilityValue: String {
        showSelectionIndicator ? (isSelected ? "Selected" : "Not selected") : ""
    }

    private var accessibilityHint: String {
        showSelectionIndicator ? "Double tap to toggle selection" : "Double tap to view details"
    }

    private var accessibilityTraits: AccessibilityTraits {
        showSelectionIndicator && isSelected ? .isSelected : []
    }
}

// MARK: - Style Definition
extension PersonRowComponent {
    public enum Style {
        case card(cardSize: CGSize? = nil)
        case row
        case compact

        var cardSize: CGSize {
            switch self {
            case .card(let size):
                return size ?? defaultCardSize
            case .row, .compact: return .zero
            }
        }

        private var defaultCardSize: CGSize {
            #if os(iOS)
            return CGSize(width: 110, height: 145) // iPhone default, will be overridden in TeamGridView for iPad
            #else
            return CGSize(width: 180, height: 220) // macOS
            #endif
        }

        var iconSize: CGFloat {
            switch self {
            case .card: return 40
            case .row, .compact: return DesignTokens.IconSize.medium
            }
        }

        var buttonStyleType: ButtonStyleType {
            switch self {
            case .card: return .personCard
            case .row: return .plain
            case .compact: return .plain
            }
        }

        enum ButtonStyleType {
            case personCard
            case plain
        }
    }
}

// MARK: - View Extensions
private extension View {
    @ViewBuilder
    func cardShadows() -> some View {
        #if os(iOS)
        self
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
        #else
        self
            .shadow(
                color: DesignTokens.Shadows.card.color,
                radius: 3,
                x: 0,
                y: 1
            )
        #endif
    }

    @ViewBuilder
    func cardBorder() -> some View {
        #if os(iOS)
        self
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                    .stroke(DesignTokens.Gradients.cardStroke, lineWidth: 0.5)
            )
        #else
        self
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                    .stroke(DesignTokens.Gradients.cardStroke, lineWidth: 0.8)
            )
        #endif
    }
}

// MARK: - Button Style
struct PersonCardButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            #if os(iOS)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(
                reduceMotion ? nil : DesignTokens.Animation.springStandard,
                value: configuration.isPressed
            )
            #else
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(
                reduceMotion ? nil : DesignTokens.Animation.springQuick,
                value: configuration.isPressed
            )
            #endif
    }
}
