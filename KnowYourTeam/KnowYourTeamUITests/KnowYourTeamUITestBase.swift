import XCTest

class KnowYourTeamUITestBase: XCTestCase {
    
    var app: XCUIApplication!
    var personNameToDelete: String?
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITesting"]
        app.launch()
    }
    
    override func tearDownWithError() throws {
        if let personNameToDelete {
            // Navigate back to the main grid view if necessary
            if app.buttons["profile.edit.button"].exists {
                app.navigationBars.buttons.element(boundBy: 0).tap() // General back button
            }
            
            let selectButton = app.buttons["Enter selection mode"]
            if selectButton.waitForExistence(timeout: 5) {
                selectButton.tap()
                
                let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", personNameToDelete)).firstMatch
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
        try super.tearDownWithError()
    }
    
    func createUniqueUser(firstName: String, lastName: String, jobTitle: String) -> String {
        let fullName = "\(firstName) \(lastName)"
        personNameToDelete = fullName
        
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
}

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
