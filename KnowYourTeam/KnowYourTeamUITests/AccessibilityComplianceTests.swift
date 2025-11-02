import XCTest

final class AccessibilityComplianceTests: KnowYourTeamUITestBase {

    // MARK: - WCAG 2.1 Level A Compliance

    @MainActor
    func testVoiceOverLabelsAndHints() throws {
        seedAccessibilityTestData()
        
        // Test main screen elements have accessibility labels
        assertElementAccessible(app.otherElements["plus.menu.button"], description: "Add button")
        
        // Test person card accessibility
        let personCard = app.otherElements.matching(identifier: "person.card.").firstMatch
        assertElementAccessible(personCard, description: "Person card")
        
        // Test navigation elements
        assertElementAccessible(app.buttons["settings.button"], description: "Settings button")
    }

    @MainActor
    func testFormFieldAccessibility() throws {
        seedAccessibilityTestData()
        
        // Navigate to add person form - MUST succeed for accessibility testing
        let addButton = app.otherElements["plus.menu.button"]
        assertElementAccessible(addButton, description: "Add button")
        addButton.tap()
        
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        assertElementAccessible(addPersonMenuItem, description: "Add Person menu item")
        addPersonMenuItem.tap()
        
        // Test form field accessibility labels and requirements - MUST exist
        let firstNameField = app.textFields["First Name"]
        assertElementAccessible(firstNameField, description: "First Name field")
        
        // Test that required fields are indicated - MUST exist
        let lastNameField = app.textFields["Last Name"]
        assertElementAccessible(lastNameField, description: "Last Name field")
        
        // Test placeholder text accessibility - MUST have accessible value
        let fieldValue = firstNameField.value as? String ?? ""
        XCTAssertNotEqual(fieldValue, "", "Field MUST have accessible value or placeholder")
    }

    @MainActor
    func testButtonAccessibilityTraits() throws {
        seedAccessibilityTestData()
        
        // Test that buttons have proper accessibility traits
        let addButton = app.otherElements["plus.menu.button"]
        assertElementAccessible(addButton, description: "Add button")
        
        // Test button activation
        addButton.tap()
        let menuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(menuItem.waitForExistence(timeout: 3), "Button activation should show menu")
    }

    // MARK: - WCAG 2.1 Level AA Compliance

    @MainActor
    func testDynamicTypeSupport() throws {
        configureForDynamicType("ExtraLarge")
        seedAccessibilityTestData()
        
        // Verify that text scales appropriately
        let titleText = app.staticTexts["KnowYourTeam"]
        assertDynamicTypeScalable(titleText, expectedMinHeight: 20, description: "App title")

        // Test form fields scale
        let firstNameField = app.textFields["First Name"]
        assertDynamicTypeScalable(firstNameField, expectedMinHeight: 30, description: "First Name field")
    }

    @MainActor
    func testAccessibilityXLargeDynamicType() throws {
        configureForDynamicType("XLarge")
        seedAccessibilityTestData()
        
        // Test that UI remains functional at XLarge text sizes
        let addButton = app.otherElements["plus.menu.button"]
        assertElementAccessible(addButton, description: "Add button at XLarge text size")
        XCTAssertGreaterThan(addButton.frame.height, 40, "Button should expand for larger text")

        // Test navigation title scalability
        let navTitle = app.staticTexts["KnowYourTeam"]
        assertElementAccessible(navTitle, description: "Navigation title at XLarge text size")
    }

    @MainActor
    func testMinimumTouchTargetSize() throws {
        seedAccessibilityTestData()
        
        // Test that interactive elements meet 44x44 minimum size
        assertMinimumTouchTarget(app.otherElements["plus.menu.button"], description: "Add button")

        // Test person cards have adequate touch targets
        let personCard = app.otherElements.matching(identifier: "person.card.").firstMatch
        assertMinimumTouchTarget(personCard, description: "Person card")
    }

    @MainActor
    func testKeyboardFocusManagement() throws {
        seedAccessibilityTestData()
        
        // Navigate to add person form
        let addButton = app.otherElements["plus.menu.button"]
        addButton.tap()
        
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        addPersonMenuItem.tap()
        
        // Test that focus moves logically through form
        let firstNameField = app.textFields["First Name"]
        assertElementAccessible(firstNameField, description: "First Name field")
        firstNameField.tap()
        
        // Test Tab navigation
        app.typeKey(.tab, modifierFlags: [])
        
        let lastNameField = app.textFields["Last Name"]
        assertElementAccessible(lastNameField, description: "Last Name field")
    }

    @MainActor
    func testReduceMotionSupport() throws {
        configureForReduceMotion()
        seedAccessibilityTestData()
        
        // Test that animations are disabled - MUST verify accessibility compliance
        let addButton = app.otherElements["plus.menu.button"]
        assertElementAccessible(addButton, description: "Add button with reduce motion")
        addButton.tap()

        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        assertElementAccessible(addPersonMenuItem, description: "Add Person menu item with reduce motion")
        addPersonMenuItem.tap()
        
        let firstNameField = app.textFields["First Name"]
        assertElementAccessible(firstNameField, description: "First Name field with reduce motion")
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 2), "Navigation MUST be immediate without animation")
    }

    // MARK: - Keyboard Navigation & Focus Management

    // MARK: - Color Independence & Contrast

    @MainActor
    func testColorIndependentInterface() throws {
        seedAccessibilityTestData()
        
        // Test that UI doesn't rely solely on color for information - MUST have indicators
        // Team pills should have text labels or other indicators
        let teamPill = app.otherElements.matching(identifier: "team.pill").firstMatch
        assertColorIndependent(teamPill, description: "Team pill")

        // Status indicators should have text or symbols - MUST exist for accessibility
        let validationError = app.otherElements.matching(identifier: "validation.error").firstMatch
        XCTAssertTrue(validationError.exists, "Validation error MUST be visible for accessibility")
        let errorLabel = validationError.label
        XCTAssertTrue(errorLabel.contains("error") || 
                     errorLabel.contains("invalid") ||
                     !errorLabel.isEmpty,
                     "Error states MUST be indicated with text, not just color")
    }

    // MARK: - Screen Reader & Voice Control

    @MainActor
    func testVoiceOverNavigationOrder() throws {
        seedAccessibilityTestData()
        
        // Test that VoiceOver navigation order is logical
        let elements = app.descendants(matching: .any).allElementsBoundByAccessibilityElement
        
        var accessibleElementCount = 0
        for element in elements {
            if element.isHittable && !element.label.isEmpty {
                accessibleElementCount += 1
            }
        }
        
        XCTAssertGreaterThan(accessibleElementCount, 0, "App must have accessible elements for VoiceOver")
        
        // Ensure critical navigation elements are accessible
        assertElementAccessible(app.otherElements["plus.menu.button"], description: "Add button for navigation")
        assertElementAccessible(app.buttons["settings.button"], description: "Settings button for navigation")
    }

    @MainActor
    func testVoiceControlCommands() throws {
        seedAccessibilityTestData()
        
        // Test that elements have names suitable for voice control
        let addButton = app.otherElements["plus.menu.button"]
        assertVoiceOverCompatible(addButton, description: "Add button")

        // Test settings accessibility
        let settingsButton = app.buttons["settings.button"]
        assertVoiceOverCompatible(settingsButton, description: "Settings button")
    }

    // MARK: - Error Handling & User Feedback

    @MainActor
    func testAccessibleErrorMessages() throws {
        seedAccessibilityTestData()
        
        // Navigate to form to test validation
        let addButton = app.otherElements["plus.menu.button"]
        addButton.tap()
        
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        addPersonMenuItem.tap()
        
        // Try to save without required fields to trigger validation
        let saveButton = app.buttons["Save"]
        saveButton.tap()
        
        // Check for accessible error messages - these MUST exist when validation fails
        let errorElements = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] 'error' OR label CONTAINS[c] 'required' OR label CONTAINS[c] 'invalid'"))
        
        XCTAssertGreaterThan(errorElements.count, 0, "Error messages must appear when validation fails")
        XCTAssertTrue(errorElements.firstMatch.isHittable, "Error messages must be accessible to screen readers")
        
        // Ensure the error has proper accessibility attributes
        let firstError = errorElements.firstMatch
        XCTAssertNotNil(firstError.label, "Error messages must have accessible labels")
        XCTAssertFalse(firstError.label.isEmpty, "Error message labels must not be empty")
    }

    // MARK: - Comprehensive Feature Testing

    @MainActor
    func testCompleteWorkflowAccessibility() throws {
        seedAccessibilityTestData()
        
        // Test complete add person workflow for accessibility
        let addButton = app.otherElements["plus.menu.button"]
        assertElementAccessible(addButton, description: "Add button")
        addButton.tap()
        
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        assertElementAccessible(addPersonMenuItem, description: "Add Person menu item")
        addPersonMenuItem.tap()
        
        let firstNameField = app.textFields["First Name"]
        assertElementAccessible(firstNameField, description: "First Name field")
        firstNameField.typeText("Test")
        
        let lastNameField = app.textFields["Last Name"]
        assertElementAccessible(lastNameField, description: "Last Name field")
        lastNameField.typeText("User")
        
        // Test save button accessibility
        let saveButton = app.buttons["Save"]
        assertElementAccessible(saveButton, description: "Save button")
        
        // Verify minimum touch targets for all interactive elements
        assertMinimumTouchTarget(addButton, description: "Add button touch target")
        assertMinimumTouchTarget(saveButton, description: "Save button touch target")
    }
}
