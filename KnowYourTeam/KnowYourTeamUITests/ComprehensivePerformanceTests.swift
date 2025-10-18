import XCTest

final class ComprehensivePerformanceTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: - Rendering Performance

    @MainActor
    func testAppLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            let app = XCUIApplication()
            app.launch()
        }
    }

    @MainActor
    func testInitialViewRenderingPerformance() throws {
        let app = XCUIApplication()
        
        measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
            app.launch()
            
            // Wait for main view to be fully rendered
            let gridView = app.otherElements["team.grid"]
            XCTAssertTrue(gridView.waitForExistence(timeout: 10), "Main view should render within 10 seconds")
            
            // Wait for person cards to appear (indicating full render)
            let personCard = app.otherElements["person.card"].firstMatch
            _ = personCard.waitForExistence(timeout: 5)
        }
    }

    @MainActor
    func testPersonCardRenderingBenchmark() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--enable-performance-testing"]
        app.launch()

        measure(metrics: [XCTClockMetric()]) {
            // Navigate through multiple person cards to test rendering performance
            let personCards = app.descendants(matching: .any).matching(identifier: "person.card")
            if personCards.count > 0 {
                for i in 0..<min(5, personCards.count) {
                    let card = personCards.element(boundBy: i)
                    if card.isHittable {
                        card.tap()
                        
                        let profileView = app.otherElements["person.profile"]
                        XCTAssertTrue(profileView.waitForExistence(timeout: 3), "Profile should render quickly")
                        
                        // Navigate back
                        let backButton = app.navigationBars.buttons.firstMatch
                        if backButton.exists {
                            backButton.tap()
                            let gridView = app.otherElements["team.grid"]
                            _ = gridView.waitForExistence(timeout: 2)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Animation Performance

    @MainActor
    func testAnimationPerformance() throws {
        let app = XCUIApplication()
        app.launch()

        measure(metrics: [XCTClockMetric()]) {
            // Test add button animation
            let addButton = app.otherElements["add.person.button"]
            if addButton.waitForExistence(timeout: 5) {
                // Tap and dismiss quickly to test animation performance
                for _ in 0..<3 {
                    addButton.tap()
                    Thread.sleep(forTimeInterval: 0.5)
                    
                    // Tap elsewhere to dismiss menu
                    let gridView = app.otherElements["team.grid"]
                    if gridView.exists {
                        gridView.tap()
                    }
                    Thread.sleep(forTimeInterval: 0.5)
                }
            }
        }
    }

    @MainActor
    func testScrollingAnimationPerformance() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--enable-performance-testing"]
        app.launch()

        measure(metrics: [XCTClockMetric()]) {
            let scrollView = app.scrollViews.firstMatch
            if scrollView.exists {
                // Rapid scrolling to test animation performance
                for _ in 0..<10 {
                    scrollView.swipeUp()
                    Thread.sleep(forTimeInterval: 0.1)
                }
                for _ in 0..<10 {
                    scrollView.swipeDown()
                    Thread.sleep(forTimeInterval: 0.1)
                }
            }
        }
    }

    // MARK: - Form Performance

    @MainActor
    func testFormRenderingPerformance() throws {
        let app = XCUIApplication()
        app.launch()

        measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
            let addButton = app.otherElements["add.person.button"]
            if addButton.waitForExistence(timeout: 5) {
                addButton.tap()
                
                let addPersonMenuItem = app.buttons["Add Person"].firstMatch
                if addPersonMenuItem.waitForExistence(timeout: 3) {
                    addPersonMenuItem.tap()
                    
                    // Measure time for form to fully render
                    let firstNameField = app.textFields["First Name"]
                    XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "Form should render quickly")
                    
                    let lastNameField = app.textFields["Last Name"]
                    XCTAssertTrue(lastNameField.waitForExistence(timeout: 1), "All form fields should render quickly")
                    
                    // Cancel to reset for next iteration
                    let cancelButton = app.buttons["Cancel"]
                    if cancelButton.exists {
                        cancelButton.tap()
                    }
                }
            }
        }
    }

    @MainActor
    func testFormInputPerformance() throws {
        let app = XCUIApplication()
        app.launch()

        let addButton = app.otherElements["add.person.button"]
        if addButton.waitForExistence(timeout: 5) {
            addButton.tap()
            
            let addPersonMenuItem = app.buttons["Add Person"].firstMatch
            if addPersonMenuItem.waitForExistence(timeout: 3) {
                addPersonMenuItem.tap()
                
                measure(metrics: [XCTClockMetric()]) {
                    let firstNameField = app.textFields["First Name"]
                    if firstNameField.waitForExistence(timeout: 3) {
                        firstNameField.tap()
                        firstNameField.clearText()
                        firstNameField.typeText("Performance Test User")
                        
                        let lastNameField = app.textFields["Last Name"]
                        if lastNameField.exists {
                            lastNameField.tap()
                            lastNameField.typeText("Input Performance")
                        }
                        
                        let titleField = app.textFields["Job Title"]
                        if titleField.exists {
                            titleField.tap()
                            titleField.typeText("Test Engineer")
                        }
                    }
                }
                
                // Clean up
                let cancelButton = app.buttons["Cancel"]
                if cancelButton.exists {
                    cancelButton.tap()
                }
            }
        }
    }

    // MARK: - Navigation Performance

    @MainActor
    func testNavigationPerformance() throws {
        let app = XCUIApplication()
        app.launch()

        measure(metrics: [XCTClockMetric()]) {
            // Test rapid navigation between views
            let settingsButton = app.buttons["settings.button"]
            if settingsButton.waitForExistence(timeout: 5) {
                settingsButton.tap()
                
                let settingsView = app.otherElements["settings.view"]
                XCTAssertTrue(settingsView.waitForExistence(timeout: 3), "Settings should load quickly")
                
                // Navigate back
                let backButton = app.navigationBars.buttons.firstMatch
                if backButton.exists {
                    backButton.tap()
                    
                    let gridView = app.otherElements["team.grid"]
                    XCTAssertTrue(gridView.waitForExistence(timeout: 2), "Should return to main view quickly")
                }
            }
        }
    }

    @MainActor
    func testModalPresentationPerformance() throws {
        let app = XCUIApplication()
        app.launch()

        measure(metrics: [XCTClockMetric()]) {
            // Test rapid modal presentation and dismissal
            for _ in 0..<3 {
                let addButton = app.otherElements["add.person.button"]
                if addButton.exists {
                    addButton.tap()
                    
                    let addPersonMenuItem = app.buttons["Add Person"].firstMatch
                    if addPersonMenuItem.waitForExistence(timeout: 2) {
                        addPersonMenuItem.tap()
                        
                        let formView = app.textFields["First Name"]
                        XCTAssertTrue(formView.waitForExistence(timeout: 2), "Modal should present quickly")
                        
                        // Dismiss
                        let cancelButton = app.buttons["Cancel"]
                        if cancelButton.exists {
                            cancelButton.tap()
                            
                            let gridView = app.otherElements["team.grid"]
                            _ = gridView.waitForExistence(timeout: 2)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Memory Performance

    @MainActor
    func testMemoryUsageStability() throws {
        let app = XCUIApplication()
        app.launch()

        measure(metrics: [XCTMemoryMetric()]) {
            // Perform memory-intensive operations
            let addButton = app.otherElements["add.person.button"]
            if addButton.waitForExistence(timeout: 5) {
                // Rapidly open and close forms to test memory cleanup
                for i in 0..<10 {
                    addButton.tap()
                    
                    let addPersonMenuItem = app.buttons["Add Person"].firstMatch
                    if addPersonMenuItem.waitForExistence(timeout: 2) {
                        addPersonMenuItem.tap()
                        
                        let firstNameField = app.textFields["First Name"]
                        if firstNameField.waitForExistence(timeout: 2) {
                            firstNameField.typeText("User\(i)")
                            
                            // Cancel to trigger cleanup
                            let cancelButton = app.buttons["Cancel"]
                            if cancelButton.exists {
                                cancelButton.tap()
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Search Performance

    @MainActor
    func testSearchResponseTime() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--enable-performance-testing"]
        app.launch()

        let searchField = app.textFields["search.field"]
        if searchField.waitForExistence(timeout: 5) {
            measure(metrics: [XCTClockMetric()]) {
                searchField.tap()
                searchField.clearText()
                searchField.typeText("John")
                
                // Wait for search results
                let results = app.otherElements.matching(identifier: "person.card")
                _ = results.firstMatch.waitForExistence(timeout: 2)
                
                // Clear search
                searchField.clearText()
                searchField.typeText("Smith")
                _ = results.firstMatch.waitForExistence(timeout: 2)
                
                searchField.clearText()
            }
        }
    }

    // MARK: - Cross-Platform Performance

    @MainActor
    func testCrossPlatformConsistency() throws {
        let app = XCUIApplication()
        app.launch()

        measure(metrics: [XCTClockMetric()]) {
            // Test that performance is consistent across platforms
            let addButton = app.otherElements["add.person.button"]
            if addButton.waitForExistence(timeout: 5) {
                let startTime = Date()
                addButton.tap()
                
                let addPersonMenuItem = app.buttons["Add Person"].firstMatch
                if addPersonMenuItem.waitForExistence(timeout: 3) {
                    addPersonMenuItem.tap()
                    
                    let firstNameField = app.textFields["First Name"]
                    XCTAssertTrue(firstNameField.waitForExistence(timeout: 3), "Form should load consistently")
                    
                    let loadTime = Date().timeIntervalSince(startTime)
                    
                    #if os(iOS)
                    XCTAssertLessThan(loadTime, 2.0, "iOS performance should meet standards")
                    #elseif os(macOS)
                    XCTAssertLessThan(loadTime, 1.5, "macOS performance should meet standards")
                    #endif
                    
                    let cancelButton = app.buttons["Cancel"]
                    if cancelButton.exists {
                        cancelButton.tap()
                    }
                }
            }
        }
    }

    // MARK: - Stress Testing

    @MainActor
    func testRapidInteractionStress() throws {
        let app = XCUIApplication()
        app.launch()

        measure(metrics: [XCTClockMetric(), XCTMemoryMetric()]) {
            // Stress test with rapid interactions
            let addButton = app.otherElements["add.person.button"]
            let gridView = app.otherElements["team.grid"]
            
            for _ in 0..<20 {
                if addButton.exists && addButton.isHittable {
                    addButton.tap()
                    Thread.sleep(forTimeInterval: 0.1)
                    
                    if gridView.exists && gridView.isHittable {
                        gridView.tap()
                        Thread.sleep(forTimeInterval: 0.1)
                    }
                }
            }
        }
    }

    @MainActor
    func testExtendedUsageStability() throws {
        let app = XCUIApplication()
        app.launch()

        measure(metrics: [XCTMemoryMetric()]) {
            // Simulate extended usage patterns
            for cycle in 0..<5 {
                // Navigation cycle
                let addButton = app.otherElements["add.person.button"]
                if addButton.waitForExistence(timeout: 2) {
                    addButton.tap()
                    
                    let addPersonMenuItem = app.buttons["Add Person"].firstMatch
                    if addPersonMenuItem.waitForExistence(timeout: 2) {
                        addPersonMenuItem.tap()
                        
                        let firstNameField = app.textFields["First Name"]
                        if firstNameField.waitForExistence(timeout: 2) {
                            firstNameField.typeText("Extended\(cycle)")
                            
                            let cancelButton = app.buttons["Cancel"]
                            if cancelButton.exists {
                                cancelButton.tap()
                            }
                        }
                    }
                }
                
                // Settings navigation
                let settingsButton = app.buttons["settings.button"]
                if settingsButton.exists {
                    settingsButton.tap()
                    Thread.sleep(forTimeInterval: 0.5)
                    
                    let backButton = app.navigationBars.buttons.firstMatch
                    if backButton.exists {
                        backButton.tap()
                    }
                }
            }
        }
    }
}

// MARK: - Helper Extensions

extension XCUIElement {
    func clearText() {
        guard let stringValue = self.value as? String else {
            return
        }
        
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
    }
}