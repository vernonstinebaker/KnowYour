import Foundation
import Combine

/// Service for managing application settings
@MainActor
public class SettingsService: ObservableObject {
    @Published public private(set) var settings: AppSettings
    @Published public private(set) var isLoading = false
    @Published public private(set) var error: Error?
    
    private let persistenceService: PersistenceManaging
    
    public init(persistenceService: PersistenceManaging) {
        self.persistenceService = persistenceService
        self.settings = AppSettings()
    }
    
    /// Load settings from persistence
    public func loadSettings() async {
        isLoading = true
        error = nil
        
        do {
            settings = try await persistenceService.loadSettings()
            isLoading = false
        } catch {
            self.error = error
            isLoading = false
            // Keep default settings on error
        }
    }
    
    /// Save current settings to persistence
    public func saveSettings() async throws {
        isLoading = true
        error = nil
        
        do {
            try await persistenceService.saveSettings(settings)
            isLoading = false
        } catch {
            self.error = error
            isLoading = false
            throw error
        }
    }
    
    /// Update biographical display settings
    public func updateBiographicalSettings(_ newSettings: BiographicalDisplaySettings) async throws {
        settings.biographicalDisplay = newSettings
        try await saveSettings()
    }
    
    /// Add a custom field definition
    public func addCustomFieldDefinition(_ definition: CustomFieldDefinition) async throws {
        settings.addCustomFieldDefinition(definition)
        try await saveSettings()
    }
    
    /// Remove a custom field definition
    public func removeCustomFieldDefinition(withId id: UUID) async throws {
        settings.removeCustomFieldDefinition(withId: id)
        try await saveSettings()
    }
    
    /// Update a custom field definition
    public func updateCustomFieldDefinition(_ definition: CustomFieldDefinition) async throws {
        settings.updateCustomFieldDefinition(definition)
        try await saveSettings()
    }
    
    /// Toggle visibility of a biographical field
    public func toggleBiographicalField(_ field: BiographicalField, isVisible: Bool) async throws {
        var display = settings.biographicalDisplay
        switch field {
        case .birthday:
            display.showBirthday = isVisible
        case .age:
            display.showAge = isVisible
        case .onboardDate:
            display.showOnboardDate = isVisible
        case .yearsWithCompany:
            display.showYearsWithCompany = isVisible

        case .relationships:
            display.showRelationships = isVisible
        case .customFields:
            display.showCustomFields = isVisible
        }
        settings.biographicalDisplay = display
        try await saveSettings()
    }
    
    /// Update the display order of biographical fields
    public func updateFieldDisplayOrder(_ newOrder: [BiographicalField]) async throws {
        var display = settings.biographicalDisplay
        display.fieldDisplayOrder = newOrder
        settings.biographicalDisplay = display
        try await saveSettings()
    }
    
    /// Update notification settings
    public func updateNotificationSettings(_ newSettings: NotificationSettings) async throws {
        settings.notificationSettings = newSettings
        try await saveSettings()
    }
    
    /// Toggle notification category
    public func toggleNotificationCategory(_ category: NotificationCategory, isEnabled: Bool) async throws {
        var notificationSettings = settings.notificationSettings
        if isEnabled {
            notificationSettings.enabledCategories.insert(category)
        } else {
            notificationSettings.enabledCategories.remove(category)
        }
        settings.notificationSettings = notificationSettings
        try await saveSettings()
    }
    
    /// Update reminder days in advance for a category
    public func updateReminderDays(for category: NotificationCategory, days: Int) async throws {
        var notificationSettings = settings.notificationSettings
        notificationSettings.reminderDaysInAdvance[category] = days
        settings.notificationSettings = notificationSettings
        try await saveSettings()
    }
    
    /// Set per-person reminder override
    public func setPersonReminderOverride(personId: UUID, settings: PersonReminderSettings?) async throws {
        var notificationSettings = self.settings.notificationSettings
        if let settings = settings {
            notificationSettings.perPersonOverrides[personId] = settings
        } else {
            notificationSettings.perPersonOverrides.removeValue(forKey: personId)
        }
        self.settings.notificationSettings = notificationSettings
        try await saveSettings()
    }
    
    /// Toggle notifications enabled/disabled
    public func toggleNotificationsEnabled(_ isEnabled: Bool) async throws {
        var notificationSettings = settings.notificationSettings
        notificationSettings.isEnabled = isEnabled
        settings.notificationSettings = notificationSettings
        try await saveSettings()
    }
    
    /// Update quiet hours windows
    public func updateQuietHoursWindows(_ windows: [QuietHoursWindow]) async throws {
        var notificationSettings = settings.notificationSettings
        notificationSettings.quietHoursWindows = windows
        settings.notificationSettings = notificationSettings
        try await saveSettings()
    }
    
    /// Add a quiet hours window
    public func addQuietHoursWindow(_ window: QuietHoursWindow) async throws {
        var notificationSettings = settings.notificationSettings
        notificationSettings.quietHoursWindows.append(window)
        settings.notificationSettings = notificationSettings
        try await saveSettings()
    }
    
    /// Remove a quiet hours window
    public func removeQuietHoursWindow(id: UUID) async throws {
        var notificationSettings = settings.notificationSettings
        notificationSettings.quietHoursWindows.removeAll { $0.id == id }
        settings.notificationSettings = notificationSettings
        try await saveSettings()
    }
    
    /// Update a quiet hours window
    public func updateQuietHoursWindow(_ window: QuietHoursWindow) async throws {
        var notificationSettings = settings.notificationSettings
        if let index = notificationSettings.quietHoursWindows.firstIndex(where: { $0.id == window.id }) {
            notificationSettings.quietHoursWindows[index] = window
            settings.notificationSettings = notificationSettings
            try await saveSettings()
        }
    }
    
    /// Toggle quiet hours window enabled/disabled
    public func toggleQuietHoursWindowEnabled(id: UUID) async throws {
        var notificationSettings = settings.notificationSettings
        if let index = notificationSettings.quietHoursWindows.firstIndex(where: { $0.id == id }) {
            notificationSettings.quietHoursWindows[index].isEnabled.toggle()
            settings.notificationSettings = notificationSettings
            try await saveSettings()
        }
    }
}
public extension SettingsService {
    /// Get the visible biographical fields in display order
    var visibleBiographicalFields: [BiographicalField] {
        settings.biographicalDisplay.fieldDisplayOrder.filter { field in
            switch field {
            case .birthday:
                return settings.biographicalDisplay.showBirthday
            case .age:
                return settings.biographicalDisplay.showAge
            case .onboardDate:
                return settings.biographicalDisplay.showOnboardDate
            case .yearsWithCompany:
                return settings.biographicalDisplay.showYearsWithCompany

            case .relationships:
                return settings.biographicalDisplay.showRelationships
            case .customFields:
                return settings.biographicalDisplay.showCustomFields
            }
        }
    }
    
    /// Get visible custom field definitions
    var visibleCustomFieldDefinitions: [CustomFieldDefinition] {
        settings.visibleCustomFieldDefinitions.filter { definition in
            settings.biographicalDisplay.visibleCustomFields.contains(definition.name)
        }
    }
    
    // MARK: - Export / Import
    func exportSettings(prettyPrinted: Bool = false) throws -> Data {
        let dto = AppSettingsDTO(model: settings)
        let encoder = JSONEncoder()
        if prettyPrinted { encoder.outputFormatting = [.prettyPrinted, .sortedKeys] }
        return try encoder.encode(dto)
    }
    
    func importSettings(from data: Data) throws {
        let decoder = JSONDecoder()
        let dto = try decoder.decode(AppSettingsDTO.self, from: data)
        self.settings = dto.toModel()
    }
}