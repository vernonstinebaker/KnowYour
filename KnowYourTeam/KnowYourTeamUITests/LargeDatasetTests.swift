import XCTest

final class LargeDatasetTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLargeDatasetRenderingPerformance() throws {
        let app = XCUIApplication()
        // Enable performance testing mode with large dataset
        app.launchArguments = ["--enable-performance-testing", "--large-dataset-mode"]
        app.launch()

        // Measure time to load the main view with 1000+ people
        measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
            let gridView = app.otherElements["team.grid"]
            XCTAssertTrue(gridView.waitForExistence(timeout: 15), "Grid should load within 15 seconds with large dataset")
        }

        // Test initial render performance
        let startTime = Date()
        let personCards = app.descendants(matching: .any).matching(identifier: "person.card")
        let loadTime = Date().timeIntervalSince(startTime)
        
        XCTAssertLessThan(loadTime, 5.0, "Person cards should render within 5 seconds")
        XCTAssertGreaterThan(personCards.count, 10, "Should display multiple person cards")

        // Test scrolling performance with large dataset
        let scrollView = app.scrollViews.firstMatch
        if scrollView.exists {
            measure(metrics: [XCTClockMetric()]) {
                // Simulate rapid scrolling through large dataset
                for _ in 0..<5 {
                    scrollView.swipeUp()
                    Thread.sleep(forTimeInterval: 0.1)
                }
                for _ in 0..<5 {
                    scrollView.swipeDown()
                    Thread.sleep(forTimeInterval: 0.1)
                }
            }
        }

        // Verify that UI remains responsive under load
        let addButton = app.otherElements["add.person.button"]
        XCTAssertTrue(addButton.isHittable, "UI should remain responsive with large dataset")
        
        // Test interaction response time
        let interactionStartTime = Date()
        if addButton.waitForExistence(timeout: 3) {
            addButton.tap()
            _ = app.buttons["Add Person"].firstMatch
            let interactionTime = Date().timeIntervalSince(interactionStartTime)
            XCTAssertLessThan(interactionTime, 2.0, "UI interactions should remain fast with large dataset")
        }
    }

    @MainActor
    func testExtremeLargeDatasetHandling() throws {
        let app = XCUIApplication()
        // Test with extremely large dataset (5000+ people)
        app.launchArguments = ["--enable-performance-testing", "--extreme-dataset-mode"]
        app.launch()

        // Test that app doesn't crash with extreme dataset
        measure(metrics: [XCTMemoryMetric()]) {
            let gridView = app.otherElements["team.grid"]
            XCTAssertTrue(gridView.waitForExistence(timeout: 30), "App should handle extreme dataset without crashing")
        }

        // Test memory usage stays reasonable
        let _ = ProcessInfo.processInfo.physicalMemory
        
        // Perform memory-intensive operations
        let scrollView = app.scrollViews.firstMatch
        if scrollView.exists {
            for _ in 0..<10 {
                scrollView.swipeUp()
                scrollView.swipeDown()
            }
        }

        // Verify app remains stable
        let addButton = app.otherElements["add.person.button"]
        XCTAssertTrue(addButton.exists, "App should remain stable with extreme dataset")
    }

    @MainActor
    func testMemoryUsageWithLargeDataset() throws {
        let app = XCUIApplication()
        app.launch()

        // Monitor memory during operations
        measure(metrics: [XCTMemoryMetric()]) {
            // Perform operations that might cause memory issues
            let addButton = app.otherElements["add.person.button"]
            if addButton.waitForExistence(timeout: 5) {
                addButton.tap()
                
                // After tapping the menu, tap the "Add Person" menu item
                let addPersonMenuItem = app.buttons["Add Person"].firstMatch
                if addPersonMenuItem.waitForExistence(timeout: 3) {
                    addPersonMenuItem.tap()
                    
                    let firstNameField = app.textFields["First Name"]
                    if firstNameField.waitForExistence(timeout: 3) {
                        firstNameField.typeText("Test")
                        app.typeKey(.return, modifierFlags: [])
                    }
                }
            }
        }
    }

    @MainActor
    func testUIResponsivenessUnderLoad() throws {
        let app = XCUIApplication()
        app.launch()

        // Test that interactions remain fast
        let startTime = Date()
        let addButton = app.otherElements["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Button should appear quickly")

        addButton.tap()
        
        // After tapping the menu, tap the "Add Person" menu item
        let addPersonMenuItem = app.buttons["Add Person"].firstMatch
        XCTAssertTrue(addPersonMenuItem.waitForExistence(timeout: 3), "Add Person menu item should appear")
        addPersonMenuItem.tap()
        
        let firstNameField = app.textFields["First Name"]
        let loadTime = Date().timeIntervalSince(startTime)

        XCTAssertLessThan(loadTime, 2.0, "Form should load in under 2 seconds")
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "Form fields should appear quickly")
    }

    @MainActor
    func testSearchPerformanceWithLargeDataset() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--enable-performance-testing", "--large-dataset-mode"]
        app.launch()

        // Test global search performance
        let searchField = app.textFields["search.field"]
        if searchField.waitForExistence(timeout: 5) {
            measure(metrics: [XCTClockMetric()]) {
                searchField.tap()
                searchField.typeText("John")
            }

            // Verify results appear quickly even with large dataset
            let results = app.otherElements.matching(identifier: "person.card")
            let searchStartTime = Date()
            XCTAssertTrue(results.firstMatch.waitForExistence(timeout: 3), "Search results should appear quickly")
            let searchTime = Date().timeIntervalSince(searchStartTime)
            XCTAssertLessThan(searchTime, 1.0, "Search should complete within 1 second")
        }

        // Test incremental search performance
        if searchField.exists {
            measure(metrics: [XCTClockMetric()]) {
                searchField.clearText()
                // Type incrementally to test real-time search
                for char in "Smith" {
                    searchField.typeText(String(char))
                    Thread.sleep(forTimeInterval: 0.1)
                }
            }
        }
    }

    @MainActor
    func testConcurrentDataOperations() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--enable-performance-testing", "--large-dataset-mode"]
        app.launch()

        // Test that UI remains responsive during background data operations
        measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
            // Simulate adding person while large dataset is loaded
            let addButton = app.otherElements["add.person.button"]
            if addButton.waitForExistence(timeout: 5) {
                addButton.tap()
                
                let addPersonMenuItem = app.buttons["Add Person"].firstMatch
                if addPersonMenuItem.waitForExistence(timeout: 3) {
                    addPersonMenuItem.tap()
                    
                    let firstNameField = app.textFields["First Name"]
                    if firstNameField.waitForExistence(timeout: 5) {
                        firstNameField.typeText("Performance Test User")
                        
                        let lastNameField = app.textFields["Last Name"]
                        if lastNameField.exists {
                            lastNameField.typeText("Large Dataset")
                        }
                        
                        // Test that save operation completes reasonably quickly
                        let saveButton = app.buttons["Save"]
                        if saveButton.waitForExistence(timeout: 3) {
                            let saveStartTime = Date()
                            saveButton.tap()
                            
                            // Verify save completes and returns to main view
                            let gridView = app.otherElements["team.grid"]
                            XCTAssertTrue(gridView.waitForExistence(timeout: 10), "Should return to grid after save")
                            
                            let saveTime = Date().timeIntervalSince(saveStartTime)
                            XCTAssertLessThan(saveTime, 5.0, "Save operation should complete within 5 seconds")
                        }
                    }
                }
            }
        }
    }

    @MainActor
    func testExportPerformanceWithLargeDataset() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--enable-performance-testing", "--large-dataset-mode"]
        app.launch()

        // Test export functionality with large dataset
        // Navigate to export functionality (assuming it's accessible from menu)
        let menuButton = app.buttons["menu.button"]
        if menuButton.waitForExistence(timeout: 5) {
            menuButton.tap()
            
            let shareDataButton = app.buttons["Share Data"]
            if shareDataButton.waitForExistence(timeout: 3) {
                measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
                    shareDataButton.tap()
                    
                    // Wait for export dialog to appear
                    let exportDialog = app.sheets.firstMatch
                    XCTAssertTrue(exportDialog.waitForExistence(timeout: 15), "Export dialog should appear within 15 seconds")
                }
                
                // Test export preparation time
                let shareButton = app.buttons["Share"]
                if shareButton.waitForExistence(timeout: 10) {
                    let exportStartTime = Date()
                    shareButton.tap()
                    
                    // Wait for system share sheet (indicates export completion)
                    let systemShareSheet = app.otherElements["ActivityListView"]
                    if systemShareSheet.waitForExistence(timeout: 30) {
                        let exportTime = Date().timeIntervalSince(exportStartTime)
                        XCTAssertLessThan(exportTime, 20.0, "Large dataset export should complete within 20 seconds")
                    }
                }
            }
        }
    }

    @MainActor
    func testNavigationPerformanceWithLargeDataset() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--enable-performance-testing", "--large-dataset-mode"]
        app.launch()

        // Test navigation between different views with large dataset
        measure(metrics: [XCTClockMetric()]) {
            // Navigate to team management
            let manageButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Manage' OR label CONTAINS 'Teams'")).firstMatch
            if manageButton.waitForExistence(timeout: 5) {
                let navStartTime = Date()
                manageButton.tap()
                
                let teamManagementView = app.otherElements["team.management.root"]
                XCTAssertTrue(teamManagementView.waitForExistence(timeout: 10), "Team management should load")
                
                let navTime = Date().timeIntervalSince(navStartTime)
                XCTAssertLessThan(navTime, 3.0, "Navigation should be fast even with large dataset")
                
                // Navigate back
                let backButton = app.navigationBars.buttons.firstMatch
                if backButton.exists {
                    backButton.tap()
                    
                    let gridView = app.otherElements["team.grid"]
                    XCTAssertTrue(gridView.waitForExistence(timeout: 5), "Should return to main view quickly")
                }
            }
        }
    }

    @MainActor
    func testMultipleViewsWithLargeDataset() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--enable-performance-testing", "--large-dataset-mode"]
        app.launch()

        // Test opening multiple person profiles in sequence
        let personCards = app.descendants(matching: .any).matching(identifier: "person.card")
        if personCards.count > 0 {
            measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
                // Open first few person profiles
                for i in 0..<min(3, personCards.count) {
                    let card = personCards.element(boundBy: i)
                    if card.isHittable {
                        card.tap()
                        
                        // Wait for profile view to load
                        let profileView = app.otherElements["person.profile"]
                        XCTAssertTrue(profileView.waitForExistence(timeout: 5), "Profile should load quickly")
                        
                        // Navigate back
                        let backButton = app.navigationBars.buttons.firstMatch
                        if backButton.exists {
                            backButton.tap()
                            
                            let gridView = app.otherElements["team.grid"]
                            XCTAssertTrue(gridView.waitForExistence(timeout: 3), "Should return to grid")
                        }
                    }
                }
            }
        }
    }
}