import SwiftUI

/// Shared layout constants for Person edit & detail views to ensure
/// unified sizing across macOS and iPad. Centralizing here prevents
/// divergence (previous drift: 25%/220 vs 30%/280 + varying min sizes).
/// If future UX work adjusts these numbers they should be changed here
/// with a corresponding Implementation Note entry in AGENTS.md.
struct PersonEditLayout {
    static let sidebarMinWidth: CGFloat = 280
    static let sidebarWidthFraction: CGFloat = 0.25
    static let sheetMinWidth: CGFloat = 900
    static let sheetMinHeight: CGFloat = 620
    static let detailMinWidth: CGFloat = 520
    static let detailMinHeight: CGFloat = 640
    static let headshotMaxWidth: CGFloat = 280 // constrains scaling on very wide windows
}
