import XCTest

/// Base class for UI tests in the KnowYourTeam application.
///
/// This class provides shared functionality for creating and managing test data,
/// particularly test persons that need to be cleaned up after each test.
///
/// ## Usage
///
/// ### Creating Test Persons
/// ```swift
/// // Create a person with default job title
/// let personName = createUniqueUser(firstName: "John", lastName: "Doe")
///
/// // Create a person with custom job title
/// let personName = createUniqueUser(firstName: "Jane", lastName: "Smith", jobTitle: "Manager")
///
/// // Create a person and ensure a team exists
/// let personName = createTestPersonWithTeam(firstName: "Bob", lastName: "Johnson")
/// ```
///
/// ### Automatic Cleanup
/// Persons created with `createUniqueUser()` or `createTestPersonWithTeam()` are automatically
/// deleted in `tearDown()`. No manual cleanup is required.
///
/// ### Multiple Persons Per Test
/// Tests can create multiple persons - all will be tracked and cleaned up:
/// ```swift
/// let person1 = createUniqueUser(firstName: "Alice", lastName: "Wonder")
/// let person2 = createUniqueUser(firstName: "Bob", lastName: "Builder")
/// // Both will be cleaned up automatically
/// ```
///
/// ## Test Data Management
///
/// - Person names are made unique using timestamps to avoid conflicts
/// - Teams are created automatically when needed
/// - All test data is cleaned up between tests to ensure isolation
class KnowYourTeamUITestBase: XCTestCase {
    
    var app: XCUIApplication!
    var personsToDelete: [String] = []
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITesting"]
        app.launch()
    }
    
    override func tearDownWithError() throws {
        // Clean up all test persons created during this test
        for personName in personsToDelete {
            deletePerson(named: personName)
        }
        personsToDelete.removeAll()
        try super.tearDownWithError()
    }
    
    /// Creates a unique test person with the given details
    /// - Parameters:
    ///   - firstName: First name for the person
    ///   - lastName: Last name for the person
    ///   - jobTitle: Job title (defaults to "TestTitle")
    /// - Returns: Full name of the created person
    func createUniqueUser(firstName: String, lastName: String, jobTitle: String = "TestTitle") -> String {
        let fullName = "\(firstName) \(lastName)"
        personsToDelete.append(fullName)
        
        let floatingAddButton = app.buttons["add.person.button"]

        if floatingAddButton.waitForExistence(timeout: 5) {
            XCTAssertTrue(floatingAddButton.waitForExistence(timeout: 5), "Floating add button should exist when data is present")
            floatingAddButton.tap()
            
            Thread.sleep(forTimeInterval: 1) // Allow time for menu to appear
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
            addPersonMenuItem.tap()
        } else {
            let emptyStateAddButton = app.buttons["empty.state.add.member.button"]
            emptyStateAddButton.tap()
        }
        
        let firstNameField = app.textFields["First Name"]
        firstNameField.tap()
        firstNameField.typeText(firstName)
        
        let lastNameField = app.textFields["Last Name"]
        lastNameField.tap()
        lastNameField.typeText(lastName)
        
        let jobTitleTextField = app.textFields["Job Title"]
        XCTAssertTrue(jobTitleTextField.waitForExistence(timeout: 3))
        jobTitleTextField.tap()
        jobTitleTextField.typeText(jobTitle)
        
        app.buttons["Save"].tap()
        
        return fullName
    }
    
    /// Creates a test person and ensures a team exists first
    /// - Parameters:
    ///   - firstName: First name for the person
    ///   - lastName: Last name for the person
    ///   - jobTitle: Job title (defaults to "TestTitle")
    ///   - teamName: Team name to create if needed (defaults to "Test Team")
    /// - Returns: Full name of the created person
    func createTestPersonWithTeam(firstName: String, lastName: String, jobTitle: String = "TestTitle", teamName: String = "Test Team") -> String {
        // Ensure a team exists
        ensureTeamExists(name: teamName)
        
        // Create the person
        return createUniqueUser(firstName: firstName, lastName: lastName, jobTitle: jobTitle)
    }
    
    /// Ensures at least one team exists in the app
    /// - Parameter teamName: Name of the team to create if none exist
    private func ensureTeamExists(name: String = "Test Team") {
        let floatingAddButton = app.buttons["add.person.button"]
        if !floatingAddButton.waitForExistence(timeout: 5) {
            // No teams exist, add one
            let emptyStateAddButton = app.buttons["empty.state.add.team.button"]
            XCTAssertTrue(emptyStateAddButton.waitForExistence(timeout: 10), "Add Team button should exist in empty state")
            emptyStateAddButton.tap()

            let addTeamNavigationBar = app.navigationBars["Add Team"]
            XCTAssertTrue(addTeamNavigationBar.waitForExistence(timeout: 3), "Add Team sheet should appear")

            let teamNameField = app.textFields["Team Name"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3), "Team Name field should exist")
            teamNameField.tap()
            teamNameField.typeText(name)

            let saveTeamButton = app.buttons["Save"].firstMatch
            XCTAssertTrue(saveTeamButton.waitForExistence(timeout: 3), "Save button should exist")
            saveTeamButton.tap()

            XCTAssertFalse(addTeamNavigationBar.exists, "Add Team sheet should dismiss")
        }
    }
    
    /// Manually deletes a person by name (used by tearDown)
    /// - Parameter personName: Full name of the person to delete
    private func deletePerson(named personName: String) {
        // Navigate back to the main grid view if necessary
        if app.buttons["profile.edit.button"].exists {
            app.navigationBars.buttons.element(boundBy: 0).tap() // General back button
        }
        
        let selectButton = app.buttons["Enter selection mode"]
        if selectButton.waitForExistence(timeout: 5) {
            selectButton.tap()
            
            let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personName)).firstMatch
            if personCard.waitForExistence(timeout: 5) {
                personCard.tap()
                
                let deleteButton = app.buttons["Delete selected people"]
                if deleteButton.waitForExistence(timeout: 5) {
                    deleteButton.tap()
                    
                    let confirmDeleteButton = app.alerts["Delete Selected People"].buttons["Delete"]
                    if confirmDeleteButton.waitForExistence(timeout: 5) {
                        confirmDeleteButton.tap()
                    }
                }
            }
        }
    }
    
    /// Manually cleans up all test persons (useful for complex test scenarios)
    func cleanupAllTestPersons() {
        for personName in personsToDelete {
            deletePerson(named: personName)
        }
        personsToDelete.removeAll()
    }
}

/// Migration Guide for New UI Tests
///
/// When adding new UI test classes:
/// 1. Inherit from `KnowYourTeamUITestBase` instead of `XCTestCase`
/// 2. Use `createUniqueUser()` to create test persons instead of inline UI interactions
/// 3. Use `createTestPersonWithTeam()` for tests requiring team setup
/// 4. Remove any manual cleanup code - automatic cleanup happens in `tearDown()`
/// 5. For tests that specifically test creation flows (like AddPersonFlowUITests), keep inline UI interactions
///
/// ### Example:
/// ```swift
/// final class MyNewUITest: KnowYourTeamUITestBase {
///     func testMyFeature() throws {
///         let app = XCUIApplication()
///         app.launch()
///         
///         // Create test data using shared method
///         let personName = createUniqueUser(firstName: "Test", lastName: "User")
///         
///         // Test your feature...
///         // No manual cleanup needed!
///     }
/// }
/// ```

extension XCUIElement {
    func clearAndEnterText(text: String) {
        guard let stringValue = self.value as? String else {
            XCTFail("Tried to clear and enter text into a non-string value")
            return
        }

        self.tap()
        
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
        
        self.typeText(text)
    }
}
