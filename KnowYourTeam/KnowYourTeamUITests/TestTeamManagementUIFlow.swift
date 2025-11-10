import XCTest

class TeamManagementUIFlow: KnowYourTeamUITestBase {
        
    func testMultipleTeamsArchiveAndRestore() throws {
        let teamName1 = createUniqueTestTeam(baseName: "ArchiveMultiple1")
        let teamName2 = createUniqueTestTeam(baseName: "ArchiveMultiple2")
                
        // Archive both teams
        let teamId1 = archiveTeam(named: teamName1)
        let _ = archiveTeam(named: teamName2)
        
        // Restore only the first team
        navigate(to: .archivedTeams)
                
        let archivedTeamsNavigationBar = app.navigationBars["Archived Teams"]
        XCTAssertTrue(archivedTeamsNavigationBar.waitForExistence(timeout: UITestTimeout.standard), "Archived Teams sheet should open")
        
        let archivedTeamText1 = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName1)).firstMatch
        XCTAssertTrue(archivedTeamText1.waitForExistence(timeout: UITestTimeout.standard), "Archived team \(teamName1) should be visible")
        
        let archivedTeamText2 = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName2)).firstMatch
        XCTAssertTrue(archivedTeamText2.waitForExistence(timeout: UITestTimeout.standard), "Archived team \(teamName2) should be visible")
            
        let team1RestoreButton = app.buttons.matching(NSPredicate(format: "identifier CONTAINS[c] %@", teamId1)).firstMatch
        XCTAssertTrue(team1RestoreButton.waitForExistence(timeout: 5), "Restore button for an archived team should exist")
        team1RestoreButton.tap()
        
        let restoreButton1 = app.buttons["Restore"].firstMatch
        XCTAssertTrue(restoreButton1.waitForExistence(timeout: 5), "A 'Restore' button should exist for an archived team.")
        restoreButton1.tap()
                
        navigate(to: .teamGrid)
        
        let team1PillButton = app.buttons[teamName1].firstMatch
        XCTAssertTrue(team1PillButton.waitForExistence(timeout: 5), "The team button with the dynamic name should exist.")
        
        // Verify second team is still archived
        navigate(to: .archivedTeams)
        let stillArchivedTeam2 = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", teamName2)).firstMatch
        XCTAssertTrue(stillArchivedTeam2.waitForExistence(timeout: 5), "Non-restored team should remain archived")
        
        navigate(to: .teamGrid)
    }
    
//    override func tearDownWithError() throws {
//        // Custom cleanup for multiple teams test to ensure both teams are properly deleted
//        do {
//            // First try standard cleanup
//            try super.tearDownWithError()
//        } catch {
//            print("Standard cleanup failed: \(error)")
//            // Continue with custom cleanup even if standard cleanup fails
//        }
//        
//        // Force cleanup of specific teams that might be left from this test
//        let possibleTeamNames = [
//            "ArchiveMultiple1", "ArchiveMultiple2"
//        ]
//        
//        for baseName in possibleTeamNames {
//            // Try to find and delete any team with this base name
//            let teamPill = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", baseName)).firstMatch
//            if teamPill.waitForExistence(timeout: 1) {
//                // Team exists, try to delete it
//                do {
//                    // Try archiving first
//                    teamPill.tap()
//                    let editButton = app.buttons["team.management.edit.button"]
//                    if editButton.waitForExistence(timeout: 1) {
//                        editButton.tap()
//                        let archiveButton = app.buttons["team.management.archive.button"]
//                        if archiveButton.waitForExistence(timeout: 1) {
//                            archiveButton.tap()
//                            let archiveAlert = app.alerts["Archive Team?"]
//                            if archiveAlert.waitForExistence(timeout: 1) {
//                                let confirmArchive = archiveAlert.buttons["Archive"]
//                                confirmArchive.tap()
//                            }
//                        }
//                    }
//                    
//                    // Now delete from archived teams
//                    navigate(to: .archivedTeams)
//                    let archivedTeamsNavigationBar = app.navigationBars["Archived Teams"]
//                    if archivedTeamsNavigationBar.waitForExistence(timeout: 1) {
//                        let archivedTeamText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", baseName)).firstMatch
//                        if archivedTeamText.waitForExistence(timeout: 1) {
//                            archivedTeamText.tap()
//                            let deleteButton = app.buttons["Delete Forever"]
//                            if deleteButton.waitForExistence(timeout: 1) {
//                                deleteButton.tap()
//                                let deleteAlert = app.alerts["Permanently Delete Team"]
//                                if deleteAlert.waitForExistence(timeout: 1) {
//                                    let confirmDelete = deleteAlert.buttons["Delete Forever"]
//                                    confirmDelete.tap()
//                                }
//                            }
//                        }
//                        archivedTeamsNavigationBar.buttons["Done"].tap()
//                        app.navigationBars.buttons.element(boundBy: 0).tap()
//                    }
//                } catch {
//                    print("Failed to delete team \(baseName): \(error)")
//                }
//            }
//            
//            // Also check archived teams directly
//            navigate(to: .archivedTeams)
//            let archivedTeamsNavigationBar = app.navigationBars["Archived Teams"]
//            if archivedTeamsNavigationBar.waitForExistence(timeout: 1) {
//                let archivedTeamText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", baseName)).firstMatch
//                if archivedTeamText.waitForExistence(timeout: 1) {
//                    archivedTeamText.tap()
//                    let deleteButton = app.buttons["Delete Forever"]
//                    if deleteButton.waitForExistence(timeout: 1) {
//                        deleteButton.tap()
//                        let deleteAlert = app.alerts["Permanently Delete Team"]
//                        if deleteAlert.waitForExistence(timeout: 1) {
//                            let confirmDelete = deleteAlert.buttons["Delete Forever"]
//                            confirmDelete.tap()
//                        }
//                    }
//                }
//                archivedTeamsNavigationBar.buttons["Done"].tap()
//                app.navigationBars.buttons.element(boundBy: 0).tap()
//            }
//            
//            navigate(to: .teamGrid)
//        }
//    }
}
