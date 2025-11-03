import XCTest

final class AddRelationshipFlowUITests: KnowYourTeamUITestBase {
    
    private func navigateToPerson(_ name: String) {
        let personCard = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", name)).firstMatch
        XCTAssertTrue(personCard.waitForExistence(timeout: 5), "Person card for \(name) should exist")
        personCard.tap()
    }
    
    private func openRelationshipsTabInEditMode() {
        app.buttons["profile.edit.button"].tap()
        
        let segmentedControl = app.segmentedControls.element
        segmentedControl.buttons["Relationships"].tap()
    }
    
    func testAddSpouseRelationshipWithAnniversary() throws {
        let uniqueName = "TestUser\(Int(Date().timeIntervalSince1970))"
        let personName = createUniqueUser(firstName: uniqueName, lastName: "TestLast", jobTitle: "QA Tester")
        
        navigateToPerson(personName)
        openRelationshipsTabInEditMode()
        
        app.buttons["Add Relationship"].tap()
        
        let relationshipNameField = app.textFields.matching(NSPredicate(format: "placeholderValue == 'Name'")).firstMatch
        XCTAssertTrue(relationshipNameField.waitForExistence(timeout: 5), "The new relationship's name text field did not appear.")
        
        relationshipNameField.tap()
        relationshipNameField.clearAndEnterText(text: "Jane Doe")
        
        // Type is spouse by default
        
        let setAnniversaryButton = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Set Anniversary'")).firstMatch
        XCTAssertTrue(setAnniversaryButton.waitForExistence(timeout: 3), "Set Anniversary button should exist for Spouse")
        setAnniversaryButton.tap()

        let setBirthdayButton = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Set Birthday'")).firstMatch
        XCTAssertTrue(setBirthdayButton.waitForExistence(timeout: 3), "Set Birthday button should exist")
        setBirthdayButton.tap()
        
        app.buttons["profile.edit.save"].tap()
        
        XCTAssertTrue(app.staticTexts["Jane Doe"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] 'Age'")).firstMatch.exists)
    }
    
    func testAddPartnerRelationshipWithAnniversary() throws {
        let uniqueName = "TestUser\(Int(Date().timeIntervalSince1970))"
        let personName = createUniqueUser(firstName: uniqueName, lastName: "TestLast", jobTitle: "QA Tester")
        
        navigateToPerson(personName)
        openRelationshipsTabInEditMode()
        
        app.buttons["Add Relationship"].tap()
        
        let relationshipNameField = app.textFields.matching(NSPredicate(format: "placeholderValue == 'Name'")).firstMatch
        XCTAssertTrue(relationshipNameField.waitForExistence(timeout: 5), "The new relationship's name text field did not appear.")
        
        relationshipNameField.tap()
        relationshipNameField.clearAndEnterText(text: "John Smith")
        
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Type'")).firstMatch.tap()
        app.buttons["Partner"].tap()
        
        let setAnniversaryButton = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Set Anniversary'")).firstMatch
        XCTAssertTrue(setAnniversaryButton.waitForExistence(timeout: 3), "Set Anniversary button should exist for Partner")
        setAnniversaryButton.tap()

        let setBirthdayButton = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Set Birthday'")).firstMatch
        XCTAssertTrue(setBirthdayButton.waitForExistence(timeout: 3), "Set Birthday button should exist")
        setBirthdayButton.tap()
        
        app.buttons["profile.edit.save"].tap()
        
        XCTAssertTrue(app.staticTexts["John Smith"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] 'Age'")).firstMatch.exists)
    }
    
    func testAddChildRelationshipWithoutAnniversary() throws {
        let uniqueName = "TestUser\(Int(Date().timeIntervalSince1970))"
        let personName = createUniqueUser(firstName: uniqueName, lastName: "TestLast", jobTitle: "QA Tester")
        
        navigateToPerson(personName)
        openRelationshipsTabInEditMode()
        
        app.buttons["Add Relationship"].tap()
        
        let relationshipNameField = app.textFields.matching(NSPredicate(format: "placeholderValue == 'Name'")).firstMatch
        XCTAssertTrue(relationshipNameField.waitForExistence(timeout: 5), "The new relationship's name text field did not appear.")
        
        relationshipNameField.tap()
        relationshipNameField.clearAndEnterText(text: "Junior")
        
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Type'")).firstMatch.tap()
        app.buttons["Son"].tap()
        
        let setAnniversaryButton = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Set Anniversary'")).firstMatch
        let setAnniversaryButtonDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: setAnniversaryButton)
        self.wait(for: [setAnniversaryButtonDisappeared], timeout: 5, enforceOrder: true)
        
        let setBirthdayButton = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Set Birthday'")).firstMatch
        XCTAssertTrue(setBirthdayButton.waitForExistence(timeout: 3), "Set Birthday button should exist")
        setBirthdayButton.tap()
        
        app.buttons["profile.edit.save"].tap()
        
        XCTAssertTrue(app.staticTexts["Junior"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] 'Age'")).firstMatch.exists)
    }
    
    func testAddOtherRelationshipWithoutAnniversary() throws {
        let uniqueName = "TestUser\(Int(Date().timeIntervalSince1970))"
        let personName = createUniqueUser(firstName: uniqueName, lastName: "TestLast", jobTitle: "QA Tester")
        
        navigateToPerson(personName)
        openRelationshipsTabInEditMode()
        
        app.buttons["Add Relationship"].tap()
        
        let relationshipNameField = app.textFields.matching(NSPredicate(format: "placeholderValue == 'Name'")).firstMatch
        XCTAssertTrue(relationshipNameField.waitForExistence(timeout: 5), "The new relationship's name text field did not appear.")
        
        relationshipNameField.tap()
        relationshipNameField.clearAndEnterText(text: "Buddy")
        
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Type'")).firstMatch.tap()
        app.buttons["Other"].tap()
        
        let customLabelField = app.textFields["Custom Label"]
        XCTAssertTrue(customLabelField.waitForExistence(timeout: 3), "Custom label field should appear for Other type")
        customLabelField.tap()
        customLabelField.typeText("Best Friend")
        
        let setAnniversaryButton = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Set Anniversary'")).firstMatch
        let setAnniversaryButtonDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: setAnniversaryButton)
        self.wait(for: [setAnniversaryButtonDisappeared], timeout: 5, enforceOrder: true)
        
        app.buttons["profile.edit.save"].tap()
        
        XCTAssertTrue(app.staticTexts["Buddy"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Best Friend"].waitForExistence(timeout: 5))
    }
    
    func testAddRelationshipAndCancel() throws {
        let uniqueName = "TestUser\(Int(Date().timeIntervalSince1970))"
        let personName = createUniqueUser(firstName: uniqueName, lastName: "TestLast", jobTitle: "QA Tester")
        
        navigateToPerson(personName)
        openRelationshipsTabInEditMode()
        
        app.buttons["Add Relationship"].tap()
        
        let relationshipNameField = app.textFields.matching(NSPredicate(format: "placeholderValue == 'Name'")).firstMatch
        XCTAssertTrue(relationshipNameField.waitForExistence(timeout: 5), "The new relationship's name text field did not appear.")
        
        relationshipNameField.tap()
        relationshipNameField.clearAndEnterText(text: "Will Be Canceled")
        
        app.buttons["profile.edit.cancel"].tap()
        
        // Handle discard changes dialog
        let discardButton = app.buttons["Discard Changes"]
        if discardButton.waitForExistence(timeout: 5) {
            discardButton.tap()
        }
        
        let canceledRelationshipDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: app.staticTexts["Will Be Canceled"])
        self.wait(for: [canceledRelationshipDisappeared], timeout: 5, enforceOrder: true)
    }
    
    func testDeleteRelationship() throws {
        let uniqueName = "TestUser\(Int(Date().timeIntervalSince1970))"
        let personName = createUniqueUser(firstName: uniqueName, lastName: "TestLast", jobTitle: "QA Tester")
        
        navigateToPerson(personName)
        openRelationshipsTabInEditMode()
        
        app.buttons["Add Relationship"].tap()
        
        let relationshipNameField = app.textFields.matching(NSPredicate(format: "placeholderValue == 'Name'")).firstMatch
        XCTAssertTrue(relationshipNameField.waitForExistence(timeout: 5), "The new relationship's name text field did not appear.")
        
        relationshipNameField.tap()
        relationshipNameField.clearAndEnterText(text: "To Be Deleted")
        
        app.buttons["profile.edit.save"].tap()
        
        XCTAssertTrue(app.staticTexts["To Be Deleted"].waitForExistence(timeout: 5))
        
        openRelationshipsTabInEditMode()
        
        let deleteButton = app.buttons["Trash"].firstMatch
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 3), "Delete button should exist")
        deleteButton.tap()
        
        app.buttons["profile.edit.save"].tap()
        
        let deletedRelationshipDisappeared = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: app.staticTexts["To Be Deleted"])
        self.wait(for: [deletedRelationshipDisappeared], timeout: 5, enforceOrder: true)
    }
}
