import Foundation

/// Settings for configuring notification preferences
public struct NotificationSettings: Sendable {
    public var isEnabled: Bool
    public var reminderDaysInAdvance: [NotificationCategory: Int]
    public var enabledCategories: Set<NotificationCategory>
    public var quietHoursRanges: [QuietHoursRange] // Primary storage as ranges to preserve cross-midnight
    public var perPersonOverrides: [UUID: PersonReminderSettings]

    public nonisolated init(
        isEnabled: Bool = true,
        reminderDaysInAdvance: [NotificationCategory: Int] = [
            .birthdays: 1,
            .workAnniversaries: 3,
            .customEvents: 1
        ],
        enabledCategories: Set<NotificationCategory> = Set(NotificationCategory.allCases),
        quietHoursRanges: [QuietHoursRange] = [
            QuietHoursRange(startHour: 22, endHour: 8, label: "Late Night") // 22:00 - 08:00
        ],
        perPersonOverrides: [UUID: PersonReminderSettings] = [:]
    ) {
        self.isEnabled = isEnabled
        self.reminderDaysInAdvance = reminderDaysInAdvance
        self.enabledCategories = enabledCategories
        self.quietHoursRanges = quietHoursRanges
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
        isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        reminderDaysInAdvance = try container.decodeIfPresent(
            [NotificationCategory: Int].self,
            forKey: .reminderDaysInAdvance
        ) ?? [
            .birthdays: 1,
            .workAnniversaries: 3,
            .customEvents: 1
        ]
        enabledCategories = try container
            .decodeIfPresent(Set<NotificationCategory>.self, forKey: .enabledCategories) ??
            Set(NotificationCategory.allCases)

        if let quietHoursRanges = try container.decodeIfPresent([QuietHoursRange].self, forKey: .quietHoursRanges) {
            self.quietHoursRanges = quietHoursRanges
        } else {
            quietHoursRanges = [
                QuietHoursRange(startHour: 22, endHour: 8, label: "Late Night")
            ]
        }

        perPersonOverrides = try container.decodeIfPresent(
            [UUID: PersonReminderSettings].self,
            forKey: .perPersonOverrides
        ) ?? [:]
    }

    public nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(isEnabled, forKey: .isEnabled)
        try container.encode(reminderDaysInAdvance, forKey: .reminderDaysInAdvance)
        try container.encode(enabledCategories, forKey: .enabledCategories)
        try container.encode(quietHoursRanges, forKey: .quietHoursRanges)
        try container.encode(perPersonOverrides, forKey: .perPersonOverrides)
    }

    private enum CodingKeys: String, CodingKey {
        case isEnabled, reminderDaysInAdvance, enabledCategories
        case quietHoursRanges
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
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unknown NotificationCategory value: \(value)"
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}
