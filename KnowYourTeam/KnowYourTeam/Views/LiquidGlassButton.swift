import SwiftUI
import KnowYourCore

struct LiquidGlassButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        #if os(macOS)
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.primary)
                .accessibilityHidden(true)
                .frame(minWidth: 28, minHeight: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .help(title)
        .accessibilityLabel(title)
        #else
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.primary)
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, DesignTokens.Layout.pillHorizontalPadding)
            .padding(.vertical, DesignTokens.Layout.pillVerticalPadding)
        }
        .buttonStyle(.plain)
        .glassCapsule()
        #endif
    }
}

struct LiquidGlassMenuButton<Content: View>: View {
    let title: String
    let systemImage: String
    let content: Content

    init(title: String, systemImage: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.systemImage = systemImage
        self.content = content()
    }

    var body: some View {
        #if os(macOS)
        Menu {
            content
        } label: {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.primary)
                .accessibilityHidden(true)
                .frame(minWidth: 28, minHeight: 28)
                .contentShape(Rectangle())
        }
        .menuStyle(.borderlessButton)
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .help(title)
        .accessibilityLabel(title)
        #else
        Menu {
            content
        } label: {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.primary)
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, DesignTokens.Layout.pillHorizontalPadding)
            .padding(.vertical, DesignTokens.Layout.pillVerticalPadding)
        }
        .menuStyle(.borderlessButton)
        .glassCapsule()
        #endif
    }
}
