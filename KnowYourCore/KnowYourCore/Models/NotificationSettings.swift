import Foundation

/// Settings for configuring notification preferences
public struct NotificationSettings: Sendable {
    public var isEnabled: Bool
    public var reminderDaysInAdvance: [NotificationCategory: Int]
    public var enabledCategories: Set<NotificationCategory>
    public var quietHoursWindows: [QuietHoursWindow] // New normalized model
    public var perPersonOverrides: [UUID: PersonReminderSettings]

    // Legacy for backward compatibility (deprecated)
    public nonisolated var quietHoursRanges: [QuietHoursRange] {
        get {
            // Convert windows back to ranges (lossy for cross-midnight)
            quietHoursWindows.compactMap { window in
                let startHour = window.startMinutes / 60
                let startMinute = window.startMinutes % 60
                let endHour = window.endMinutes / 60
                let endMinute = window.endMinutes % 60
                return QuietHoursRange(
                    id: window.id,
                    startHour: startHour,
                    startMinute: startMinute,
                    endHour: endHour,
                    endMinute: endMinute,
                    isEnabled: window.isEnabled,
                    label: window.label
                )
            }
        }
        set {
            // Convert ranges to windows
            quietHoursWindows = newValue.flatMap { $0.windows }
        }
    }

    public nonisolated init(
        isEnabled: Bool = true,
        reminderDaysInAdvance: [NotificationCategory: Int] = [
            .birthdays: 1,
            .workAnniversaries: 3,
            .customEvents: 1
        ],
        enabledCategories: Set<NotificationCategory> = Set(NotificationCategory.allCases),
        quietHoursWindows: [QuietHoursWindow] = [
            QuietHoursWindow(startMinutes: 1320, endMinutes: 1440, label: "Late Night"), // 22:00 - 24:00
            QuietHoursWindow(startMinutes: 0, endMinutes: 480, label: "Early Morning") // 00:00 - 08:00
        ],
        perPersonOverrides: [UUID: PersonReminderSettings] = [:]
    ) {
        self.isEnabled = isEnabled
        self.reminderDaysInAdvance = reminderDaysInAdvance
        self.enabledCategories = enabledCategories
        self.quietHoursWindows = quietHoursWindows
        self.perPersonOverrides = perPersonOverrides
    }
}

/// Categories of notifications that can be scheduled
public enum NotificationCategory: String, CaseIterable, Sendable {
    case birthdays = "Birthdays"
    case workAnniversaries = "Work Anniversaries"
    case customEvents = "Custom Events"

    public var displayName: String { rawValue }
}

/// Per-person reminder settings override
public struct PersonReminderSettings: Sendable, Codable {
    public var customReminderDays: Int?
    public var isEnabled: Bool
    public var preferredNotificationTime: Date?

    public init(
        customReminderDays: Int? = nil,
        isEnabled: Bool = true,
        preferredNotificationTime: Date? = nil
    ) {
        self.customReminderDays = customReminderDays
        self.isEnabled = isEnabled
        self.preferredNotificationTime = preferredNotificationTime
    }
}

// MARK: - Codable Conformance
extension NotificationSettings: Codable {
    public nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        self.reminderDaysInAdvance = try container.decodeIfPresent([NotificationCategory: Int].self, forKey: .reminderDaysInAdvance) ?? [
            .birthdays: 1,
            .workAnniversaries: 3,
            .customEvents: 1
        ]
        self.enabledCategories = try container.decodeIfPresent(Set<NotificationCategory>.self, forKey: .enabledCategories) ?? Set(NotificationCategory.allCases)

        // Handle migration from legacy formats
        if let quietHoursWindows = try container.decodeIfPresent([QuietHoursWindow].self, forKey: .quietHoursWindows) {
            self.quietHoursWindows = quietHoursWindows
        } else if let quietHoursRanges = try container.decodeIfPresent([QuietHoursRange].self, forKey: .quietHoursRanges) {
            // Migrate from QuietHoursRange
            self.quietHoursWindows = quietHoursRanges.flatMap { $0.windows }
        } else if let legacyQuietHours = try container.decodeIfPresent([ClosedRange<Int>].self, forKey: .quietHours) {
            // Migrate from legacy hour ranges
            self.quietHoursWindows = legacyQuietHours.flatMap { range in
                QuietHoursRange.from(hourRange: range).windows
            }
        } else {
            // Defaults
            self.quietHoursWindows = [
                QuietHoursWindow(startMinutes: 1320, endMinutes: 1440, label: "Late Night"),
                QuietHoursWindow(startMinutes: 0, endMinutes: 480, label: "Early Morning")
            ]
        }

        self.perPersonOverrides = try container.decodeIfPresent([UUID: PersonReminderSettings].self, forKey: .perPersonOverrides) ?? [:]
    }

    public nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(isEnabled, forKey: .isEnabled)
        try container.encode(reminderDaysInAdvance, forKey: .reminderDaysInAdvance)
        try container.encode(enabledCategories, forKey: .enabledCategories)
        try container.encode(quietHoursWindows, forKey: .quietHoursWindows)
        try container.encode(perPersonOverrides, forKey: .perPersonOverrides)

        // Keep legacy fields for backward compatibility (can remove after migration)
        try container.encode(quietHoursRanges, forKey: .quietHoursRanges)
        let legacyHours = quietHoursRanges.compactMap { $0.hourRange }
        try container.encode(legacyHours, forKey: .quietHours)
    }

    private enum CodingKeys: String, CodingKey {
        case isEnabled, reminderDaysInAdvance, enabledCategories
        case quietHoursWindows, quietHoursRanges, quietHours
        case perPersonOverrides
    }
}

extension NotificationCategory: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let value = try container.decode(String.self)
        if let category = NotificationCategory(rawValue: value) {
            self = category
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unknown NotificationCategory value: \(value)")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}