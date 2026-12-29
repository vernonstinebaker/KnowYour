@testable import KnowYourCore
import SwiftUI
import Testing

struct ValidationComponentsTests {
    @Test @MainActor func validationBannerSeverityEnum() {
        // Test error severity properties
        let errorSeverity = ValidationBanner.Severity.error
        #expect(errorSeverity.color == .red)
        #expect(errorSeverity.iconName == "exclamationmark.triangle.fill")
        #expect(errorSeverity.defaultTitle == "Please fix the following issues:")

        // Test warning severity properties
        let warningSeverity = ValidationBanner.Severity.warning
        #expect(warningSeverity.color == .orange)
        #expect(warningSeverity.iconName == "exclamationmark.circle.fill")
        #expect(warningSeverity.defaultTitle == "Please review the following:")
    }

    @Test @MainActor func validationBannerInitialization() {
        let messages = ["First name is required", "Email format is invalid"]
        _ = ValidationBanner(messages: messages, severity: .error)
        #expect(messages.count == 2)
    }

    @Test @MainActor func validationBannerSeverityIconNameNeverEmpty() {
        // Test that iconName never returns empty string
        let errorSeverity = ValidationBanner.Severity.error
        #expect(!errorSeverity.iconName.isEmpty)
        #expect(errorSeverity.iconName == "exclamationmark.triangle.fill")

        let warningSeverity = ValidationBanner.Severity.warning
        #expect(!warningSeverity.iconName.isEmpty)
        #expect(warningSeverity.iconName == "exclamationmark.circle.fill")
    }

    @Test @MainActor func safeSystemNameExtension() {
        _ = Image.safeSystemName("person.fill")
        _ = Image.safeSystemName("")
    }

    @Test @MainActor func discardChangesDialogInitialization() {
        let person = PersonFactory.make()
        let session = PersonEditSession(person: person)

        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )

        #expect(!dialog.hasBasicInfoChanges)
    }

    @Test @MainActor func discardChangesDialogActivityUpdatesReported() throws {
        let person = PersonFactory.make()
        let baseDate = Date(timeIntervalSince1970: 10000)
        let activity = Activity(startDate: baseDate, endDate: nil, notes: "Original")
        person.activities = [activity]
        var session = PersonEditSession(person: person)
        try #require(!session.activityDrafts.isEmpty)
        session.activityDrafts[0].notes = "Updated"
        _ = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )
        #expect(session.isDirty(comparedTo: person))
    }
}

@MainActor
extension ValidationComponentsTests {
    @Test func personEditSessionSectionErrorFiltering() {
        var session = PersonEditSession(person: PersonFactory.make())

        session.lastName = "" // Overview error
        session.relationshipDrafts.append(PersonEditSession.RelationshipDraft(type: .spouse, name: "", isNew: true))
        session.employmentDrafts.append(PersonEditSession.EmploymentCompanyDraft(
            companyName: "",
            startDate: Date(),
            isNew: true
        ))
        session.activityDrafts.append(PersonEditSession.ActivityDraft(
            startDate: Date().addingTimeInterval(3600),
            endDate: Date(),
            isNew: true
        ))

        #expect(!session.errorsForSection(.overview).isEmpty)
        #expect(!session.errorsForSection(.relationships).isEmpty)
        #expect(!session.errorsForSection(.employment).isEmpty)
        #expect(!session.errorsForSection(.activity).isEmpty)
    }

    @Test func personEditSessionBlockingErrors() {
        var session = PersonEditSession(person: PersonFactory.make())
        session.lastName = "" // Blocking error

        #expect(session.hasBlockingErrors())
        let blockingErrors = session.blockingErrors()
        #expect(blockingErrors.contains(.emptyLastName))
    }

    @Test func personEditSessionValidationWarnings() {
        let session = PersonEditSession(person: PersonFactory.make())

        #expect(!session.hasValidationWarnings())
        let warnings = session.validationWarnings()
        #expect(warnings.isEmpty)
    }

    @Test func personEditSessionMessageGeneration() {
        let error = PersonEditSession.ValidationError.emptyLastName
        let message = PersonEditSession.message(for: error)
        #expect(message == "Last name cannot be empty")
    }
}
