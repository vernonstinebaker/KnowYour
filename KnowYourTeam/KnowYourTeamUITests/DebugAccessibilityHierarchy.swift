import XCTest

final class DebugAccessibilityHierarchy: XCTestCase {
    
    @MainActor
    func testDumpAccessibilityHierarchy() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Wait for app to fully load
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
        
        // Debug: Print all available elements to understand what's actually accessible
        print("=== ALL BUTTONS ===")
        for button in app.buttons.allElementsBoundByIndex {
            if button.exists {
                print("Button identifier: '\(button.identifier)', label: '\(button.label)'")
            }
        }
        
        print("=== ALL OTHER ELEMENTS ===")
        for element in app.otherElements.allElementsBoundByIndex {
            if element.exists && !element.identifier.isEmpty {
                print("OtherElement identifier: '\(element.identifier)', label: '\(element.label)'")
            }
        }
        
        print("=== ALL MENUS ===")
        for menu in app.menus.allElementsBoundByIndex {
            if menu.exists {
                print("Menu identifier: '\(menu.identifier)', label: '\(menu.label)'")
            }
        }
        
        print("=== SEARCH FOR ADD ELEMENTS ===")
        // Try to find anything with "add" in the identifier or label
        let allElements = [app.buttons, app.otherElements, app.menus, app.staticTexts]
        for elementQuery in allElements {
            for element in elementQuery.allElementsBoundByIndex {
                if element.exists && (element.identifier.lowercased().contains("add") || element.label.lowercased().contains("add")) {
                    print("Found add-related element: type=\(type(of: element)), identifier='\(element.identifier)', label='\(element.label)'")
                }
            }
        }
    }
}