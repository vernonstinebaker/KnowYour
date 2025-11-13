import Foundation

/// Settings for configuring notification preferences
public struct NotificationSettings: Sendable {
    public var isEnabled: Bool
    public var reminderDaysInAdvance: [NotificationCategory: Int]
    public var enabledCategories: Set<NotificationCategory>
    public var quietHoursRanges: [QuietHoursRange] // Primary storage as ranges to preserve cross-midnight
    public var perPersonOverrides: [UUID: PersonReminderSettings]

    // Computed property for evaluation (converts to windows)
    public nonisolated var quietHoursWindows: [QuietHoursWindow] {
        get {
            quietHoursRanges.flatMap { $0.windows }
        }
        set {
            // Convert windows back to ranges, merging cross-midnight pairs
            quietHoursRanges = NotificationSettings.rangesFromWindows(newValue)
        }
    }

    /// Convert a list of windows back to ranges, merging cross-midnight pairs
    public nonisolated static func rangesFromWindows(_ windows: [QuietHoursWindow]) -> [QuietHoursRange] {
        let enabled = windows.filter { $0.isEnabled }
        guard !enabled.isEmpty else { return [] }

        // Group windows by base label (remove " (Late)" and " (Early)" suffixes)
        var grouped: [String: [QuietHoursWindow]] = [:]
        for window in enabled {
            let baseLabel = window.label
                .replacingOccurrences(of: " (Late)", with: "")
                .replacingOccurrences(of: " (Early)", with: "")
            grouped[baseLabel, default: []].append(window)
        }

        var ranges: [QuietHoursRange] = []

        for (baseLabel, group) in grouped {
            let sorted = group.sorted { $0.startMinutes < $1.startMinutes }

            // Look for cross-midnight pairs: one ending at 1440, one starting at 0
            if sorted.count == 2,
               let late = sorted.first(where: { $0.endMinutes == 1440 }),
               let early = sorted.first(where: { $0.startMinutes == 0 }),
               late.label.hasSuffix(" (Late)"),
               early.label.hasSuffix(" (Early)") {

                // Merge into single range
                let startHour = late.startMinutes / 60
                let startMinute = late.startMinutes % 60
                let endHour = early.endMinutes / 60
                let endMinute = early.endMinutes % 60

                ranges.append(QuietHoursRange(
                    id: late.id, // Use late window's ID
                    startHour: startHour,
                    startMinute: startMinute,
                    endHour: endHour,
                    endMinute: endMinute,
                    isEnabled: true,
                    label: baseLabel
                ))
            } else {
                // Convert each window to a range (for same-day windows)
                for window in sorted {
                    let startHour = window.startMinutes / 60
                    let startMinute = window.startMinutes % 60
                    let endHour = window.endMinutes / 60
                    let endMinute = window.endMinutes % 60

                    ranges.append(QuietHoursRange(
                        id: window.id,
                        startHour: startHour,
                        startMinute: startMinute,
                        endHour: endHour,
                        endMinute: endMinute,
                        isEnabled: true,
                        label: window.label
                    ))
                }
            }
        }

        return ranges
    }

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
        self.isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        self.reminderDaysInAdvance = try container.decodeIfPresent([NotificationCategory: Int].self, forKey: .reminderDaysInAdvance) ?? [
            .birthdays: 1,
            .workAnniversaries: 3,
            .customEvents: 1
        ]
        self.enabledCategories = try container.decodeIfPresent(Set<NotificationCategory>.self, forKey: .enabledCategories) ?? Set(NotificationCategory.allCases)

        // Handle migration from legacy formats
        if let quietHoursRanges = try container.decodeIfPresent([QuietHoursRange].self, forKey: .quietHoursRanges) {
            self.quietHoursRanges = quietHoursRanges
        } else if let quietHoursWindows = try container.decodeIfPresent([QuietHoursWindow].self, forKey: .quietHoursWindows) {
            // Migrate from QuietHoursWindow
            self.quietHoursRanges = NotificationSettings.rangesFromWindows(quietHoursWindows)
        } else if let legacyQuietHours = try container.decodeIfPresent([ClosedRange<Int>].self, forKey: .quietHours) {
            // Migrate from legacy hour ranges
            self.quietHoursRanges = legacyQuietHours.map { range in
                QuietHoursRange.from(hourRange: range)
            }
        } else {
            // Defaults
            self.quietHoursRanges = [
                QuietHoursRange(startHour: 22, endHour: 8, label: "Late Night")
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
