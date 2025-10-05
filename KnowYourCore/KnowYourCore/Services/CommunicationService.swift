import Foundation
import SwiftUI

/// Service for handling communication actions like phone calls and messaging
@MainActor
public class CommunicationService: ObservableObject {
    
    public enum CommunicationError: LocalizedError {
        case phoneNotAvailable
        case messagingNotAvailable
        case invalidPhoneNumber
        case invalidEmail
        
        public var errorDescription: String? {
            switch self {
            case .phoneNotAvailable:
                return "Phone calls are not available on this device"
            case .messagingNotAvailable:
                return "Messaging is not available on this device"
            case .invalidPhoneNumber:
                return "Invalid phone number format"
            case .invalidEmail:
                return "Invalid email address"
            }
        }
    }
    
    /// Check if phone calls are available on this platform
    public var isPhoneAvailable: Bool {
        #if os(iOS)
        return true
        #else
        return false
        #endif
    }
    
    /// Check if messaging is available on this platform
    public var isMessagingAvailable: Bool {
        #if os(iOS)
        return true
        #else
        return URL(string: "mailto:")?.scheme != nil
        #endif
    }
    
    /// Initiate a phone call to the specified number
    public func makePhoneCall(to phoneNumber: String) throws {
        guard isPhoneAvailable else {
            throw CommunicationError.phoneNotAvailable
        }
        
        let cleanedNumber = phoneNumber.replacingOccurrences(of: "[^0-9+]", with: "", options: .regularExpression)
        guard !cleanedNumber.isEmpty else {
            throw CommunicationError.invalidPhoneNumber
        }
        
        #if os(iOS)
        let urlString = "tel://\(cleanedNumber)"
        if let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            throw CommunicationError.phoneNotAvailable
        }
        #else
        throw CommunicationError.phoneNotAvailable
        #endif
    }
    
    /// Compose a message to the specified phone number
    public func composeMessage(to phoneNumber: String, body: String? = nil) throws {
        guard isMessagingAvailable else {
            throw CommunicationError.messagingNotAvailable
        }
        
        let cleanedNumber = phoneNumber.replacingOccurrences(of: "[^0-9+]", with: "", options: .regularExpression)
        guard !cleanedNumber.isEmpty else {
            throw CommunicationError.invalidPhoneNumber
        }
        
        #if os(iOS)
        var urlString = "sms:\(cleanedNumber)"
        if let body = body?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
            urlString += "&body=\(body)"
        }
        if let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            throw CommunicationError.messagingNotAvailable
        }
        #else
        throw CommunicationError.messagingNotAvailable
        #endif
    }
    
    /// Compose an email to the specified address
    public func composeEmail(to email: String, subject: String? = nil, body: String? = nil) throws {
        guard isMessagingAvailable else {
            throw CommunicationError.messagingNotAvailable
        }
        
        // Basic email validation
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        guard emailPredicate.evaluate(with: email) else {
            throw CommunicationError.invalidEmail
        }
        
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = email
        
        var queryItems: [URLQueryItem] = []
        if let subject = subject {
            queryItems.append(URLQueryItem(name: "subject", value: subject))
        }
        if let body = body {
            queryItems.append(URLQueryItem(name: "body", value: body))
        }
        components.queryItems = queryItems
        
        if let url = components.url {
            #if os(iOS)
            UIApplication.shared.open(url)
            #else
            NSWorkspace.shared.open(url)
            #endif
        } else {
            throw CommunicationError.messagingNotAvailable
        }
    }
    
    /// Generate a birthday message template
    public func generateBirthdayMessage(for personName: String) -> String {
        return "Happy Birthday, \(personName)! 🎉 Hope you have a wonderful day!"
    }
    
    /// Generate a work anniversary message template
    public func generateAnniversaryMessage(for personName: String, years: Int) -> String {
        if years == 1 {
            return "Congratulations on your first year with the team, \(personName)! 🎊"
        } else {
            return "Congratulations on \(years) years with the team, \(personName)! 🎊"
        }
    }
    
    /// Generate a thank you message template
    public func generateThankYouMessage(for personName: String, occasion: String? = nil) -> String {
        if let occasion = occasion {
            return "Thank you for \(occasion), \(personName)! Really appreciate it. 🙏"
        } else {
            return "Thank you, \(personName)! Really appreciate it. 🙏"
        }
    }
}