import XCTest
@testable import KnowYourCore

@MainActor
final class CommunicationServiceTests: XCTestCase {
    
    var communicationService: CommunicationService!
    
    override func setUp() async throws {
        communicationService = CommunicationService()
    }
    
    override func tearDown() async throws {
        communicationService = nil
    }
    
    func testPhoneAvailability() {
        // Test phone availability based on platform
        #if os(iOS)
        XCTAssertTrue(communicationService.isPhoneAvailable)
        #else
        XCTAssertFalse(communicationService.isPhoneAvailable)
        #endif
    }
    
    func testMessagingAvailability() {
        // Messaging should be available on both platforms
        XCTAssertTrue(communicationService.isMessagingAvailable)
    }
    
    func testMakePhoneCallWithValidNumber() throws {
        // This test will only work on iOS, but we can test the logic
        let validNumber = "+1234567890"
        
        #if os(iOS)
        // On iOS, this should not throw for valid numbers
        XCTAssertNoThrow(try communicationService.makePhoneCall(to: validNumber))
        #else
        // On macOS, this should throw phone not available
        XCTAssertThrowsError(try communicationService.makePhoneCall(to: validNumber)) { error in
            XCTAssertEqual(error as? CommunicationService.CommunicationError, .phoneNotAvailable)
        }
        #endif
    }
    
    func testMakePhoneCallWithInvalidNumber() throws {
        let invalidNumber = ""
        
        XCTAssertThrowsError(try communicationService.makePhoneCall(to: invalidNumber)) { error in
            XCTAssertEqual(error as? CommunicationService.CommunicationError, .invalidPhoneNumber)
        }
    }
    
    func testComposeMessageWithValidNumber() throws {
        let validNumber = "+1234567890"
        let body = "Test message"
        
        #if os(iOS)
        // On iOS, this should not throw for valid numbers
        XCTAssertNoThrow(try communicationService.composeMessage(to: validNumber, body: body))
        #else
        // On macOS, this should throw messaging not available
        XCTAssertThrowsError(try communicationService.composeMessage(to: validNumber, body: body)) { error in
            XCTAssertEqual(error as? CommunicationService.CommunicationError, .messagingNotAvailable)
        }
        #endif
    }
    
    func testComposeMessageWithInvalidNumber() throws {
        let invalidNumber = ""
        
        XCTAssertThrowsError(try communicationService.composeMessage(to: invalidNumber)) { error in
            XCTAssertEqual(error as? CommunicationService.CommunicationError, .invalidPhoneNumber)
        }
    }
    
    func testComposeEmailWithValidAddress() throws {
        let validEmail = "test@example.com"
        let subject = "Test Subject"
        let body = "Test Body"
        
        // Email composition should work on both platforms
        XCTAssertNoThrow(try communicationService.composeEmail(to: validEmail, subject: subject, body: body))
    }
    
    func testComposeEmailWithInvalidAddress() throws {
        let invalidEmail = "invalid-email"
        
        XCTAssertThrowsError(try communicationService.composeEmail(to: invalidEmail)) { error in
            XCTAssertEqual(error as? CommunicationService.CommunicationError, .invalidEmail)
        }
    }
    
    func testGenerateBirthdayMessage() {
        let personName = "John Doe"
        let message = communicationService.generateBirthdayMessage(for: personName)
        
        XCTAssertTrue(message.contains(personName))
        XCTAssertTrue(message.contains("Happy Birthday"))
    }
    
    func testGenerateAnniversaryMessage() {
        let personName = "Jane Smith"
        
        // Test 1 year
        let message1 = communicationService.generateAnniversaryMessage(for: personName, years: 1)
        XCTAssertTrue(message1.contains(personName))
        XCTAssertTrue(message1.contains("first year"))
        
        // Test multiple years
        let message5 = communicationService.generateAnniversaryMessage(for: personName, years: 5)
        XCTAssertTrue(message5.contains(personName))
        XCTAssertTrue(message5.contains("5 years"))
    }
    
    func testGenerateThankYouMessage() {
        let personName = "Bob Johnson"
        
        // Test without occasion
        let message1 = communicationService.generateThankYouMessage(for: personName)
        XCTAssertTrue(message1.contains(personName))
        XCTAssertTrue(message1.contains("Thank you"))
        
        // Test with occasion
        let message2 = communicationService.generateThankYouMessage(for: personName, occasion: "the help")
        XCTAssertTrue(message2.contains(personName))
        XCTAssertTrue(message2.contains("the help"))
    }
}