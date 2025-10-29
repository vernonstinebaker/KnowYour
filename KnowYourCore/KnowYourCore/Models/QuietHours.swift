import Foundation

/// Represents a configurable quiet hours time range
public struct QuietHoursRange: Sendable, Identifiable {
    public var id: UUID
    public var startHour: Int
    public var startMinute: Int
    public var endHour: Int
    public var endMinute: Int
    public var isEnabled: Bool
    public var label: String
    
    public nonisolated init(
        id: UUID = UUID(),
        startHour: Int,
        startMinute: Int = 0,
        endHour: Int,
        endMinute: Int = 0,
        isEnabled: Bool = true,
        label: String = ""
    ) {
        self.id = id
        self.startHour = startHour
        self.startMinute = startMinute
        self.endHour = endHour
        self.endMinute = endMinute
        self.isEnabled = isEnabled
        self.label = label
    }
    
    /// Create a quiet hours range from a simple hour range (for backward compatibility)
    public nonisolated static func from(hourRange: ClosedRange<Int>, label: String = "") -> QuietHoursRange {
        return QuietHoursRange(
            startHour: hourRange.lowerBound,
            startMinute: 0,
            endHour: hourRange.upperBound,
            endMinute: 0,
            isEnabled: true,
            label: label
        )
    }
    
    /// Convert to a simple hour range (for backward compatibility)
    /// Returns nil for midnight-crossing ranges that cannot be represented as a simple ClosedRange
    public nonisolated var hourRange: ClosedRange<Int>? {
        // For backward compatibility, allow endHour = 24 as a sentinel for "end of day"
        let effectiveEndHour = endHour == 24 ? 24 : endHour
        guard startMinute == 0 && endMinute == 0 && startHour <= effectiveEndHour else {
            return nil
        }
        return startHour...effectiveEndHour
    }
    
    /// Check if a given time (hour, minute) falls within this quiet hours range
    public func contains(hour: Int, minute: Int) -> Bool {
        guard isEnabled else { return false }
        
        let currentMinutes = hour * 60 + minute
        let startMinutes = startHour * 60 + startMinute
        let endMinutes = endHour * 60 + endMinute
        
        if startMinutes <= endMinutes {
            // Same day range
            return currentMinutes >= startMinutes && currentMinutes <= endMinutes
        } else {
            // Range crosses midnight
            return currentMinutes >= startMinutes || currentMinutes <= endMinutes
        }
    }
}

extension QuietHoursRange: Codable {
    public nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.startHour = try container.decode(Int.self, forKey: .startHour)
        self.startMinute = try container.decodeIfPresent(Int.self, forKey: .startMinute) ?? 0
        self.endHour = try container.decode(Int.self, forKey: .endHour)
        self.endMinute = try container.decodeIfPresent(Int.self, forKey: .endMinute) ?? 0
        self.isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        self.label = try container.decodeIfPresent(String.self, forKey: .label) ?? ""
    }
    
    public nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(startHour, forKey: .startHour)
        try container.encode(startMinute, forKey: .startMinute)
        try container.encode(endHour, forKey: .endHour)
        try container.encode(endMinute, forKey: .endMinute)
        try container.encode(isEnabled, forKey: .isEnabled)
        try container.encode(label, forKey: .label)
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, startHour, startMinute, endHour, endMinute, isEnabled, label
    }
}

/// Represents a quiet hours window as minutes since midnight (half-open interval [start, end))
/// - Note: Half-open intervals prevent overlap ambiguity and simplify merging.
/// - Invariants: 0 <= start < end <= 1440, where 1440 = 24*60 (end of day)
public struct QuietHoursWindow: Sendable, Identifiable, Hashable {
    public var id: UUID
    public var startMinutes: Int
    public var endMinutes: Int
    public var isEnabled: Bool
    public var label: String

    public nonisolated init(
        id: UUID = UUID(),
        startMinutes: Int,
        endMinutes: Int,
        isEnabled: Bool = true,
        label: String = ""
    ) {
        precondition(0 <= startMinutes && startMinutes < endMinutes && endMinutes <= 1440,
                    "Invalid quiet hours window: start=\(startMinutes), end=\(endMinutes)")
        self.id = id
        self.startMinutes = startMinutes
        self.endMinutes = endMinutes
        self.isEnabled = isEnabled
        self.label = label
    }

    /// Check if this window contains the given time (minutes since midnight)
    public func contains(minutesSinceMidnight: Int) -> Bool {
        guard isEnabled else { return false }
        return startMinutes <= minutesSinceMidnight && minutesSinceMidnight < endMinutes
    }

    /// Duration in minutes
    public var durationMinutes: Int {
        endMinutes - startMinutes
    }
}

extension QuietHoursWindow: Codable {
    public nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.startMinutes = try container.decode(Int.self, forKey: .startMinutes)
        self.endMinutes = try container.decode(Int.self, forKey: .endMinutes)
        self.isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        self.label = try container.decodeIfPresent(String.self, forKey: .label) ?? ""
        // Validate invariants post-decode
        precondition(0 <= startMinutes && startMinutes < endMinutes && endMinutes <= 1440,
                    "Decoded invalid quiet hours window")
    }

    public nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(startMinutes, forKey: .startMinutes)
        try container.encode(endMinutes, forKey: .endMinutes)
        try container.encode(isEnabled, forKey: .isEnabled)
        try container.encode(label, forKey: .label)
    }

    private enum CodingKeys: String, CodingKey {
        case id, startMinutes, endMinutes, isEnabled, label
    }
}

/// Protocol for evaluating quiet hours and finding next allowed delivery times
@MainActor
public protocol QuietHoursEvaluating {
    /// Check if the given date falls within quiet hours
    func isQuiet(at date: Date, windows: [QuietHoursWindow]) -> Bool

    /// Find the next allowed delivery date after the given date, avoiding quiet hours
    func nextAllowedDeliveryDate(from date: Date, ranges: [QuietHoursRange]) -> Date

    /// Normalize a list of windows (merge overlaps, sort, remove disabled)
    func normalize(windows: [QuietHoursWindow]) -> [QuietHoursWindow]
}

/// Concrete implementation of quiet hours evaluation
@MainActor
public struct QuietHoursEngine: QuietHoursEvaluating {
    private let calendar: Calendar

    public init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    public func isQuiet(at date: Date, windows: [QuietHoursWindow]) -> Bool {
        let minutesSinceMidnight = minutesSinceMidnight(for: date)
        let normalized = normalize(windows: windows)
        return normalized.contains { $0.contains(minutesSinceMidnight: minutesSinceMidnight) }
    }

    public func nextAllowedDeliveryDate(from date: Date, ranges: [QuietHoursRange]) -> Date {
        let enabledRanges = ranges.filter { $0.isEnabled }
        guard !enabledRanges.isEmpty else { return date }

        // If the requested time is not during quiet hours, deliver immediately
        for range in enabledRanges {
            if range.contains(hour: calendar.component(.hour, from: date), minute: calendar.component(.minute, from: date)) {
                // Time is during quiet hours, find the next allowed time
                let dayStart = calendar.startOfDay(for: date)
                let currentMinutes = calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
                let startMinutes = range.startHour * 60 + range.startMinute
                let endMinutes = range.endHour * 60 + range.endMinute

                if startMinutes <= endMinutes {
                    // Same day range
                    let endOfQuietMinutes = endMinutes
                    if currentMinutes < endOfQuietMinutes {
                        // Move to end of quiet period today
                        return calendar.date(byAdding: .minute, value: endOfQuietMinutes, to: dayStart) ?? date
                    }
                } else {
                    // Cross-midnight range
                    if currentMinutes >= startMinutes {
                        // In late portion (after midnight crossing), move to end of early portion tomorrow
                        let tomorrow = calendar.date(byAdding: .day, value: 1, to: dayStart)!
                        return calendar.date(byAdding: .minute, value: endMinutes, to: tomorrow) ?? date
                    } else if currentMinutes <= endMinutes {
                        // In early portion, move to end of early portion today
                        return calendar.date(byAdding: .minute, value: endMinutes, to: dayStart) ?? date
                    }
                }
                // If we reach here, time is not in this range, continue checking
            }
        }

        // Time is not in any quiet hours range, deliver at requested time
        return date
    }

    public func normalize(windows: [QuietHoursWindow]) -> [QuietHoursWindow] {
        let enabled = windows.filter { $0.isEnabled }
        guard !enabled.isEmpty else { return [] }

        // Sort by start time
        let sorted = enabled.sorted { $0.startMinutes < $1.startMinutes }

        var merged: [QuietHoursWindow] = []
        var current = sorted[0]

        for next in sorted.dropFirst() {
            if current.endMinutes >= next.startMinutes {
                // Overlap or adjacent: merge
                current = QuietHoursWindow(
                    id: current.id, // Keep first ID
                    startMinutes: current.startMinutes,
                    endMinutes: max(current.endMinutes, next.endMinutes),
                    isEnabled: true,
                    label: current.label.isEmpty ? next.label : current.label
                )
            } else {
                merged.append(current)
                current = next
            }
        }
        merged.append(current)

        return merged
    }

    private func minutesSinceMidnight(for date: Date) -> Int {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }
}

// MARK: - Legacy Bridging (to be removed after migration)

extension QuietHoursRange {
    /// Convert to normalized windows (handles cross-midnight by splitting)
    public nonisolated var windows: [QuietHoursWindow] {
        let startMinutes = startHour * 60 + startMinute
        let endMinutes = endHour * 60 + endMinute

        if startMinutes < endMinutes {
            // Same day
            return [QuietHoursWindow(
                id: id,
                startMinutes: startMinutes,
                endMinutes: endMinutes,
                isEnabled: isEnabled,
                label: label
            )]
        } else {
            // Cross-midnight: split into two windows
            var windows = [QuietHoursWindow(
                id: id,
                startMinutes: startMinutes,
                endMinutes: 1440, // End of day
                isEnabled: isEnabled,
                label: label + " (Late)"
            )]
            
            // Only create the early window if endMinutes > 0
            if endMinutes > 0 {
                windows.append(QuietHoursWindow(
                    id: UUID(), // New ID for second window
                    startMinutes: 0,
                    endMinutes: endMinutes,
                    isEnabled: isEnabled,
                    label: label + " (Early)"
                ))
            }
            
            return windows
        }
    }
}

extension Array where Element == QuietHoursWindow {
    /// Attempt to convert back to legacy ranges (for UI compatibility)
    /// Returns nil if conversion would lose information (e.g., split cross-midnight)
    public var legacyRanges: [QuietHoursRange]? {
        // TODO: Implement if needed for UI bridging
        return nil
    }
}