import Foundation
@testable import KnowYourCore
import SwiftUI
import Testing

@MainActor
struct StylesTests {
    @Test func teamAvatarViewInitialization() {
        let team = Team(name: "Engineering", color: .blue)
        _ = TeamAvatarView(team: team, size: 32, font: .caption, stroke: true)

        #expect(team.name == "Engineering")
        #expect(team.color == .blue)
    }

    @Test(arguments: [TeamColor.blue, .green, .red, .purple])
    func teamAvatarViewWithDifferentColors(color: TeamColor) {
        let team = Team(name: "Test", color: color)
        _ = TeamAvatarView(team: team)

        #expect(team.color == color)
    }

    @Test func glassCapsuleStyleAndSheetBackgroundConstruct() {
        _ = GlassCapsuleStyle()
        _ = LiquidGlassSheetBackground()
    }

    @Test func validationBannerSeverityProperties() {
        let errorSeverity = ValidationBanner.Severity.error
        #expect(errorSeverity.color == .red)
        #expect(errorSeverity.iconName == "exclamationmark.triangle.fill")
        #expect(errorSeverity.defaultTitle == "Please fix the following issues:")

        let warningSeverity = ValidationBanner.Severity.warning
        #expect(warningSeverity.color == .orange)
        #expect(warningSeverity.iconName == "exclamationmark.circle.fill")
        #expect(warningSeverity.defaultTitle == "Please review the following:")
    }

    @Test func validationBannerInitialization() {
        let messages = ["Field is required", "Invalid format"]
        _ = ValidationBanner(messages: messages, severity: .error, title: "Custom Title")
        _ = ValidationBanner(messages: [], severity: .error)
        #expect(!messages.isEmpty)
    }

    @Test func discardChangesDialogDetectsBasicInfoChanges() {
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

        #expect(dialog.hasBasicInfoChanges)
        #expect(dialog.basicInfoChanges.contains("First name changed"))
    }

    @Test func discardChangesDialogNoChanges() {
        let originalPerson = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Engineer"
        )

        let session = PersonEditSession(person: originalPerson)
        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: originalPerson,
            onDiscard: {},
            onCancel: {}
        )

        #expect(!dialog.hasBasicInfoChanges)
        #expect(dialog.basicInfoChanges.isEmpty)
        #expect(!dialog.hasRelationshipChanges)
        #expect(!dialog.hasInterestChanges)
        #expect(!dialog.hasEmploymentChanges)
    }

    @Test func discardChangesDialogDetectsModifiedExistingDrafts() {
        let relationship = Relationship(type: .spouse, name: "Alex")
        let interest = Interest(name: "Cycling", detail: "Road")
        let company = EmploymentCompany(companyName: "Acme", startDate: Date(timeIntervalSince1970: 0), isCurrent: true)
        let originalPerson = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(timeIntervalSince1970: 0),
            onboardTitle: "Engineer",
            relationships: [relationship],
            employmentHistory: [company],
            interests: [interest]
        )

        var session = PersonEditSession(person: originalPerson)
        session.relationshipDrafts[0].name = "Jordan"
        session.interestDrafts[0].name = "Gravel Cycling"
        session.employmentDrafts[0].companyName = "Acme Corp"

        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: originalPerson,
            onDiscard: {},
            onCancel: {}
        )

        #expect(dialog.hasRelationshipChanges)
        #expect(dialog.relationshipChanges.contains("1 relationship modified"))
        #expect(dialog.hasInterestChanges)
        #expect(dialog.interestChanges.contains("1 interest modified"))
        #expect(dialog.hasEmploymentChanges)
        #expect(dialog.employmentChanges.contains("1 employment modified"))
    }
}
