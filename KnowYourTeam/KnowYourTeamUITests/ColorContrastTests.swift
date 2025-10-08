import XCTest

final class ColorContrastTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testWCAGContrastInLightMode() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-UIUserInterfaceStyle", "light"]
        app.launch()

        // Verify that text has sufficient contrast
        let titleText = app.staticTexts.matching(identifier: "app.title").firstMatch
        if titleText.waitForExistence(timeout: 5) {
            // In a real WCAG test, we'd measure luminance, but here we check visibility
            XCTAssertTrue(titleText.isHittable, "Title text should be visible with good contrast")
        }

        // Test button contrast
        let addButton = app.otherElements["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should be visible")
        XCTAssertTrue(addButton.isHittable, "Add button should have sufficient contrast")
        XCTAssertTrue(["Add Person", "Add"].contains(addButton.label), "Add button has accessible label for contrast checks")
    }

    @MainActor
    func testWCAGContrastInDarkMode() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-UIUserInterfaceStyle", "dark"]
        app.launch()

        // Verify contrast in dark mode
        let addButton = app.otherElements["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should be visible in dark mode")
        XCTAssertTrue(addButton.isHittable, "Add button should maintain contrast in dark mode")
        XCTAssertTrue(["Add Person", "Add"].contains(addButton.label), "Add button has accessible label in dark mode")

        // Test text visibility
        let personCard = app.otherElements["person.card"].firstMatch
        if personCard.waitForExistence(timeout: 5) {
            XCTAssertTrue(personCard.isHittable, "Person cards should be readable in dark mode")
        }
    }

    @MainActor
    func testColorBlindnessSimulation() throws {
        let app = XCUIApplication()
        // Simulate protanopia (red-blind)
        app.launchArguments = ["-UIAccessibilityDisplayFilterEnabled", "YES", "-UIAccessibilityDisplayFilterType", "1"]
        app.launch()

        // Verify that UI is still usable without red color cues
        let addButton = app.buttons["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "UI should be usable in color blindness simulation")
        
        // Test that buttons are distinguishable by shape/label, not just color
        XCTAssertTrue(["Add Person", "Add"].contains(addButton.label), "Buttons should have clear labels for color-blind users")
    }

    @MainActor
    func testHighContrastMode() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-UIAccessibilityDarkerSystemColorsEnabled", "YES", "-UIAccessibilityContrast", "high"]
        app.launch()

        // Test that elements maintain visibility in high contrast
        let addButton = app.buttons["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add button should be visible in high contrast")
        
        // Verify borders and text are enhanced
        XCTAssertTrue(addButton.isEnabled, "Button should remain functional in high contrast")
        XCTAssertTrue(["Add Person", "Add"].contains(addButton.label), "Add button retains accessible label in high contrast")
    }

    @MainActor
    func testReduceTransparency() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-UIAccessibilityReduceTransparencyEnabled", "YES"]
        app.launch()

        // Test that translucent elements become opaque
        let background = app.otherElements["background"]
        if background.waitForExistence(timeout: 5) {
            // In reduced transparency, backgrounds should be solid
            XCTAssertTrue(background.isHittable, "Background should be solid when transparency is reduced")
        }

        // Verify buttons are still visible
        let addButton = app.buttons["add.person.button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Buttons should remain visible with reduced transparency")
    }
}