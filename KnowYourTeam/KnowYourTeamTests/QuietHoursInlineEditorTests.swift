import XCTest
import SwiftUI
@testable import KnowYourTeam
import KnowYourCore

final class QuietHoursInlineEditorTests: XCTestCase {

    @MainActor
    func testEmptyStateShowsAddButton() {
        let persistence = InMemoryPersistenceService()
        let settings = SettingsService(persistenceService: persistence)

        let view = QuietHoursInlineEditor()
            .environmentObject(settings)

        let identifiers = AccessibilityProbe.identifiers(of: view)
        XCTAssertTrue(identifiers.contains("quiet.hours.add.button"), "Expected Add Quiet Hours button to be present in empty state")
    }

    @MainActor
    func testExistingRangeShowsRangeRowsAndControls() async throws {
        let persistence = InMemoryPersistenceService()
        let settings = SettingsService(persistenceService: persistence)

        // Seed a range
        let range = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, isEnabled: true, label: "Night Hours")
        try? await settings.addQuietHoursRange(range)

        let view = QuietHoursInlineEditor()
            .environmentObject(settings)

        let identifiers = AccessibilityProbe.identifiers(of: view)
        XCTAssertTrue(identifiers.contains("quiet.hours.range.\(range.id)"), "Expected range row identifier for seeded range")
        XCTAssertTrue(identifiers.contains("quiet.hours.edit.\(range.id)"), "Expected edit button identifier for seeded range")
        XCTAssertTrue(identifiers.contains("quiet.hours.delete.\(range.id)"), "Expected delete button identifier for seeded range")

        // Verify the toggle exposes the expected accessibility label
        let labels = AccessibilityProbe.labels(of: view)
        XCTAssertTrue(labels.contains("Enable Night Hours"), "Expected toggle label to include 'Enable Night Hours'")
    }

    @MainActor
    func testDraftEditorVisibleShowsNewIdentifiers() {
        // Show the draft editor immediately
        let persistence = InMemoryPersistenceService()
        let settings = SettingsService(persistenceService: persistence)

        let view = QuietHoursInlineEditor(showDraftEditor: true)
            .environmentObject(settings)

        let identifiers = AccessibilityProbe.identifiers(of: view)
        // Editor container and controls
        XCTAssertTrue(identifiers.contains("quiet.hours.new.container"))
        XCTAssertTrue(identifiers.contains("quiet.hours.new.start"))
        XCTAssertTrue(identifiers.contains("quiet.hours.new.end"))
        XCTAssertTrue(identifiers.contains("quiet.hours.new.enabled"))
        XCTAssertTrue(identifiers.contains("quiet.hours.new.cancel"))

        // Add button should not be present while editor is shown
        XCTAssertFalse(identifiers.contains("quiet.hours.add.button"))
    }
}
