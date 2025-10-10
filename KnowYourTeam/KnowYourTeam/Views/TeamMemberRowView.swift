import SwiftUI
import KnowYourCore
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Reusable member row used in Team Management screens (iOS/macOS)
struct TeamMemberRowView: View {
    let person: Person
    let isSelected: Bool
    let isSelectionMode: Bool
    let onTap: (UUID) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: { onTap(person.id) }) {
            HStack(spacing: DesignTokens.Spacing.s) {
                profileImageView
                    .frame(width: DesignTokens.IconSize.medium, height: DesignTokens.IconSize.medium)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.secondary.opacity(DesignTokens.Opacity.strokeSecondary), lineWidth: 1)
                    )

                // Name and title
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

                // Selection indicator
                if isSelectionMode {
                    Group {
                        if isSelected {
                            Image.safeSystemName("checkmark.circle.fill")
                                .foregroundColor(.accentColor)
                        } else {
                            Image.safeSystemName("circle")
                                .foregroundColor(.secondary)
                        }
                    }
                    .font(DesignTokens.Typography.scaledSystem(size: DesignTokens.IconSize.small, weight: .regular, for: dynamicTypeSize))
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.vertical, DesignTokens.Spacing.s)
            .padding(.horizontal, DesignTokens.Spacing.m)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard)
                    .fill(isSelected && isSelectionMode ? Color.accentColor.opacity(DesignTokens.Opacity.cardTextOverlay) : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel("\(person.fullName)\(!person.currentTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? ", \(person.currentTitle)" : "")")
        .accessibilityValue(isSelected && isSelectionMode ? "Selected" : "Not selected")
        .accessibilityHint(isSelectionMode ? "Double tap to toggle selection" : "Double tap to view details")
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder
    private var profileImageView: some View {
        #if canImport(UIKit)
        if let imageData = person.profileImageData, let uiImage = UIImage(data: imageData) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else {
            Image.safeSystemName("person.circle.fill")
                .resizable()
        }
        #elseif canImport(AppKit)
        if let imageData = person.profileImageData, let nsImage = NSImage(data: imageData) {
            Image(nsImage: nsImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else {
            Image.safeSystemName("person.circle.fill")
                .resizable()
        }
        #endif
    }
}
