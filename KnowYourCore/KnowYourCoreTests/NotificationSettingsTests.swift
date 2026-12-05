import Testing
import Foundation
@testable import KnowYourCore

struct NotificationSettingsTests {
    
    // MARK: - Default Initialization Tests
    
    @Test("Default initialization creates expected values")
    func testDefaultInitialization() throws {
        let settings = NotificationSettings()
        
        #expect(settings.isEnabled == true)
        #expect(settings.reminderDaysInAdvance[.birthdays] == 1)
        #expect(settings.reminderDaysInAdvance[.workAnniversaries] == 3)
        #expect(settings.reminderDaysInAdvance[.customEvents] == 1)
        #expect(settings.enabledCategories == Set(NotificationCategory.allCases))
        #expect(settings.quietHoursRanges.count == 1)
        #expect(settings.quietHoursRanges.first?.label == "Late Night")
        #expect(settings.perPersonOverrides.isEmpty)
    }
    
    @Test("Custom initialization with all parameters")
    func testCustomInitialization() throws {
        let personID = UUID()
        let customSettings = PersonReminderSettings(
            customReminderDays: 5,
            isEnabled: false,
            preferredNotificationTime: Date()
        )
        
        let settings = NotificationSettings(
            isEnabled: false,
            reminderDaysInAdvance: [.birthdays: 7, .workAnniversaries: 14, .customEvents: 3],
            enabledCategories: [.birthdays],
            quietHoursRanges: [],
            perPersonOverrides: [personID: customSettings]
        )
        
        #expect(settings.isEnabled == false)
        #expect(settings.reminderDaysInAdvance[.birthdays] == 7)
        #expect(settings.reminderDaysInAdvance[.workAnniversaries] == 14)
        #expect(settings.reminderDaysInAdvance[.customEvents] == 3)
        #expect(settings.enabledCategories == Set([.birthdays]))
        #expect(settings.quietHoursRanges.isEmpty)
        #expect(settings.perPersonOverrides.count == 1)
        #expect(settings.perPersonOverrides[personID]?.isEnabled == false)
    }
    
    // MARK: - Codable Tests
    
    @Test("JSON encoding and decoding preserves all data")
    func testCodableRoundTrip() throws {
        let personID = UUID()
        let customSettings = PersonReminderSettings(
            customReminderDays: 10,
            isEnabled: true,
            preferredNotificationTime: Date(timeIntervalSince1970: 1000000)
        )
        
        let originalSettings = NotificationSettings(
            isEnabled: false,
            reminderDaysInAdvance: [.birthdays: 5, .workAnniversaries: 10, .customEvents: 2],
            enabledCategories: [.customEvents, .workAnniversaries],
            quietHoursRanges: [
                QuietHoursRange(startHour: 23, endHour: 7, label: "Night"),
                QuietHoursRange(startHour: 12, endHour: 13, label: "Lunch")
            ],
            perPersonOverrides: [personID: customSettings]
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(originalSettings)
        
        let decoder = JSONDecoder()
        let decodedSettings = try decoder.decode(NotificationSettings.self, from: data)
        
        #expect(decodedSettings.isEnabled == originalSettings.isEnabled)
        #expect(decodedSettings.reminderDaysInAdvance == originalSettings.reminderDaysInAdvance)
        #expect(decodedSettings.enabledCategories == originalSettings.enabledCategories)
        #expect(decodedSettings.quietHoursRanges.count == originalSettings.quietHoursRanges.count)
        #expect(decodedSettings.perPersonOverrides.count == originalSettings.perPersonOverrides.count)
        
        // Verify quiet hours ranges
        #expect(decodedSettings.quietHoursRanges[0].startHour == originalSettings.quietHoursRanges[0].startHour)
        #expect(decodedSettings.quietHoursRanges[0].endHour == originalSettings.quietHoursRanges[0].endHour)
        #expect(decodedSettings.quietHoursRanges[0].label == originalSettings.quietHoursRanges[0].label)
        
        // Verify per-person overrides
        let decodedPersonSettings = decodedSettings.perPersonOverrides[personID]
        let originalPersonSettings = originalSettings.perPersonOverrides[personID]
        #expect(decodedPersonSettings?.customReminderDays == originalPersonSettings?.customReminderDays)
        #expect(decodedPersonSettings?.isEnabled == originalPersonSettings?.isEnabled)
    }
    
    @Test("Decoding with missing keys uses defaults")
    func testDecodingWithMissingKeys() throws {
        let json = Data("""
        {
            "isEnabled": false
        }
        """.utf8)
        
        let decoder = JSONDecoder()
        let settings = try decoder.decode(NotificationSettings.self, from: json)
        
        #expect(settings.isEnabled == false)
        #expect(settings.reminderDaysInAdvance[.birthdays] == 1) // Default value
        #expect(settings.reminderDaysInAdvance[.workAnniversaries] == 3) // Default value
        #expect(settings.reminderDaysInAdvance[.customEvents] == 1) // Default value
        #expect(settings.enabledCategories == Set(NotificationCategory.allCases)) // Default value
        #expect(settings.quietHoursRanges.count == 1) // Default value
        #expect(settings.perPersonOverrides.isEmpty) // Default value
    }
    
    @Test("Decoding empty JSON creates default settings")
    func testDecodingEmptyJSON() throws {
        let json = Data("{}".utf8)
        
        let decoder = JSONDecoder()
        let settings = try decoder.decode(NotificationSettings.self, from: json)
        
        #expect(settings.isEnabled == true) // Default value
        #expect(settings.reminderDaysInAdvance[.birthdays] == 1) // Default value
        #expect(settings.reminderDaysInAdvance[.workAnniversaries] == 3) // Default value
        #expect(settings.reminderDaysInAdvance[.customEvents] == 1) // Default value
        #expect(settings.enabledCategories == Set(NotificationCategory.allCases)) // Default value
        #expect(settings.quietHoursRanges.count == 1) // Default value
        #expect(settings.perPersonOverrides.isEmpty) // Default value
    }
    
    // MARK: - NotificationCategory Codable Tests
    
    @Test("NotificationCategory encoding and decoding")
    func testNotificationCategoryCodable() throws {
        let categories: [NotificationCategory] = [.birthdays, .workAnniversaries, .customEvents]
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(categories)
        
        let decoder = JSONDecoder()
        let decodedCategories = try decoder.decode([NotificationCategory].self, from: data)
        
        #expect(decodedCategories == categories)
    }
    
    @Test("Decoding invalid NotificationCategory throws error")
    func testDecodingInvalidNotificationCategory() throws {
        let json = Data("\"Invalid Category\"".utf8)
        
        let decoder = JSONDecoder()
        #expect(throws: DecodingError.self) {
            try decoder.decode(NotificationCategory.self, from: json)
        }
    }
    
    // MARK: - PersonReminderSettings Tests
    
    @Test("PersonReminderSettings default initialization")
    func testPersonReminderSettingsDefaultInitialization() throws {
        let settings = PersonReminderSettings()
        
        #expect(settings.customReminderDays == nil)
        #expect(settings.isEnabled == true)
        #expect(settings.preferredNotificationTime == nil)
    }
    
    @Test("PersonReminderSettings custom initialization")
    func testPersonReminderSettingsCustomInitialization() throws {
        let date = Date(timeIntervalSince1970: 500000)
        let settings = PersonReminderSettings(
            customReminderDays: 15,
            isEnabled: false,
            preferredNotificationTime: date
        )
        
        #expect(settings.customReminderDays == 15)
        #expect(settings.isEnabled == false)
        #expect(settings.preferredNotificationTime == date)
    }
    
    @Test("PersonReminderSettings Codable round trip")
    func testPersonReminderSettingsCodableRoundTrip() throws {
        let date = Date(timeIntervalSince1970: 750000)
        let originalSettings = PersonReminderSettings(
            customReminderDays: 20,
            isEnabled: true,
            preferredNotificationTime: date
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(originalSettings)
        
        let decoder = JSONDecoder()
        let decodedSettings = try decoder.decode(PersonReminderSettings.self, from: data)
        
        #expect(decodedSettings.customReminderDays == originalSettings.customReminderDays)
        #expect(decodedSettings.isEnabled == originalSettings.isEnabled)
        #expect(decodedSettings.preferredNotificationTime == originalSettings.preferredNotificationTime)
    }
    
    // MARK: - Edge Cases Tests
    
    @Test("Settings with empty enabled categories")
    func testEmptyEnabledCategories() throws {
        let settings = NotificationSettings(enabledCategories: [])
        
        #expect(settings.enabledCategories.isEmpty)
        
        // Test that it can be encoded/decoded
        let encoder = JSONEncoder()
        let data = try encoder.encode(settings)
        
        let decoder = JSONDecoder()
        let decodedSettings = try decoder.decode(NotificationSettings.self, from: data)
        
        #expect(decodedSettings.enabledCategories.isEmpty)
    }
    
    @Test("Settings with empty quiet hours ranges")
    func testEmptyQuietHoursRanges() throws {
        let settings = NotificationSettings(quietHoursRanges: [])
        
        #expect(settings.quietHoursRanges.isEmpty)
        
        // Test that it can be encoded/decoded
        let encoder = JSONEncoder()
        let data = try encoder.encode(settings)
        
        let decoder = JSONDecoder()
        let decodedSettings = try decoder.decode(NotificationSettings.self, from: data)
        
        #expect(decodedSettings.quietHoursRanges.isEmpty)
    }
    
    @Test("Settings with extreme values")
    func testExtremeValues() throws {
        let personID1 = UUID()
        let personID2 = UUID()
        
        let settings = NotificationSettings(
            isEnabled: true,
            reminderDaysInAdvance: [
                .birthdays: 365,
                .workAnniversaries: 0,
                .customEvents: 1000
            ],
            enabledCategories: Set(NotificationCategory.allCases),
            quietHoursRanges: [
                QuietHoursRange(startHour: 0, endHour: 23, label: "All Day"),
                QuietHoursRange(startHour: 23, endHour: 0, label: "Midnight Crossover")
            ],
            perPersonOverrides: [
                personID1: PersonReminderSettings(customReminderDays: 0, isEnabled: false),
                personID2: PersonReminderSettings(customReminderDays: 999, isEnabled: true)
            ]
        )
        
        // Test encoding/decoding with extreme values
        let encoder = JSONEncoder()
        let data = try encoder.encode(settings)
        
        let decoder = JSONDecoder()
        let decodedSettings = try decoder.decode(NotificationSettings.self, from: data)
        
        #expect(decodedSettings.reminderDaysInAdvance[.birthdays] == 365)
        #expect(decodedSettings.reminderDaysInAdvance[.workAnniversaries] == 0)
        #expect(decodedSettings.reminderDaysInAdvance[.customEvents] == 1000)
        #expect(decodedSettings.quietHoursRanges.count == 2)
        #expect(decodedSettings.perPersonOverrides.count == 2)
    }
}