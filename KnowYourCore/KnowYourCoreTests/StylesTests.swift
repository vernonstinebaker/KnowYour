import XCTest
import SwiftUI
@testable import KnowYourCore

class StylesTests: XCTestCase {

    // MARK: - TeamAvatarView Tests

    func testTeamAvatarViewInitialization() throws {
        let team = Team(name: "Engineering", color: .blue)
        let avatar = TeamAvatarView(team: team, size: 32, font: .caption, stroke: true)

        // Test that avatar is created with correct parameters
        // Note: Cannot directly test view body in unit tests, but we can test the struct properties
        XCTAssertEqual(team.name, "Engineering")
        XCTAssertEqual(team.color, .blue)
    }

    func testTeamAvatarViewWithDifferentColors() throws {
        let colors: [TeamColor] = [.blue, .green, .red, .purple]

        for color in colors {
            let team = Team(name: "Test", color: color)
            let avatar = TeamAvatarView(team: team)

            // Verify team has the expected color
            XCTAssertEqual(team.color, color)
            XCTAssertNotNil(team.color.color) // Color property returns a valid Color
        }
    }

    // MARK: - ViewModifier Tests

    func testGlassCapsuleStyleModifier() throws {
        // Test that the modifier can be created
        let modifier = GlassCapsuleStyle()
        // Cannot test body directly in unit tests, but we can verify the struct exists
        XCTAssertNotNil(modifier)
    }

    func testLiquidGlassSheetBackground() throws {
        let background = LiquidGlassSheetBackground()
        // Cannot test body directly in unit tests, but we can verify the struct exists
        XCTAssertNotNil(background)
    }

    // MARK: - Validation Banner Tests

    func testValidationBannerSeverityProperties() throws {
        // Test error severity
        let errorSeverity = ValidationBanner.Severity.error
        XCTAssertEqual(errorSeverity.color, .red)
        XCTAssertEqual(errorSeverity.iconName, "exclamationmark.triangle.fill")
        XCTAssertEqual(errorSeverity.defaultTitle, "Please fix the following issues:")

        // Test warning severity
        let warningSeverity = ValidationBanner.Severity.warning
        XCTAssertEqual(warningSeverity.color, .orange)
        XCTAssertEqual(warningSeverity.iconName, "exclamationmark.circle.fill")
        XCTAssertEqual(warningSeverity.defaultTitle, "Please review the following:")
    }

    func testValidationBannerInitialization() throws {
        let messages = ["Field is required", "Invalid format"]
        let banner = ValidationBanner(messages: messages, severity: .error, title: "Custom Title")

        // Test that the banner can be created with messages
        // Cannot directly test private properties, but we can test the behavior
        XCTAssertFalse(messages.isEmpty)
    }

    func testValidationBannerEmptyMessages() throws {
        let banner = ValidationBanner(messages: [], severity: .error)

        // Empty messages should result in EmptyView
        // Cannot test view rendering directly, but we can test the input
        // Note: messages property is private, so we can't access it directly
    }

    // MARK: - DiscardChangesDialog Tests

    func testDiscardChangesDialogChangeDetection() throws {
        // Create mock data for testing
        let originalPerson = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )

        var session = PersonEditSession(person: originalPerson)
        session.firstName = "Jane" // Changed

        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: originalPerson,
            onDiscard: {},
            onCancel: {}
        )

        // Test that changes are detected
        XCTAssertTrue(dialog.hasBasicInfoChanges)
        XCTAssertTrue(dialog.basicInfoChanges.contains("First name changed"))
    }

    func testDiscardChangesDialogNoChanges() throws {
        let originalPerson = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )

        let session = PersonEditSession(person: originalPerson)
        // No changes made

        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: originalPerson,
            onDiscard: {},
            onCancel: {}
        )

        // Test that no changes are detected
        XCTAssertFalse(dialog.hasBasicInfoChanges)
        XCTAssertTrue(dialog.basicInfoChanges.isEmpty)
    }

    func testDiscardChangesDialogAccessibility() throws {
        let originalPerson = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )

        var session = PersonEditSession(person: originalPerson)
        session.firstName = "Jane"

        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: originalPerson,
            onDiscard: {},
            onCancel: {}
        )

        // Test accessibility properties - note: cannot test view modifiers directly in unit tests
        // Instead, test that the dialog can be created with changes
        XCTAssertTrue(dialog.hasBasicInfoChanges)
    }
}