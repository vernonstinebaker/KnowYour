#!/bin/bash

# DesignTokens Migration Audit Script
# Scans codebase for remaining hard-coded values that should use DesignTokens

echo "=== DesignTokens Migration Audit ==="
echo

# Find hard-coded opacity values (literal numbers, not DesignTokens)
echo "🔍 Scanning for hard-coded .opacity() with literal values..."
OPACITY_VIOLATIONS=$(find . -name "*.swift" -not -path "./KnowYourCore/KnowYourCore/Styles.swift" -exec grep -l "\.opacity([0-9]\+\.[0-9]\+)" {} \; | wc -l)
if [ "$OPACITY_VIOLATIONS" -gt 0 ]; then
    echo "❌ Found $OPACITY_VIOLATIONS files with hard-coded .opacity() literal values:"
    find . -name "*.swift" -not -path "./KnowYourCore/KnowYourCore/Styles.swift" -exec grep -l "\.opacity([0-9]\+\.[0-9]\+)" {} \;
    echo
    echo "Details of violations:"
    find . -name "*.swift" -not -path "./KnowYourCore/KnowYourCore/Styles.swift" -exec grep -n "\.opacity([0-9]\+\.[0-9]\+)" {} \;
else
    echo "✅ No hard-coded .opacity() literal values found outside DesignTokens"
fi

echo

# Find hard-coded font system calls
echo "🔍 Scanning for hard-coded .font(.system(size:)) calls..."
FONT_VIOLATIONS=$(find . -name "*.swift" -exec grep -l "\.font(\.system(size:" {} \; | wc -l)
if [ "$FONT_VIOLATIONS" -gt 0 ]; then
    echo "❌ Found $FONT_VIOLATIONS files with hard-coded .font(.system(size:)) calls:"
    find . -name "*.swift" -exec grep -l "\.font(\.system(size:" {} \;
    echo
    echo "Details:"
    find . -name "*.swift" -exec grep -n "\.font(\.system(size:" {} \;
else
    echo "✅ No hard-coded .font(.system(size:)) calls found"
fi

echo

# Find hard-coded spacing values (common ones)
echo "🔍 Scanning for hard-coded spacing values (12, 16, 8, 24, 4, 20)..."
SPACING_VIOLATIONS=$(find . -name "*.swift" -exec grep -l "padding(\(1[2468]\|24\|4\|20\))\|spacing:\(1[2468]\|24\|4\|20\)" {} \; | wc -l)
if [ "$SPACING_VIOLATIONS" -gt 0 ]; then
    echo "⚠️  Found $SPACING_VIOLATIONS files with potential hard-coded spacing values"
    echo "   (Manual review recommended for: padding(12), padding(16), padding(8), padding(24), padding(4), padding(20))"
    echo
    echo "Details:"
    find . -name "*.swift" -exec grep -n "padding(\(1[2468]\|24\|4\|20\))\|spacing:\(1[2468]\|24\|4\|20\)" {} \;
else
    echo "✅ No obvious hard-coded spacing values found"
fi

echo

# Find hard-coded corner radius values
echo "🔍 Scanning for hard-coded corner radius values..."
RADIUS_VIOLATIONS=$(find . -name "*.swift" -exec grep -l "cornerRadius(\(4\|8\|12\|16\|24\))" {} \; | wc -l)
if [ "$RADIUS_VIOLATIONS" -gt 0 ]; then
    echo "⚠️  Found $RADIUS_VIOLATIONS files with potential hard-coded corner radius values"
    echo "   (Manual review recommended for: cornerRadius(4), cornerRadius(8), cornerRadius(12), cornerRadius(16), cornerRadius(24))"
    echo
    echo "Details:"
    find . -name "*.swift" -exec grep -n "cornerRadius(\(4\|8\|12\|16\|24\))" {} \;
else
    echo "✅ No obvious hard-coded corner radius values found"
fi

echo
echo "=== Audit Complete ==="
echo "Run 'swift test' in KnowYourCore to verify DesignTokens invariants"