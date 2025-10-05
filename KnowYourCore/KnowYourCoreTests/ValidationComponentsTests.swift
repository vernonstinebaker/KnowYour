import Testing
@testable import KnowYourCore
import SwiftUI

struct ValidationComponentsTests {
    @Test @MainActor func testValidationBannerEmptyMessages() async throws {
        let banner = ValidationBanner(messages: [])
        // Empty banner should render as EmptyView
        #expect(banner.body is EmptyView)
    }
    
    @Test @MainActor func testValidationBannerErrorSeverity() async throws {
        let messages = ["First name is required", "Email format is invalid"]
        let banner = ValidationBanner(messages: messages, severity: .error)
        
        // Test severity properties
        #expect(banner.severity == .error)
        #expect(banner.severity.color == .red)
        #expect(banner.severity.iconName == "exclamationmark.triangle.fill")
        #expect(banner.severity.defaultTitle == "Please fix the following issues:")
    }
    
    @Test @MainActor func testValidationBannerWarningSeverity() async throws {
        let messages = ["Consider adding a phone number"]
        let banner = ValidationBanner(messages: messages, severity: .warning)
        
        // Test severity properties
        #expect(banner.severity == .warning)
        #expect(banner.severity.color == .orange)
        #expect(banner.severity.iconName == "exclamationmark.circle.fill")
        #expect(banner.severity.defaultTitle == "Please review the following:")
    }
    
    @Test @MainActor func testValidationBannerCustomTitle() async throws {
        let messages = ["Custom error message"]
        let customTitle = "Custom Title"
        let banner = ValidationBanner(messages: messages, severity: .error, title: customTitle)
        
        // Custom title should override default
        #expect(banner.title == customTitle)
    }
    
    @Test @MainActor func testValidationBannerAccessibility() async throws {
        let messages = ["Error 1", "Error 2"]
        let banner = ValidationBanner(messages: messages, severity: .error)
        
        // Test accessibility properties
        #expect(banner.accessibilityLabel == "Error banner with 2 messages")
        #expect(banner.accessibilityValue == "Error 1. Error 2")
        #expect(banner.accessibilityHint == "These issues must be resolved before saving")
    }
    
    @Test @MainActor func testValidationBannerWarningAccessibility() async throws {
        let messages = ["Warning message"]
        let banner = ValidationBanner(messages: messages, severity: .warning)
        
        #expect(banner.accessibilityHint == "These items should be reviewed before saving")
    }
    
    @Test @MainActor func testDiscardChangesDialogNoChanges() async throws {
        let person = PersonFactory.make()
        let session = PersonEditSession(person: person)
        
        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )
        
        // No changes should result in empty summary
        #expect(!dialog.hasBasicInfoChanges)
        #expect(!dialog.hasRelationshipChanges)
        #expect(!dialog.hasEmploymentChanges)
        #expect(!dialog.hasInterestChanges)
        #expect(!dialog.hasActivityChanges)
        #expect(dialog.changeSummaryAccessibilityValue == "No changes detected")
    }
    
    @Test @MainActor func testDiscardChangesDialogBasicInfoChanges() async throws {
        let person = PersonFactory.make()
        var session = PersonEditSession(person: person)
        session.firstName = "Updated Name"
        session.email = "new@email.com"
        
        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )
        
        #expect(dialog.hasBasicInfoChanges)
        let changes = dialog.basicInfoChanges
        #expect(changes.contains("First name changed"))
        #expect(changes.contains("Email changed"))
        #expect(changes.count == 2)
    }
    
    @Test @MainActor func testDiscardChangesDialogRelationshipChanges() async throws {
        let person = PersonFactory.make()
        var session = PersonEditSession(person: person)
        
        // Add a new relationship
        let newRelationship = PersonEditSession.RelationshipDraft(
            type: .spouse,
            name: "Jane Doe",
            isNew: true
        )
        session.relationshipDrafts.append(newRelationship)
        
        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )
        
        #expect(dialog.hasRelationshipChanges)
        let changes = dialog.relationshipChanges
        #expect(changes.contains("1 relationship added"))
    }
    
    @Test @MainActor func testDiscardChangesDialogEmploymentChanges() async throws {
        let person = PersonFactory.make()
        var session = PersonEditSession(person: person)
        
        // Add a new employment
        let newEmployment = PersonEditSession.EmploymentCompanyDraft(
            companyName: "New Company",
            startDate: Date(),
            isNew: true
        )
        session.employmentDrafts.append(newEmployment)
        
        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )
        
        #expect(dialog.hasEmploymentChanges)
        let changes = dialog.employmentChanges
        #expect(changes.contains("1 employment added"))
    }
    
    @Test @MainActor func testDiscardChangesDialogInterestChanges() async throws {
        let person = PersonFactory.make()
        var session = PersonEditSession(person: person)
        
        // Add a new interest
        let newInterest = PersonEditSession.InterestDraft(
            name: "Photography",
            isNew: true
        )
        session.interestDrafts.append(newInterest)
        
        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )
        
        #expect(dialog.hasInterestChanges)
        let changes = dialog.interestChanges
        #expect(changes.contains("1 interest added"))
    }
    
    @Test @MainActor func testDiscardChangesDialogActivityChanges() async throws {
        let person = PersonFactory.make()
        var session = PersonEditSession(person: person)
        
        // Add a new activity
        let newActivity = PersonEditSession.ActivityDraft(
            startDate: Date(),
            notes: "Team meeting",
            isNew: true
        )
        session.activityDrafts.append(newActivity)
        
        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )
        
        #expect(dialog.hasActivityChanges)
        let changes = dialog.activityChanges
        #expect(changes.contains("1 activity added"))
    }
    
    @Test @MainActor func testDiscardChangesDialogMultipleChanges() async throws {
        let person = PersonFactory.make()
        var session = PersonEditSession(person: person)
        
        // Multiple types of changes
        session.firstName = "Updated"
        session.relationshipDrafts.append(PersonEditSession.RelationshipDraft(type: .spouse, name: "Jane", isNew: true))
        session.employmentDrafts.append(PersonEditSession.EmploymentCompanyDraft(companyName: "NewCo", startDate: Date(), isNew: true))
        
        let dialog = DiscardChangesDialog(
            session: session,
            originalPerson: person,
            onDiscard: {},
            onCancel: {}
        )
        
        let accessibilityValue = dialog.changeSummaryAccessibilityValue
        #expect(accessibilityValue.contains("Basic information"))
        #expect(accessibilityValue.contains("Relationships"))
        #expect(accessibilityValue.contains("Employment"))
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
        
        // Test section filtering
        let overviewErrors = session.errorsForSection(.overview)
        #expect(overviewErrors.contains(.emptyLastName))
        #expect(overviewErrors.count == 1)
        
        let relationshipErrors = session.errorsForSection(.relationships)
        #expect(relationshipErrors.count == 1)
        if case .relationshipEmptyName = relationshipErrors.first! {
            // Correct error type
        } else {
            Issue.record("Expected relationship empty name error")
        }
        
        let employmentErrors = session.errorsForSection(.employment)
        #expect(employmentErrors.count == 1)
        if case .employmentCompanyEmptyName = employmentErrors.first! {
            // Correct error type
        } else {
            Issue.record("Expected employment company empty name error")
        }
        
        let activityErrors = session.errorsForSection(.activity)
        #expect(activityErrors.count == 1)
        if case .activityDateInversion = activityErrors.first! {
            // Correct error type
        } else {
            Issue.record("Expected activity date inversion error")
        }
    }
    
    @Test @MainActor func testPersonEditSessionBlockingErrors() async throws {
        var session = PersonEditSession(person: PersonFactoryHelper.createPerson())
        session.lastName = "" // Blocking error
        
        #expect(session.hasBlockingErrors())
        let blockingErrors = session.blockingErrors()
        #expect(blockingErrors.contains(.emptyLastName))
    }
    
    @Test @MainActor func testPersonEditSessionValidationWarnings() async throws {
        let session = PersonEditSession(person: PersonFactoryHelper.createPerson())
        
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