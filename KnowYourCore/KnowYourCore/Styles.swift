import SwiftUI

/// Centralized design tokens for Liquid Glass implementation.
/// Phase 2: Promoted to KnowYourCore for cross‑module reuse (Team + future Friends).
public enum DesignTokens {
    /// Opacity tokens centralizing translucency values across glass components.
    public enum Opacity {
        public static let toolbarUltraThin: Double =
            0.25 // Apple Photos-style translucent toolbar (increased for contrast)
        public static let backgroundUltraThin: Double = 0.05 // Main background elements
        // Thin material overlays used for small interactive surfaces (buttons, cards)
        public static let thinOverlay: Double = 0.12
        public static let thinOverlayProminent: Double = 0.15
        public static let interactiveRegularMin: Double = 0.4
        public static let interactiveRegularMax: Double = 0.6
        public static let windowRegular: Double = 0.6 // macOS window/background surfaces
        public static let pillUnselectedMaterial: Double = 0.55 // Matches pills and add button coherence
        public static let pillUnselectedTintIOS: Double = 0.26
        public static let pillUnselectedTintMac: Double = 0.42
        public static let pillSelectedBase: Double = 0.92
        public static let pillSelectedGlassOverlay: Double = 0.85
        public static let addButtonMaterial: Double = 0.6
        public static let addButtonGradientHighlight: Double = 0.3
        public static let addButtonGradientShadow: Double = 0.15
        // Aligned to design guideline cap (<= 0.30) per AGENTS.md
        public static let glassStroke: Double = 0.3
        public static let glassShadowBase: Double = 0.1
        // Accent color tint for subtle overlays
        public static let accentTint: Double = 0.03
        public static let accentTintProminent: Double = 0.8
        // Card text overlay opacity for readability over images
        public static let cardTextOverlay: Double = 0.7
        // Secondary text opacity for hierarchy
        public static let secondaryText: Double = 0.9
        // Hover effect opacities for interactive elements
        public static let hoverShadowCyan: Double = 0.15
        public static let hoverShadowCyanInactive: Double = 0.03
        public static let hoverShadowBlack: Double = 0.25
        public static let hoverShadowBlackInactive: Double = 0.15
        // Validation and error styling opacities
        public static let errorBorder: Double = 0.5
        public static let secondaryTextMuted: Double = 0.7
        public static let backgroundSubtle: Double = 0.1
        // Button interaction opacities
        public static let buttonPressed: Double = 0.9
        // Shadow opacities for different elevations
        public static let shadowSubtle: Double = 0.05
        public static let shadowBase: Double = 0.1
        public static let shadowStrong: Double = 0.3
        public static let gradientHighlightTop: Double = 0.25
        public static let gradientHighlightBottom: Double = 0.1
        public static let gradientShadow: Double = 0.04
        public static let colorTintSubtle: Double = 0.03
        public static let strokePrimary: Double = 0.18
        public static let strokeSecondary: Double = 0.15
        // Placeholder opacities
        public static let placeholderBackground: Double = 0.2
        // Divider opacities
        public static let divider: Double = 0.1
        // Glass effect opacities
        public static let glassHighlightTop: Double = 0.4
        public static let glassHighlightMid: Double = 0.2
        public static let glassShadow: Double = 0.1
        // Selection specific opacities (strokes must remain <= 0.30)
        public static let selectionStroke: Double = 0.28
        public static let selectionGlow: Double = 0.15
    }

    /// Layout spacing, sizing, and padding tokens ensuring consistency across devices.
    public enum Layout {
        public static let pillBarHeight: CGFloat = 60
        public static let gridSpacing: CGFloat = 14
        public static let horizontalPaddingIOS: CGFloat = 16
        public static let horizontalPaddingMac: CGFloat = 24
        public static let bottomPaddingIOS: CGFloat = 80
        public static let bottomPaddingMac: CGFloat = 100
        public static let pillHorizontalSpacing: CGFloat = 12
        public static let pillHorizontalPadding: CGFloat = 16
        public static let pillVerticalPadding: CGFloat = 6 // Adjusted to match current pill sizing
        /// Top inset for profile grid to clear pill bar overlay
        public static var gridTopInsetForPillBar: CGFloat { pillBarHeight * 0.7 }
    }

    /// Stroke opacity tokens (cap at 0.3 per design guidelines for subtle glass edges).
    public enum Stroke {
        public static let standardStrokeOpacity: Double = 0.3
        public static let maxStrokeOpacity: Double = 0.3
    }

    /// Shadow colors for elevation; keep subtle to preserve glass effect.
    public enum Shadows {
        public static let floatingButton = Color.black.opacity(0.1)
        public static let card = (color: Color.black.opacity(0.08), radius: CGFloat(8), x: CGFloat(0), y: CGFloat(4))
        public static let cardSecondary = (
            color: Color.black.opacity(0.12),
            radius: CGFloat(6),
            x: CGFloat(0),
            y: CGFloat(3)
        )
        public static let floating = (
            color: Color.black.opacity(0.1),
            radius: CGFloat(12),
            x: CGFloat(0),
            y: CGFloat(6)
        )
        public static let elevated = (
            color: Color.black.opacity(0.2),
            radius: CGFloat(16),
            x: CGFloat(0),
            y: CGFloat(8)
        )
        public static let profile = (color: Color.black.opacity(0.2), radius: CGFloat(12), x: CGFloat(0), y: CGFloat(6))
    }

    /// Semantic colors for consistent theming across components.
    public enum Colors {
        // Semantic colors for consistent theming
        public static let error = Color.red
        public static let warning = Color.orange
        public static let success = Color.green
        public static let info = Color.blue

        // Glass effect colors (semantic opacity levels)
        public static let glassHighlight = Color.white
        public static let glassShadow = Color.black
        public static let glassAccent = Color.accentColor
    }

    /// Animation tokens for consistent motion design.
    public enum Animation {
        public static let quick: SwiftUI.Animation = .easeInOut(duration: 0.2)
        public static let standard: SwiftUI.Animation = .easeInOut(duration: 0.3)
        public static let slow: SwiftUI.Animation = .easeInOut(duration: 0.5)

        // Spring animations for smooth interactive feedback
        public static let springQuick: SwiftUI.Animation = .spring(response: 0.25, dampingFraction: 0.75)
        public static let springStandard: SwiftUI.Animation = .spring(response: 0.3, dampingFraction: 0.7)
        public static let springGentle: SwiftUI.Animation = .spring(response: 0.4, dampingFraction: 0.8)
        public static let springBouncy: SwiftUI.Animation = .spring(response: 0.4, dampingFraction: 0.85)
    }

    /// Error and validation styling tokens for consistent error presentation.
    public enum Validation {
        public static let errorBackgroundOpacity: Double = 0.15
        public static let errorBorderOpacity: Double = 0.3
        public static let errorTextOpacity: Double = 0.9
        public static let warningBackgroundOpacity: Double = 0.1
        public static let warningBorderOpacity: Double = 0.2
        public static let warningTextOpacity: Double = 0.85
    }

    /// Gradient definitions for layered glass lighting effects (highlight → mid → clear → shadow).
    public enum Gradients {
        public static let pillSelectedGlass = LinearGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.4),
                Color.white.opacity(0.2),
                Color.clear,
                Color.black.opacity(0.1)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        public static let pillUnselectedStroke = LinearGradient(
            colors: [
                Color.white.opacity(0.55),
                Color.white.opacity(0.15)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        public static let addButtonGlass = LinearGradient(
            colors: [
                Color.white.opacity(Opacity.addButtonGradientHighlight),
                Color.clear,
                Color.black.opacity(Opacity.addButtonGradientShadow)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        public static let interactiveGlass = LinearGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.25),
                Color.white.opacity(0.1),
                Color.clear,
                Color.black.opacity(0.08)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        public static let toolbarRadial = RadialGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.2),
                Color.white.opacity(0.08),
                Color.clear
            ]),
            center: .topLeading,
            startRadius: 6,
            endRadius: 35
        )
        /// Common card background gradient used across ShareViews, SelectionComponents
        public static let cardBackground = LinearGradient(
            colors: [
                DesignTokens.Colors.glassHighlight.opacity(DesignTokens.Opacity.thinOverlay),
                DesignTokens.Colors.glassHighlight.opacity(DesignTokens.Opacity.backgroundUltraThin),
                Color.clear,
                DesignTokens.Colors.glassShadow.opacity(DesignTokens.Opacity.glassShadowBase)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        /// Button pressed state gradient used in TeamGridView
        public static let buttonPressed = LinearGradient(
            colors: [
                DesignTokens.Colors.glassHighlight.opacity(DesignTokens.Opacity.backgroundUltraThin),
                Color.clear,
                DesignTokens.Colors.glassShadow.opacity(DesignTokens.Opacity.glassShadowBase)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        /// Share button gradient used in ShareViews ShareButtonStyle
        public static let shareButtonGlass = LinearGradient(
            colors: [
                DesignTokens.Colors.glassHighlight.opacity(DesignTokens.Opacity.thinOverlay),
                DesignTokens.Colors.glassHighlight.opacity(DesignTokens.Opacity.glassShadowBase),
                Color.clear,
                DesignTokens.Colors.glassShadow.opacity(DesignTokens.Opacity.glassShadowBase * 1.5)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        /// Card stroke gradient for subtle glass edges
        public static let cardStroke = LinearGradient(
            colors: [
                DesignTokens.Colors.glassHighlight.opacity(0.25),
                DesignTokens.Colors.glassHighlight.opacity(0.1),
                Color.clear
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        /// Card stroke gradient for macOS hover state
        public static let cardStrokeHover = LinearGradient(
            colors: [
                DesignTokens.Colors.glassHighlight.opacity(0.5),
                DesignTokens.Colors.glassAccent.opacity(0.25),
                Color.clear
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        /// Profile view hero gradient
        public static let profileHero = LinearGradient(
            colors: [
                DesignTokens.Colors.glassHighlight.opacity(0.1),
                Color.clear,
                DesignTokens.Colors.glassHighlight.opacity(0.4),
                DesignTokens.Colors.glassHighlight.opacity(0.2)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// Spacing, corner radius, and typography tokens
    public enum Spacing {
        public static let xs: CGFloat = 4
        public static let s: CGFloat = 8
        public static let m: CGFloat = 12
        public static let l: CGFloat = 16
        public static let xl: CGFloat = 20
        public static let xxl: CGFloat = 24
        public static let xxxl: CGFloat = 32
        // Semantic paddings for common containers
        public static let cardPadding: CGFloat = 16
        public static let sectionPadding: CGFloat = 20
        public static let toolbarPadding: CGFloat = 12
        // Profile-specific spacings
        public static let profileTopPadding: CGFloat = 40
        public static let profileHeroPadding: CGFloat = 56
    }

    public enum CornerRadius {
        public static let small: CGFloat = 6
        public static let standard: CGFloat = 8
        public static let card: CGFloat = 12
        public static let profile: CGFloat = 20
    }

    public enum Typography {
        // Prefer semantic styles over raw fonts
        public static let largeTitle: Font = .largeTitle
        public static let title: Font = .title
        public static let title2: Font = .title2
        public static let title3: Font = .title3
        public static let headline: Font = .headline
        public static let body: Font = .body
        public static let subheadline: Font = .subheadline
        public static let caption: Font = .caption
        public static let caption2: Font = .caption2

        /// Scaled helper for explicit sizes when needed
        public static func scaledSystem(
            size base: CGFloat,
            weight: Font.Weight = .regular,
            design: Font.Design = .default,
            dynamicTypeSize: DynamicTypeSize
        ) -> Font {
            let scaledSize: CGFloat = switch dynamicTypeSize {
            case .xSmall: base * 0.8
            case .small: base * 0.9
            case .medium: base
            case .large: base * 1.1
            case .xLarge: base * 1.2
            case .xxLarge: base * 1.3
            case .xxxLarge: base * 1.4
            case .accessibility1: base * 1.6
            case .accessibility2: base * 1.8
            case .accessibility3: base * 2.0
            case .accessibility4: base * 2.2
            case .accessibility5: base * 2.4
            @unknown default: base
            }
            return .system(size: scaledSize, weight: weight, design: design)
        }
    }

    /// Icon size tokens for consistent symbol/image sizing
    public enum IconSize {
        public static let small: CGFloat = 16
        public static let medium: CGFloat = 32
        public static let large: CGFloat = 44
        public static let xlarge: CGFloat = 64
        public static let hero: CGFloat = 96
    }

    /// Responsive layout breakpoints (content width based, not device class)
    public enum Breakpoints {
        public static let sm: CGFloat = 576
        public static let md: CGFloat = 768
        public static let lg: CGFloat = 992
        public static let xl: CGFloat = 1200
    }

    /// Presence / status semantic colors (future real-time integration)
    public enum StatusColors {
        public static let online = Color.green
        public static let away = Color.orange
        public static let offline = Color.gray
        public static let unknown = Color.secondary
    }

    /// Dashboard / management specific gradients (scaffold for future polish)
    public enum DashboardGradients {
        public static let backgroundBlobPrimary = RadialGradient(
            gradient: Gradient(colors: [
                DesignTokens.Colors.glassAccent.opacity(0.18),
                Color.clear
            ]),
            center: .topLeading,
            startRadius: 80,
            endRadius: 400
        )
        public static let backgroundBlobSecondary = RadialGradient(
            gradient: Gradient(colors: [
                DesignTokens.Colors.glassHighlight.opacity(0.12),
                Color.clear
            ]),
            center: .bottomTrailing,
            startRadius: 60,
            endRadius: 360
        )
        public static let statCardOverlay = LinearGradient(
            colors: [
                DesignTokens.Colors.glassHighlight.opacity(0.18),
                Color.clear,
                DesignTokens.Colors.glassShadow.opacity(0.12)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Glass Capsule Style (Promoted from KnowYourTeam)

public struct GlassCapsuleStyle: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public init() {}
    public func body(content: Content) -> some View {
        content
            .background(glassBackground)
            .overlay(reduceTransparency ? AnyView(EmptyView()) : AnyView(glassStroke))
    }

    private var glassBackground: some View {
        if reduceTransparency {
            // High contrast solid background
            AnyView(
                Capsule()
                    .fill(.background.secondary)
            )
        } else {
            // Apple-compliant single material with system color overlay
            AnyView(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Capsule()
                            .fill(DesignTokens.Gradients.toolbarRadial)
                    )
            )
        }
    }

    private var glassStroke: some View {
        Capsule()
            .stroke(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(DesignTokens.Opacity.glassStroke),
                        Color.white.opacity(0.1),
                        Color.clear
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 0.5
            )
    }
}

public extension View {
    func glassCapsule() -> some View { modifier(GlassCapsuleStyle()) }
}

// MARK: - Liquid Glass Sheet Background (Promoted from KnowYourTeam)

public struct LiquidGlassSheetBackground: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public init() {}
    public var body: some View {
        if reduceTransparency {
            // High contrast solid background
            Rectangle()
                .fill(.background)
                .ignoresSafeArea()
        } else {
            ZStack {
                // Apple-compliant base material layer
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .ignoresSafeArea()

                // Semantic color overlay for depth
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.primary.opacity(0.02),
                        Color.secondary.opacity(0.01),
                        Color.accentColor.opacity(0.015),
                        Color.primary.opacity(0.005)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                // Subtle accent highlight
                RadialGradient(
                    gradient: Gradient(colors: [
                        Color.accentColor.opacity(0.025),
                        Color.clear
                    ]),
                    center: .topTrailing,
                    startRadius: 200,
                    endRadius: 600
                )
                .ignoresSafeArea()
            }
        }
    }
}

// MARK: - Semantic Material Helpers

// Provides consistent material usage with accessibility fallbacks

public extension View {
    /// Semantic background material for main content areas
    func backgroundMaterial() -> some View {
        modifier(BackgroundMaterialModifier())
    }

    /// Semantic card material for content containers
    func cardMaterial() -> some View {
        modifier(CardMaterialModifier())
    }

    /// Semantic card shadow for elevated content containers
    func cardShadow() -> some View {
        modifier(CardShadowModifier())
    }

    /// Semantic floating shadow for interactive elements
    func floatingShadow() -> some View {
        modifier(FloatingShadowModifier())
    }

    /// Semantic validation error styling
    func validationError() -> some View {
        modifier(ValidationErrorModifier())
    }

    /// Semantic validation warning styling
    func validationWarning() -> some View {
        modifier(ValidationWarningModifier())
    }
}

// MARK: - Material Modifiers

public struct BackgroundMaterialModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public func body(content: Content) -> some View {
        if reduceTransparency {
            content.background(.background)
        } else {
            content.background(.ultraThinMaterial)
        }
    }
}

public struct CardMaterialModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public func body(content: Content) -> some View {
        if reduceTransparency {
            content.background(.background.secondary)
        } else {
            content.background(.regularMaterial)
        }
    }
}

// MARK: - Shadow Modifiers

public struct CardShadowModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content.shadow(
            color: DesignTokens.Shadows.card.color,
            radius: DesignTokens.Shadows.card.radius,
            x: DesignTokens.Shadows.card.x,
            y: DesignTokens.Shadows.card.y
        )
    }
}

public struct FloatingShadowModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content.shadow(
            color: DesignTokens.Shadows.floating.color,
            radius: DesignTokens.Shadows.floating.radius,
            x: DesignTokens.Shadows.floating.x,
            y: DesignTokens.Shadows.floating.y
        )
    }
}

// MARK: - Validation Style Modifiers

public struct ValidationErrorModifier: ViewModifier {
    public init() {}
    public func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.small)
                    .stroke(DesignTokens.Colors.error.opacity(DesignTokens.Opacity.errorBorder), lineWidth: 1.5)
            )
    }
}

public struct ValidationWarningModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.small)
                    .stroke(
                        DesignTokens.Colors.warning.opacity(DesignTokens.Validation.warningBorderOpacity),
                        lineWidth: 1.5
                    )
            )
    }
}

// MARK: - Team Avatar View

/// Provides a consistent avatar representation for a Team using its color & initial.
public struct TeamAvatarView: View {
    private let team: Team
    private let size: CGFloat
    private let font: Font
    private let stroke: Bool

    public init(team: Team, size: CGFloat = 28, font: Font = .caption2.weight(.semibold), stroke: Bool = false) {
        self.team = team
        self.size = size
        self.font = font
        self.stroke = stroke
    }

    public var body: some View {
        Circle()
            .fill(team.color.color.gradient)
            .frame(width: size, height: size)
            .overlay(
                Text(String(team.name.prefix(1).uppercased()))
                    .font(font)
                    .foregroundColor(.white)
            )
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: stroke ? 1 : 0)
            )
            .accessibilityHidden(true)
    }
}

// MARK: - Validation Banner

/// Contextual validation feedback component with Liquid Glass styling.
/// Displays errors or warnings in a non-blocking manner within form sections.
public struct ValidationBanner: View {
    private let messages: [String]
    private let severity: Severity
    private let title: String?

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public enum Severity {
        case error
        case warning

        var color: Color {
            switch self {
            case .error: .red
            case .warning: .orange
            }
        }

        var backgroundOpacity: Double {
            switch self {
            case .error: DesignTokens.Validation.errorBackgroundOpacity
            case .warning: DesignTokens.Validation.warningBackgroundOpacity
            }
        }

        var borderOpacity: Double {
            switch self {
            case .error: DesignTokens.Validation.errorBorderOpacity
            case .warning: DesignTokens.Validation.warningBorderOpacity
            }
        }

        var textOpacity: Double {
            switch self {
            case .error: DesignTokens.Validation.errorTextOpacity
            case .warning: DesignTokens.Validation.warningTextOpacity
            }
        }

        var iconName: String {
            switch self {
            case .error: "exclamationmark.triangle.fill"
            case .warning: "exclamationmark.circle.fill"
            }
        }

        var defaultTitle: String {
            switch self {
            case .error: "Please fix the following issues:"
            case .warning: "Please review the following:"
            }
        }
    }

    public init(messages: [String], severity: Severity = .error, title: String? = nil) {
        self.messages = messages
        self.severity = severity
        self.title = title ?? severity.defaultTitle
    }

    public var body: some View {
        if messages.isEmpty {
            EmptyView()
        } else {
            bannerContent
        }
    }

    private var bannerContent: some View {
        HStack(alignment: .top, spacing: 12) {
            Image.safeSystemName(severity.iconName)
                .foregroundColor(severity.color.opacity(severity.textOpacity))
                .font(DesignTokens.Typography.scaledSystem(
                    size: scaledIconSize,
                    weight: .semibold,
                    dynamicTypeSize: dynamicTypeSize
                ))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 8) {
                if let title {
                    Text(title)
                        .font(scaledTitleFont())
                        .foregroundColor(severity.color.opacity(severity.textOpacity))
                        .accessibilityHeading(.h3)
                }

                ForEach(messages, id: \.self) { message in
                    Text("• \(message)")
                        .font(scaledBodyFont())
                        .foregroundColor(severity.color.opacity(severity.textOpacity))
                        .lineLimit(nil)
                }
            }

            Spacer()
        }
        .padding(.horizontal, DesignTokens.Spacing.l)
        .padding(.vertical, DesignTokens.Spacing.m)
        .background(validationBackground)
        .overlay(validationBorder)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(accessibilityValue)
        .accessibilityHint(accessibilityHint)
    }

    @ViewBuilder
    private var validationBackground: some View {
        if reduceTransparency {
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                .fill(severity.color.opacity(severity.backgroundOpacity * 2))
        } else {
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                .fill(AnyShapeStyle(.regularMaterial))
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                        .fill(severity.color.opacity(severity.backgroundOpacity))
                )
        }
    }

    private var validationBorder: some View {
        RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
            .stroke(
                severity.color.opacity(severity.borderOpacity),
                lineWidth: 1
            )
    }

    private var scaledIconSize: CGFloat {
        switch dynamicTypeSize {
        case .xSmall, .small: 16
        case .medium: 18
        case .large: 20
        case .xLarge: 22
        case .xxLarge: 24
        case .xxxLarge: 26
        case .accessibility1: 28
        case .accessibility2: 30
        case .accessibility3: 32
        case .accessibility4: 34
        case .accessibility5: 36
        @unknown default: 18
        }
    }

    private func scaledTitleFont() -> Font {
        let baseSize: CGFloat = 15 // Base size for .body text
        let scaledSize = scaledFontSize(baseSize)
        return Font.system(size: scaledSize, weight: .semibold, design: .default)
    }

    private func scaledBodyFont() -> Font {
        let baseSize: CGFloat = 13 // Base size for smaller body text
        let scaledSize = scaledFontSize(baseSize)
        return Font.system(size: scaledSize, weight: .regular, design: .default)
    }

    private func scaledFontSize(_ baseSize: CGFloat) -> CGFloat {
        switch dynamicTypeSize {
        case .xSmall: baseSize * 0.8
        case .small: baseSize * 0.9
        case .medium: baseSize
        case .large: baseSize * 1.1
        case .xLarge: baseSize * 1.2
        case .xxLarge: baseSize * 1.3
        case .xxxLarge: baseSize * 1.4
        case .accessibility1: baseSize * 1.6
        case .accessibility2: baseSize * 1.8
        case .accessibility3: baseSize * 2.0
        case .accessibility4: baseSize * 2.2
        case .accessibility5: baseSize * 2.4
        @unknown default: baseSize
        }
    }

    private var accessibilityLabel: String {
        let severityText = severity == .error ? "Error" : "Warning"
        return "\(severityText) banner with \(messages.count) \(messages.count == 1 ? "message" : "messages")"
    }

    private var accessibilityValue: String {
        messages.joined(separator: ". ")
    }

    private var accessibilityHint: String {
        severity == .error ? "These issues must be resolved before saving" : "These items should be reviewed before saving"
    }
}

// MARK: - Safe SF Symbol Extensions

public extension Image {
    /// Creates an image with a system symbol name, with fallback for empty names
    static func safeSystemName(_ systemName: String) -> Image {
        let trimmedName = systemName.trimmingCharacters(in: .whitespacesAndNewlines)
        let safeName = trimmedName.isEmpty ? "questionmark.circle" : trimmedName
        return Image(systemName: safeName)
    }
}

/// Enhanced discard confirmation dialog with detailed change summary.
/// Shows specific fields and sections that have been modified.
public struct DiscardChangesDialog: View {
    private let session: PersonEditSession
    private let originalPerson: Person
    private let onDiscard: () -> Void
    private let onCancel: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(
        session: PersonEditSession,
        originalPerson: Person,
        onDiscard: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.session = session
        self.originalPerson = originalPerson
        self.onDiscard = onDiscard
        self.onCancel = onCancel
    }

    public var body: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            // Header
            VStack(spacing: DesignTokens.Spacing.s) {
                Image(systemName: "arrow.uturn.backward")
                    .font(DesignTokens.Typography.scaledSystem(
                        size: 32,
                        weight: .light,
                        dynamicTypeSize: dynamicTypeSize
                    ))
                    .foregroundColor(.secondary)
                    .accessibilityHidden(true)

                Text("Discard Changes?")
                    .font(.headline)
                    .accessibilityHeading(.h2)
            }

            // Change Summary
            ScrollView {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
                    Text("The following changes will be lost:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    changeSummaryView
                }
            }
            .frame(maxHeight: 200)

            // Action Buttons
            HStack(spacing: 12) {
                Button("Keep Editing", role: .cancel, action: onCancel)
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("discard.cancel")

                Button("Discard", role: .destructive, action: onDiscard)
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("discard.confirm")
            }
        }
        .padding(DesignTokens.Spacing.xxl)
        .frame(width: 400, alignment: .top)
        .background(LiquidGlassSheetBackground())
        .presentationDetents([.medium])
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Discard changes confirmation")
        .accessibilityValue(changeSummaryAccessibilityValue)
    }

    private var changeSummaryView: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            // Basic Info Changes
            if hasBasicInfoChanges {
                sectionSummary("Basic Information", changes: basicInfoChanges)
            }

            // Relationships Changes
            if hasRelationshipChanges {
                sectionSummary("Relationships", changes: relationshipChanges)
            }

            // Employment Changes
            if hasEmploymentChanges {
                sectionSummary("Employment", changes: employmentChanges)
            }

            // Interests Changes
            if hasInterestChanges {
                sectionSummary("Interests", changes: interestChanges)
            }

            // Activity Changes
            if hasActivityChanges {
                sectionSummary("Activity", changes: activityChanges)
            }
        }
    }

    private func sectionSummary(_ title: String, changes: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.primary)

            ForEach(changes, id: \.self) { change in
                Text("• \(change)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, DesignTokens.Spacing.xs)
    }

    // MARK: - Change Detection Logic

    var hasBasicInfoChanges: Bool {
        session.firstName != originalPerson.firstName ||
            session.middleName != (originalPerson.middleName ?? "") ||
            session.lastName != originalPerson.lastName ||
            session.preferredName != (originalPerson.preferredName ?? "") ||
            session.currentTitle != originalPerson.currentTitle ||
            session.onboardDate != originalPerson.onboardDate ||
            session.onboardTitle != originalPerson.onboardTitle ||
            session.birthday != originalPerson.birthday ||
            session.email != (originalPerson.email ?? "") ||
            session.phone != (originalPerson.phone ?? "") ||
            session.profileImageData != originalPerson.profileImageData
    }

    var basicInfoChanges: [String] {
        var changes: [String] = []
        if session.firstName != originalPerson.firstName { changes.append("First name changed") }
        if session.middleName != (originalPerson.middleName ?? "") { changes.append("Middle name changed") }
        if session.lastName != originalPerson.lastName { changes.append("Last name changed") }
        if session.preferredName != (originalPerson.preferredName ?? "") { changes.append("Preferred name changed") }
        if session.currentTitle != originalPerson.currentTitle { changes.append("Current title changed") }
        if session.onboardDate != originalPerson.onboardDate { changes.append("Onboard date changed") }
        if session.onboardTitle != originalPerson.onboardTitle { changes.append("Onboard title changed") }
        if session.birthday != originalPerson.birthday { changes.append("Birthday changed") }
        if session.email != (originalPerson.email ?? "") { changes.append("Email changed") }
        if session.phone != (originalPerson.phone ?? "") { changes.append("Phone changed") }
        if session.profileImageData != originalPerson.profileImageData { changes.append("Profile image changed") }
        return changes
    }

    var hasRelationshipChanges: Bool {
        let originalIds = Set(originalPerson.relationships.map(\.id))
        let draftIds = Set(session.relationshipDrafts.filter { !$0.isDeleted }.map(\.id))
        if originalIds != draftIds || session.relationshipDrafts.contains(where: { $0.isNew || $0.isDeleted }) {
            return true
        }
        return modifiedRelationshipCount > 0
    }

    var relationshipChanges: [String] {
        var changes: [String] = []
        let added = session.relationshipDrafts.filter { $0.isNew && !$0.isDeleted }.count
        let deleted = session.relationshipDrafts.filter(\.isDeleted).count
        let modified = modifiedRelationshipCount

        if added > 0 { changes.append("\(added) relationship\(added == 1 ? "" : "s") added") }
        if deleted > 0 { changes.append("\(deleted) relationship\(deleted == 1 ? "" : "s") removed") }
        if modified > 0 { changes.append("\(modified) relationship\(modified == 1 ? "" : "s") modified") }

        return changes
    }

    private var modifiedRelationshipCount: Int {
        let originalById = Dictionary(uniqueKeysWithValues: originalPerson.relationships.map { ($0.id, $0) })
        var count = 0
        for draft in session.relationshipDrafts where !draft.isNew && !draft.isDeleted {
            if
                let original = originalById[draft.id],
                original.type != draft.type
                || original.name != draft.name
                || (original.customLabel ?? "") != draft.customLabel
                || original.birthday != draft.birthday
                || original.anniversary != draft.anniversary
            {
                count += 1
            }
        }
        return count
    }

    var hasEmploymentChanges: Bool {
        let originalIds = Set(originalPerson.employmentHistory.map(\.id))
        let draftIds = Set(session.employmentDrafts.filter { !$0.isDeleted }.map(\.id))
        if originalIds != draftIds || session.employmentDrafts.contains(where: { $0.isNew || $0.isDeleted }) {
            return true
        }
        return modifiedEmploymentCount > 0
    }

    var employmentChanges: [String] {
        var changes: [String] = []
        let added = session.employmentDrafts.filter { $0.isNew && !$0.isDeleted }.count
        let deleted = session.employmentDrafts.filter(\.isDeleted).count
        let modified = modifiedEmploymentCount

        if added > 0 { changes.append("\(added) employment\(added == 1 ? "" : "s") added") }
        if deleted > 0 { changes.append("\(deleted) employment\(deleted == 1 ? "" : "s") removed") }
        if modified > 0 { changes.append("\(modified) employment\(modified == 1 ? "" : "s") modified") }

        return changes
    }

    private var modifiedEmploymentCount: Int {
        let originalById = Dictionary(uniqueKeysWithValues: originalPerson.employmentHistory.map { ($0.id, $0) })
        var count = 0
        for draft in session.employmentDrafts where !draft.isNew && !draft.isDeleted {
            guard let original = originalById[draft.id] else { continue }
            let fieldsChanged = original.companyName != draft.companyName
                || original.startDate != draft.startDate
                || original.endDate != draft.endDate
                || original.isCurrent != draft.isCurrent
            let origRoleIds = Set(original.roles.map(\.id))
            let draftRoleIds = Set(draft.roles.filter { !$0.isDeleted }.map(\.id))
            let rolesChanged = origRoleIds != draftRoleIds || draft.roles.contains { roleDraft in
                if roleDraft.isNew || roleDraft.isDeleted { return true }
                guard let origRole = original.roles.first(where: { $0.id == roleDraft.id }) else { return false }
                return origRole.title != roleDraft.title
                    || origRole.startDate != roleDraft.startDate
                    || origRole.endDate != roleDraft.endDate
            }
            if fieldsChanged || rolesChanged {
                count += 1
            }
        }
        return count
    }

    var hasInterestChanges: Bool {
        let originalIds = Set(originalPerson.interests.map(\.id))
        let draftIds = Set(session.interestDrafts.filter { !$0.isDeleted }.map(\.id))
        if originalIds != draftIds || session.interestDrafts.contains(where: { $0.isNew || $0.isDeleted }) {
            return true
        }
        return modifiedInterestCount > 0
    }

    var interestChanges: [String] {
        var changes: [String] = []
        let added = session.interestDrafts.filter { $0.isNew && !$0.isDeleted }.count
        let deleted = session.interestDrafts.filter(\.isDeleted).count
        let modified = modifiedInterestCount

        if added > 0 { changes.append("\(added) interest\(added == 1 ? "" : "s") added") }
        if deleted > 0 { changes.append("\(deleted) interest\(deleted == 1 ? "" : "s") removed") }
        if modified > 0 { changes.append("\(modified) interest\(modified == 1 ? "" : "s") modified") }

        return changes
    }

    private var modifiedInterestCount: Int {
        let originalById = Dictionary(uniqueKeysWithValues: originalPerson.interests.map { ($0.id, $0) })
        var count = 0
        for draft in session.interestDrafts where !draft.isNew && !draft.isDeleted {
            if
                let original = originalById[draft.id],
                original.name != draft.name || (original.detail ?? "") != draft.detail
            {
                count += 1
            }
        }
        return count
    }

    private var hasActivityChanges: Bool {
        let originalIds = Set(originalPerson.activities.map(\.id))
        let draftIds = Set(session.activityDrafts.filter { !$0.isDeleted }.map(\.id))
        if originalIds != draftIds || session.activityDrafts.contains(where: { $0.isNew || $0.isDeleted }) {
            return true
        }
        // Detect modified existing activities (date/time/notes changes)
        let originalById = Dictionary(uniqueKeysWithValues: originalPerson.activities.map { ($0.id, $0) })
        for draft in session.activityDrafts where !draft.isNew && !draft.isDeleted {
            if let original = originalById[draft.id] {
                if
                    original.startDate != draft.startDate || original.endDate != draft
                        .endDate || (original.notes ?? "") != draft.notes
                {
                    return true
                }
            }
        }
        return false
    }

    private var activityChanges: [String] {
        var changes: [String] = []
        let added = session.activityDrafts.filter { $0.isNew && !$0.isDeleted }.count
        let deleted = session.activityDrafts.filter(\.isDeleted).count

        if added > 0 { changes.append("\(added) activit\(added == 1 ? "y" : "ies") added") }
        if deleted > 0 { changes.append("\(deleted) activit\(deleted == 1 ? "y" : "ies") removed") }

        // Detect modified existing activities (date/time/notes)
        let originalById = Dictionary(uniqueKeysWithValues: originalPerson.activities.map { ($0.id, $0) })
        var modifiedCount = 0
        for draft in session.activityDrafts where !draft.isNew && !draft.isDeleted {
            if
                let original = originalById[draft.id],
                original.startDate != draft.startDate || original.endDate != draft
                    .endDate || (original.notes ?? "") != draft.notes
            {
                modifiedCount += 1
            }
        }
        if modifiedCount > 0 {
            changes.append("\(modifiedCount) activit\(modifiedCount == 1 ? "y" : "ies") updated")
        }

        return changes
    }

    private var changeSummaryAccessibilityValue: String {
        let sections = [
            hasBasicInfoChanges ? "Basic information" : nil,
            hasRelationshipChanges ? "Relationships" : nil,
            hasEmploymentChanges ? "Employment" : nil,
            hasInterestChanges ? "Interests" : nil,
            hasActivityChanges ? "Activity" : nil
        ].compactMap(\.self)

        if sections.isEmpty {
            return "No changes detected"
        } else {
            return "Changes in: \(sections.joined(separator: ", "))"
        }
    }
}
