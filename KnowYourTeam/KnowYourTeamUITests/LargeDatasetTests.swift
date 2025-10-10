import XCTest

final class LargeDatasetTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLargeDatasetRenderingPerformance() throws {
        let app = XCUIApplication()
        // Assume the app is launched with a large dataset (1000+ people)
        // In practice, this would require pre-populating the database
        app.launch()

        // Measure time to load the main view
        measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
            let gridView = app.otherElements["team.grid"]
            XCTAssertTrue(gridView.waitForExistence(timeout: 10), "Grid should load within 10 seconds")
        }

        // Test scrolling performance
        let scrollView = app.scrollViews.firstMatch
        if scrollView.exists {
            measure(metrics: [XCTClockMetric()]) {
                scrollView.swipeUp()
                scrollView.swipeDown()
            }
        }

        // Verify that UI remains responsive
        let addButton = app.otherElements["add.person.button"]
        XCTAssertTrue(addButton.isHittable, "UI should remain responsive with large dataset")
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
        app.launch()

        // Assuming there's a search field
        let searchField = app.textFields["search.field"]
        if searchField.waitForExistence(timeout: 5) {
            measure(metrics: [XCTClockMetric()]) {
                searchField.tap()
                searchField.typeText("John")
            }

            // Verify results appear quickly
            let results = app.otherElements.matching(identifier: "person.card")
            XCTAssertGreaterThan(results.count, 0, "Search should return results")
        }
    }
}