import XCTest

final class PersonProfileViewUITests: KnowYourTeamUITestBase {

    var testTeamName: String?

    override func tearDownWithError() throws {
        if let teamName = testTeamName {
            deleteTeam(named: teamName)
        }
        try super.tearDownWithError()
    }

    func testPersonProfileLoadsAndDisplaysCorrectly() throws {
        let personName = createUniqueTestPerson(firstName: "Profile", lastName: "View", jobTitle: "Lead Tester")
        navigate(to: .personProfile(name: personName))

        // Verify the person's name and job title are displayed
        XCTAssertTrue(app.staticTexts[personName].waitForExistence(timeout: UITestTimeout.standard))
        XCTAssertTrue(app.staticTexts["Lead Tester"].waitForExistence(timeout: UITestTimeout.standard))
    }

    func testShareButtonIsPresent() throws {
        let personName = createUniqueTestPerson()
        navigate(to: .personProfile(name: personName))

        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: UITestTimeout.standard), "Share Profile button should exist in person profile view")
    }

    func testTabNavigation() throws {
        let personName = createUniqueTestPerson()
        navigate(to: .personProfile(name: personName))

        let overviewTab = app.buttons["profile.tab.overview"]
        XCTAssertTrue(overviewTab.waitForExistence(timeout: UITestTimeout.standard), "Overview tab should exist")

        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: UITestTimeout.standard), "Teams tab should exist")
        teamsTab.tap()
        XCTAssertTrue(app.staticTexts["No Team History"].waitForExistence(timeout: UITestTimeout.standard), "No Team message should be visible")
        
        let relationshipsTab = app.buttons["profile.tab.relationships"]
        XCTAssertTrue(relationshipsTab.waitForExistence(timeout: UITestTimeout.standard), "Relationships tab should exist")
        relationshipsTab.tap()
        XCTAssertTrue(app.staticTexts["No Relationships"].waitForExistence(timeout: UITestTimeout.standard), "No Relationships message should be visible")

        let employmentTab = app.buttons["profile.tab.employment"]
        XCTAssertTrue(employmentTab.waitForExistence(timeout: UITestTimeout.standard), "Employment tab should exist")
        employmentTab.tap()
        XCTAssertTrue(app.staticTexts["No Employment History"].waitForExistence(timeout: UITestTimeout.standard), "No Employment History message should be visible")

        let activityTab = app.buttons["profile.tab.activity"]
        XCTAssertTrue(activityTab.waitForExistence(timeout: UITestTimeout.standard), "Activity tab should exist")
        activityTab.tap()
        XCTAssertTrue(app.staticTexts["No Activity"].waitForExistence(timeout: UITestTimeout.standard), "No Activity message should be visible")
    }

    func testShareProfileAction() throws {
        let personName = createUniqueTestPerson()
        navigate(to: .personProfile(name: personName))

        let shareButton = app.buttons["profile.share.button"]
        XCTAssertTrue(shareButton.waitForExistence(timeout: UITestTimeout.standard), "Share button should exist")
        shareButton.tap()

        #if os(iOS)
        XCTAssertTrue(app.otherElements["share.export.root"].firstMatch.exists, "ShareExportView root should exist after navigation")
        
        //dismiss the export view
        let dismiss = app.buttons["Done"].firstMatch
        XCTAssertTrue(dismiss.exists, "Dismiss button should exist")
        dismiss.tap()
        
        #elseif os(macOS)
        // On macOS, the share action opens a standard sharing service menu.
        // We can check if the menu appears.
        let shareMenu = app.menus.firstMatch
        XCTAssertTrue(shareMenu.waitForExistence(timeout: UITestTimeout.standard), "Share menu should appear on macOS")
        #endif
    }

    func testTeamMembershipIsReflectedInProfile() throws {
        let teamName = createUniqueTestTeam()
        self.testTeamName = teamName
        let personName = createUniqueTestPerson()
        addPersonToTeam(personName: personName, teamName: teamName)

        navigate(to: .personProfile(name: personName))

        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: UITestTimeout.standard), "Teams tab should exist")
        teamsTab.tap()

        XCTAssertTrue(app.staticTexts[teamName].waitForExistence(timeout: UITestTimeout.standard), "Team name should be listed in the person's profile")
    }

    func testArchivedTeamMembershipIsShownInHistory() throws {
        let teamName = createUniqueTestTeam()
        self.testTeamName = teamName

        let personName = createUniqueTestPerson(firstName: "ArchiveTest", jobTitle: "Historian")
        addPersonToTeam(personName: personName, teamName: teamName)

        // Archive the team, which moves the membership to history
        let _ = archiveTeam(named: teamName)

        navigate(to: .teamGrid)
        navigate(to: .personProfile(name: personName))

        let teamsTab = app.buttons["profile.tab.teams"]
        XCTAssertTrue(teamsTab.waitForExistence(timeout: UITestTimeout.standard))
        teamsTab.tap()

        let archivedTeamsTitle = app.staticTexts["profile.section.teams"].firstMatch
        XCTAssertTrue(archivedTeamsTitle.waitForExistence(timeout: UITestTimeout.standard), "Archived team section should appear in person's team history")

        let archivedTeamRow = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName)).firstMatch
        XCTAssertTrue(archivedTeamRow.exists, "Archived team should be visible in person's team history")
    }
}
