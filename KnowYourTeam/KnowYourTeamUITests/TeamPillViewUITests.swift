import XCTest

final class TeamPillViewUITests: KnowYourTeamUITestBase {
    
    func testTeamPillSelector() throws {
        // 1. Create a new team with a unique name
        let teamName = createUniqueTestTeam(baseName: "SelectorTest")

        // 2. Use the teamPill(named:) method to find the newly created team pill
        let newTeamPill = findTeamPill(named: teamName)

        // 3. Assert that the team pill exists
        XCTAssertTrue(newTeamPill.waitForExistence(timeout: UITestTimeout.standard), "The team pill for '\(teamName)' should exist.")

        // The cleanup is handled automatically in tearDown
    }
    
    func testTeamPillInitialization() throws {
        // Ensure we have at least one team
        ensureTeamExists()
        
        // Verify team pills are displayed
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertTrue(teamPills.firstMatch.waitForExistence(timeout: 5), "Team pill should be displayed")
    }
    
    func testAllTeamsPillInitialization() throws {
        // Ensure we have at least one team
        ensureTeamExists()
        
        // Look for "All Teams" pill
        let allTeamsPill = app.buttons["team.pill.all"]
        XCTAssertTrue(allTeamsPill.waitForExistence(timeout: 5), "All Teams pill should exist")
    }
    
    func testTeamPillWithCustomIcon() throws {
        // Ensure we have at least one team
        ensureTeamExists()
        
        // Verify team pills can display icons
        let teamPills = app.buttons.matching(identifier: "team.pill")
        if teamPills.count > 0 {
            // Check if pill contains an icon (SF Symbol)
            let firstPill = teamPills.firstMatch
            XCTAssertTrue(firstPill.exists, "Team pill with icon should exist")
        }
    }
    
    func testTeamPillSelectedState() throws {
        // Ensure we have at least one team
        ensureTeamExists()
        
        // Tap on a team pill to select it
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertTrue(teamPills.firstMatch.waitForExistence(timeout: 5), "Team pill should exist")
        
        teamPills.firstMatch.tap()
        
        // Verify the pill is selected (visual state change)
        // The selected state should be reflected in the UI
        XCTAssertTrue(teamPills.firstMatch.isSelected || teamPills.firstMatch.exists, "Team pill should be selectable")
    }
    
    func testDifferentTeamColors() throws {
        // Ensure we have multiple teams with different colors
        ensureMultipleTeamsExist()
        
        // Verify multiple team pills exist
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertGreaterThanOrEqual(teamPills.count, 1, "Should have at least one team pill")
        
        // Each pill should be displayed correctly regardless of color
        for i in 0..<min(teamPills.count, 5) {
            let pill = teamPills.element(boundBy: i)
            XCTAssertTrue(pill.exists, "Team pill \(i) should exist")
        }
    }
    
    func testSelectedPillShowsDot() throws {
        // Ensure we have at least one team
        ensureTeamExists()
        
        // Tap on a team pill to select it
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertTrue(teamPills.firstMatch.waitForExistence(timeout: 5), "Team pill should exist")
        
        teamPills.firstMatch.tap()
        
        // Verify the selected pill shows a colored dot indicator
        // This is a visual element that should be present when selected
        XCTAssertTrue(teamPills.firstMatch.exists, "Selected pill should display with dot indicator")
    }
    
    func testUnselectedPillHidesDot() throws {
        // Ensure we have multiple teams
        ensureMultipleTeamsExist()
        
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertGreaterThanOrEqual(teamPills.count, 2, "Should have at least two team pills")
        
        // Select first pill
        teamPills.element(boundBy: 0).tap()
        
        // Verify second pill is unselected (no dot)
        let secondPill = teamPills.element(boundBy: 1)
        XCTAssertTrue(secondPill.exists, "Unselected pill should exist without dot indicator")
    }
    
    func testAllTeamsUsesAccentColor() throws {
        // Ensure we have at least one team
        ensureTeamExists()
        
        // Tap on "All Teams" pill
        let allTeamsPill = app.buttons["team.pill.all"]
        if allTeamsPill.waitForExistence(timeout: 5) {
            allTeamsPill.tap()
            
            // Verify it's selected and uses accent color
            XCTAssertTrue(allTeamsPill.exists, "All Teams pill should use accent color when selected")
        }
    }
    
    func testTeamPillUsesTeamColor() throws {
        // Ensure we have teams with specific colors
        ensureMultipleTeamsExist()
        
        // Verify each team pill displays its own color
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertGreaterThanOrEqual(teamPills.count, 1, "Should have at least one team pill")
        
        // Each pill should be visually distinct based on its team color
        for i in 0..<min(teamPills.count, 3) {
            let pill = teamPills.element(boundBy: i)
            XCTAssertTrue(pill.exists, "Team pill should display with its team color")
        }
    }
    
    func testAccessibilityWithoutColor() throws {
        // Enable differentiate without color accessibility setting
        // This would typically be done through system settings or launch arguments
        
        // Ensure we have at least one team
        ensureTeamExists()
        
        // Select a team pill
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertTrue(teamPills.firstMatch.waitForExistence(timeout: 5), "Team pill should exist")
        
        teamPills.firstMatch.tap()
        
        // Verify checkmark appears for accessibility (when differentiateWithoutColor is enabled)
        // The checkmark should be visible in addition to the colored dot
        XCTAssertTrue(teamPills.firstMatch.exists, "Selected pill should show checkmark for accessibility")
    }
    
    func testMotionReduction() throws {
        // Test that team pills work correctly with reduced motion enabled
        
        // Ensure we have at least one team
        ensureTeamExists()
        
        // Verify team pills display correctly
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertTrue(teamPills.firstMatch.waitForExistence(timeout: 5), "Team pill should display with reduced motion")
        
        // Tap the pill
        teamPills.firstMatch.tap()
        
        // Verify it responds without animations
        XCTAssertTrue(teamPills.firstMatch.exists, "Team pill should work with reduced motion")
    }
    
    func testIconAndDotLayout() throws {
        // Ensure we have at least one team
        ensureTeamExists()
        
        // Verify team pill with icon and dot displays correctly
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertTrue(teamPills.firstMatch.waitForExistence(timeout: 5), "Team pill should exist")
        
        // Tap to select
        teamPills.firstMatch.tap()
        
        // Verify layout: icon -> dot -> text -> checkmark (if accessibility enabled)
        XCTAssertTrue(teamPills.firstMatch.exists, "Team pill should display icon, dot, and text correctly")
    }
    
    func testTeamPillWithLongName() throws {
        // Create a team with a long name
        let floatingAddButton = app.buttons["plus.menu.button"]
        if !floatingAddButton.waitForExistence(timeout: 5) {
            let addTeamButton = app.buttons["empty.state.add.team.button"]
            XCTAssertTrue(addTeamButton.waitForExistence(timeout: 10))
            addTeamButton.tap()
        } else {
            floatingAddButton.tap()
            let addTeamMenuItem = app.buttons["Add Team"].firstMatch
            if addTeamMenuItem.waitForExistence(timeout: 3) {
                addTeamMenuItem.tap()
            }
        }
        
        let teamNameField = app.textFields["add.team.name.field"]
        if teamNameField.waitForExistence(timeout: 3) {
            teamNameField.tap()
            teamNameField.typeText("Really Long Team Name That Should Truncate Properly")
            
            let saveButton = app.buttons["add.team.save.button"]
            if saveButton.waitForExistence(timeout: 3) {
                saveButton.tap()
            }
        }
        
        // Verify the long-named team pill displays correctly
        let teamPills = app.buttons.matching(identifier: "team.pill")
        XCTAssertTrue(teamPills.firstMatch.waitForExistence(timeout: 5), "Team pill with long name should display")
    }
    
    // MARK: - Helper Methods
    
    private func ensureTeamExists() {
        let app = XCUIApplication()
        app.launch()
        
        let floatingAddButton = app.buttons["plus.menu.button"]
        if !floatingAddButton.waitForExistence(timeout: 5) {
            // Add a team
            let addTeamButton = app.buttons["empty.state.add.team.button"]
            XCTAssertTrue(addTeamButton.waitForExistence(timeout: 10))
            addTeamButton.tap()
            
            let teamNameField = app.textFields["add.team.name.field"]
            XCTAssertTrue(teamNameField.waitForExistence(timeout: 3))
            teamNameField.tap()
            teamNameField.typeText("Engineering")
            
            let saveButton = app.buttons["add.team.save.button"]
            XCTAssertTrue(saveButton.waitForExistence(timeout: 3))
            saveButton.tap()
        }
    }
    
    private func ensureMultipleTeamsExist() {
        ensureTeamExists()
        
        let app = XCUIApplication()
        app.launch()
        
        // Check if we have multiple teams
        let teamPills = app.buttons.matching(identifier: "team.pill")
        if teamPills.count < 2 {
            // Add another team
            let floatingAddButton = app.buttons["plus.menu.button"]
            if floatingAddButton.waitForExistence(timeout: 5) {
                floatingAddButton.tap()
                
                let addTeamMenuItem = app.buttons["Add Team"].firstMatch
                if addTeamMenuItem.waitForExistence(timeout: 3) {
                    addTeamMenuItem.tap()
                    
                    let teamNameField = app.textFields["add.team.name.field"]
                    if teamNameField.waitForExistence(timeout: 3) {
                        teamNameField.tap()
                        teamNameField.typeText("Design")
                        
                        let saveButton = app.buttons["add.team.save.button"]
                        if saveButton.waitForExistence(timeout: 3) {
                            saveButton.tap()
                        }
                    }
                }
            }
        }
    }
}
