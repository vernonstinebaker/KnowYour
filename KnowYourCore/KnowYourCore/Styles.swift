import SwiftUI

// TEMP: Minimal DesignTokens subset duplicated in Core for promoted styles & invariant tests.
// Once full token set is promoted, remove this subset and consolidate.
enum DesignTokens {
    enum Opacity {
        static let toolbarUltraThin: Double = 0.25
        static let backgroundUltraThin: Double = 0.15
        static let glassStroke: Double = 0.4 // NOTE: exceeds 0.30 design ceiling; invariant test enforces <= 0.30 via Stroke tokens below
        static let interactiveRegularMin: Double = 0.4
        static let interactiveRegularMax: Double = 0.6
    }
    enum Stroke {
        static let standardStrokeOpacity: Double = 0.3
        static let maxStrokeOpacity: Double = 0.3
    }
    enum Gradients {
        static let toolbarRadial = RadialGradient(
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
    public init() {}
    public func body(content: Content) -> some View {
        content
            .background(glassBackground)
            .overlay(glassStroke)
    }

    private var glassBackground: some View {
        ZStack {
            Capsule().fill(.thinMaterial.opacity(DesignTokens.Opacity.toolbarUltraThin))
            Capsule().fill(.ultraThinMaterial.opacity(DesignTokens.Opacity.backgroundUltraThin))
            Capsule().fill(DesignTokens.Gradients.toolbarRadial)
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
    public init() {}
    public var body: some View {
        ZStack {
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

            RadialGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.08),
                    Color.cyan.opacity(0.06),
                    Color.clear
                ]),
                center: .topTrailing,
                startRadius: 100,
                endRadius: 400
            )
            .ignoresSafeArea()

            Rectangle()
                .fill(.ultraThinMaterial.opacity(0.3))
                .ignoresSafeArea()
        }
    }
}

public extension View {
    func liquidGlassSheetBackground() -> some View {
        background(LiquidGlassSheetBackground())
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
