import SwiftUI

/// Centralized design tokens for Liquid Glass implementation.
/// Phase 2: Promoted to KnowYourCore for cross‑module reuse (Team + future Friends).
public enum DesignTokens {
    /// Opacity tokens centralizing translucency values across glass components.
    public enum Opacity {
        public static let toolbarUltraThin: Double = 0.25   // Apple Photos-style translucent toolbar (increased for contrast)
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
        // Top inset for profile grid to clear pill bar overlay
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
    }
    /// Gradient definitions for layered glass lighting effects (highlight → mid → clear → shadow).
    public enum Gradients {
        public static let pillBarOverlay = LinearGradient(
            colors: [
                Color.white.opacity(0.12),
                Color.white.opacity(0.04),
                Color.black.opacity(0.15)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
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
                    .fill(.regularMaterial)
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
    /// Semantic toolbar material that automatically chooses correct opacity per platform
    func toolbarMaterial() -> some View {
        modifier(ToolbarMaterialModifier())
    }
    
    /// Semantic background material for main content areas
    func backgroundMaterial() -> some View {
        modifier(BackgroundMaterialModifier())
    }
    
    /// Semantic card material for content containers
    func cardMaterial() -> some View {
        modifier(CardMaterialModifier())
    }
}

// MARK: - Material Modifiers

public struct ToolbarMaterialModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    
    public func body(content: Content) -> some View {
        if reduceTransparency {
            content.background(.background.secondary)
        } else {
            content.background(.ultraThinMaterial.opacity(DesignTokens.Opacity.toolbarUltraThin))
        }
    }
}

public struct BackgroundMaterialModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    
    public func body(content: Content) -> some View {
        if reduceTransparency {
            content.background(.background)
        } else {
            content.background(.ultraThinMaterial.opacity(DesignTokens.Opacity.backgroundUltraThin))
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

// MARK: - Team Avatar View
// Provides a consistent avatar representation for a Team using its color & initial.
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
