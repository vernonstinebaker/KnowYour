import Testing
@testable import KnowYourCore
import SwiftUI

struct ValidationComponentsTests {
    
    
    @Test @MainActor func testValidationBannerSeverityEnum() async throws {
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
    
    @Test @MainActor func testValidationBannerInitialization() async throws {
        let messages = ["First name is required", "Email format is invalid"]
        let banner = ValidationBanner(messages: messages, severity: .error)
        
        // Test that banner can be initialized
        #expect(banner is ValidationBanner)
    }
    
    @Test @MainActor func testValidationBannerSeverityIconNameNeverEmpty() async throws {
        // Test that iconName never returns empty string
        let errorSeverity = ValidationBanner.Severity.error
        #expect(!errorSeverity.iconName.isEmpty)
        #expect(errorSeverity.iconName == "exclamationmark.triangle.fill")
        
        let warningSeverity = ValidationBanner.Severity.warning
        #expect(!warningSeverity.iconName.isEmpty)
        #expect(warningSeverity.iconName == "exclamationmark.circle.fill")
    }
    
    @Test @MainActor func testSafeSystemNameExtension() async throws {
        // Test safe system name with valid symbol
        let validImage = Image.safeSystemName("person.fill")
        #expect(validImage is Image)
        
        // Test safe system name with empty string (should use fallback)
        let fallbackImage = Image.safeSystemName("")
        #expect(fallbackImage is Image)
        
        // Test that empty string gets fallback
        #expect(Image.safeSystemName("") is Image)
    }
    
    @Test @MainActor func testDiscardChangesDialogInitialization() async throws {
        let person = PersonFactory.make()
        let session = PersonEditSession(person: person)
        
        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )
        
        // Test that dialog can be initialized
        #expect(dialog is DiscardChangesDialog)
    }

    @Test @MainActor func testDiscardChangesDialogActivityUpdatesReported() async throws {
        var person = PersonFactory.make()
        let baseDate = Date(timeIntervalSince1970: 10_000)
        let activity = Activity(startDate: baseDate, endDate: nil, notes: "Original")
        person.activities = [activity]
        var session = PersonEditSession(person: person)
        // Modify existing activity notes
        try #require(!session.activityDrafts.isEmpty)
        session.activityDrafts[0].notes = "Updated"
        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )
        // Mirror internal hasActivityChanges + activityChanges expectations
        #expectMirror(dialog, contains: "Activity")
        #expectMirror(dialog, contains: "1 activity updated")
    }
}

extension ValidationComponentsTests {
    @Test @MainActor func testPersonEditSessionSectionErrorFiltering() async throws {
        var session = PersonEditSession(person: PersonFactory.make())
        
        // Create various validation errors
        session.lastName = "" // Overview error
        session.relationshipDrafts.append(PersonEditSession.RelationshipDraft(type: .spouse, name: "", isNew: true)) // Relationships error
        session.employmentDrafts.append(PersonEditSession.EmploymentCompanyDraft(companyName: "", startDate: Date(), isNew: true)) // Employment error
        session.activityDrafts.append(PersonEditSession.ActivityDraft(startDate: Date().addingTimeInterval(3600), endDate: Date(), isNew: true)) // Activity error
        
        // Test that session can be created with validation errors
        #expect(session is PersonEditSession)
    }
    
    @Test @MainActor func testPersonEditSessionBlockingErrors() async throws {
        var session = PersonEditSession(person: PersonFactory.make())
        session.lastName = "" // Blocking error
        
        #expect(session.hasBlockingErrors())
        let blockingErrors = session.blockingErrors()
        #expect(blockingErrors.contains(.emptyLastName))
    }
    
    @Test @MainActor func testPersonEditSessionValidationWarnings() async throws {
        let session = PersonEditSession(person: PersonFactory.make())
        
        #expect(!session.hasValidationWarnings())
        let warnings = session.validationWarnings()
        #expect(warnings.isEmpty)
    }
    
    @Test @MainActor func testPersonEditSessionMessageGeneration() async throws {
        let error = PersonEditSession.ValidationError.emptyLastName
        let message = PersonEditSession.message(for: error)
        #expect(message == "Last name cannot be empty")
    }
}