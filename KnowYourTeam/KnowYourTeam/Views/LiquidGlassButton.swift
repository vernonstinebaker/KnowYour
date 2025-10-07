//
//  LiquidGlassButton.swift
//  KnowYourTeam
//
//  Created by Assistant on 9/30/25.
//
// MARK: - Button Style Decision Framework
//
// Use SYSTEM styles (.bordered, .borderedProminent, .plain, .borderless) for:
// - Standard form controls (TextField, DatePicker, Picker)
// - Navigation and toolbar actions
// - Simple text-only buttons
// - When HIG compliance is critical (system styles follow platform conventions)
//
// Use CUSTOM styles (LiquidGlass variants) for:
// - Brand-specific visual identity (glass effects, custom colors)
// - Interactive elements requiring custom feedback
// - When system styles don't provide needed visual hierarchy
// - Add/primary actions with distinctive appearance
//
// Current Custom Styles:
// - GlassAddButtonStyle: Floating add buttons with glass effects
// - ShareButtonStyle: Prominent/prominent share actions
// - PersonCardButtonStyle: Card interaction feedback
// - LiquidGlassButton: General purpose glass-styled buttons
//
// Migration Strategy:
// 1. Audit existing usage for consistency
// 2. Standardize similar custom styles
// 3. Document when to choose system vs custom
// 4. Consider extracting common patterns to shared styles

import SwiftUI
import KnowYourCore

struct LiquidGlassButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        #if os(macOS)
        Button(action: action) {
            ZStack {
                Image(systemName: systemImage)
                    .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .semibold, for: dynamicTypeSize))
                    .foregroundStyle(.primary)
                    .accessibilityHidden(true)
                // Hidden accessibility anchor to stabilize snapshots without visual impact
                Text(title)
                    .font(DesignTokens.Typography.scaledSystem(size: 1, weight: .regular, for: dynamicTypeSize))
                    .opacity(DesignTokens.Opacity.accessibilityAnchor)
                    .accessibilityIdentifier("liquid.glass.button.title")
                    .accessibilityLabel(title)
            }
             .frame(minWidth: 28, minHeight: 28)
             .contentShape(Rectangle())
         }
         .buttonStyle(.plain)
         .padding(.horizontal, 8)
         .padding(.vertical, 6)
         .help(title)
         .accessibilityLabel(title)
         .accessibilityIdentifier(title)
         #else
         Button(action: action) {
             ZStack {
                 Image(systemName: systemImage)
                     .font(DesignTokens.Typography.scaledSystem(size: 18, weight: .medium, for: dynamicTypeSize))
                     .foregroundStyle(Color.accentColor)
                     .accessibilityHidden(true)
                 // Hidden accessibility anchor to stabilize snapshots without visual impact
                 Text(title)
                     .font(DesignTokens.Typography.scaledSystem(size: 1, weight: .regular, for: dynamicTypeSize))
                     .opacity(DesignTokens.Opacity.accessibilityAnchor)
                     .accessibilityIdentifier("liquid.glass.button.title")
                     .accessibilityLabel(title)
             }
         }
        .buttonStyle(.plain)
        .frame(width: 32, height: 32)
        .accessibilityLabel(title)
        .accessibilityIdentifier(title)
        #endif
    }
}

struct LiquidGlassMenuButton<Content: View>: View {
    let title: String
    let systemImage: String
    let content: Content
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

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
            ZStack {
                Image(systemName: systemImage)
                    .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .semibold, for: dynamicTypeSize))
                    .foregroundStyle(.primary)
                    .accessibilityHidden(true)
                // Hidden accessibility anchor to stabilize snapshots without visual impact
                Text(title)
                    .font(DesignTokens.Typography.scaledSystem(size: 1, weight: .regular, for: dynamicTypeSize))
                    .opacity(DesignTokens.Opacity.accessibilityAnchor)
                    .accessibilityIdentifier("liquid.glass.menu.title")
                    .accessibilityLabel(title)
            }
            .frame(minWidth: 28, minHeight: 28)
            .contentShape(Rectangle())
        }
        .menuStyle(.borderlessButton)
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .help(title)
        .accessibilityLabel(title)
        .accessibilityIdentifier(title)
        #else
        Menu {
            content
        } label: {
            ZStack {
                Image(systemName: systemImage)
                    .font(DesignTokens.Typography.scaledSystem(size: 18, weight: .medium, for: dynamicTypeSize))
                    .foregroundStyle(Color.accentColor)
                    .accessibilityHidden(true)
                // Hidden accessibility anchor to stabilize snapshots without visual impact
                Text(title)
                    .font(DesignTokens.Typography.scaledSystem(size: 1, weight: .regular, for: dynamicTypeSize))
                    .opacity(DesignTokens.Opacity.accessibilityAnchor)
                    .accessibilityIdentifier("liquid.glass.menu.title")
                    .accessibilityLabel(title)
            }
        }
        .menuStyle(.borderlessButton)
        .frame(width: 32, height: 32)
        .accessibilityLabel(title)
        .accessibilityIdentifier(title)
        #endif
    }
}
