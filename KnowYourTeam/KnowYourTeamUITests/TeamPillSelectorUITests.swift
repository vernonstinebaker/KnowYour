import XCTest

final class TeamPillSelectorUITests: KnowYourTeamUITestBase {

    func testTeamPillSelector() throws {
        // 1. Create a new team with a unique name
        let teamName = createUniqueTestTeam(baseName: "SelectorTest")

        // 2. Use the teamPill(named:) method to find the newly created team pill
        let newTeamPill = findTeamPill(named: teamName)

        // 3. Assert that the team pill exists
        XCTAssertTrue(newTeamPill.waitForExistence(timeout: UITestTimeout.standard), "The team pill for '\(teamName)' should exist.")

        // The cleanup is handled automatically in tearDown
    }
}
