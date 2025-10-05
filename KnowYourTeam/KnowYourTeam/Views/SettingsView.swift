import SwiftUI
import KnowYourCore

/// Settings view for configuring biographical information display
struct SettingsView: View {
    @EnvironmentObject private var settingsService: SettingsService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                #if os(iOS)
                // iOS Background
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                #else
                // Simple liquid glass background - following successful + button approach
                Rectangle()
                    .fill(.regularMaterial)
                    .ignoresSafeArea()
                #endif
                
                Form {
                    Section {
                        SettingsToggleRow(
                            title: "Show Birthday",
                            icon: "gift.fill",
                            isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showBirthday },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.birthday, isVisible: newValue)
                                    }
                                }
                            )
                        )
                        
                        SettingsToggleRow(
                            title: "Show Age",
                            icon: "calendar.badge.clock",
                            isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showAge },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.age, isVisible: newValue)
                                    }
                                }
                            )
                        )
                        
                        SettingsToggleRow(
                            title: "Show Onboard Date",
                            icon: "calendar.badge.plus",
                            isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showOnboardDate },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.onboardDate, isVisible: newValue)
                                    }
                                }
                            )
                        )
                        
                        SettingsToggleRow(
                            title: "Show Years with Company",
                            icon: "building.2.fill",
                            isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showYearsWithCompany },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.yearsWithCompany, isVisible: newValue)
                                    }
                                }
                            )
                        )
                        
                        SettingsToggleRow(
                            title: "Show Relationships",
                            icon: "person.2.fill",
                            isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showRelationships },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.relationships, isVisible: newValue)
                                    }
                                }
                            )
                        )
                        
                        SettingsToggleRow(
                            title: "Show Custom Fields",
                            icon: "slider.horizontal.3",
                            isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showCustomFields },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.customFields, isVisible: newValue)
                                    }
                                }
                            )
                        )
                     } header: {
                         Text("Biographical Information Display")
                     }
                     
                     Section {
                         SettingsToggleRow(
                             title: "Enable Notifications",
                             icon: "bell.fill",
                             isOn: Binding(
                                 get: { settingsService.settings.notificationSettings.isEnabled },
                                 set: { newValue in
                                     Task {
                                         try? await settingsService.toggleNotificationsEnabled(newValue)
                                     }
                                 }
                             )
                         )
                         
                         NavigationLink(destination: NotificationSettingsDetailView()) {
                             HStack {
                                 Image(systemName: "bell.badge.fill")
                                     .font(.system(size: 16, weight: .medium))
                                     .foregroundColor(.accentColor)
                                     .frame(width: 20, height: 20)
                                 
                                 Text("Notification Settings")
                                     .font(.body)
                                 
                                 Spacer()
                                 
                                 Image(systemName: "chevron.right")
                                     .font(.system(size: 14, weight: .medium))
                                     .foregroundColor(.secondary)
                             }
                             .padding(.vertical, 2)
                         }
                     } header: {
                         Text("Notifications & Reminders")
                     }
                     
                     Section {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.accentColor)
                            
                            Text("Version")
                            
                            Spacer()
                            
                            Text("1.0.0")
                                .foregroundColor(.secondary)
                        }
                    } header: {
                        Text("About")
                    }
                }
                #if os(macOS)
                .formStyle(.grouped)
                .scrollContentBackground(.hidden)
                #endif
            }
            .navigationTitle("Settings")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
#else
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
            }
#endif
        }
        #if os(macOS)
        .frame(minWidth: 480, minHeight: 580)
        #endif
    }
}

// MARK: - Notification Settings Detail View

struct NotificationSettingsDetailView: View {
    @EnvironmentObject private var settingsService: SettingsService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                #if os(iOS)
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                #else
                Rectangle()
                    .fill(.regularMaterial)
                    .ignoresSafeArea()
                #endif
                
                Form {
                    Section {
                        ForEach(NotificationCategory.allCases, id: \.self) { category in
                            VStack(alignment: .leading, spacing: 8) {
                                SettingsToggleRow(
                                    title: category.displayName,
                                    icon: iconForCategory(category),
                                    isOn: Binding(
                                        get: { settingsService.settings.notificationSettings.enabledCategories.contains(category) },
                                        set: { newValue in
                                            Task {
                                                try? await settingsService.toggleNotificationCategory(category, isEnabled: newValue)
                                            }
                                        }
                                    )
                                )
                                
                                if settingsService.settings.notificationSettings.enabledCategories.contains(category) {
                                    HStack {
                                        Text("Remind me")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                        
                                        Spacer()
                                        
                                        Picker("", selection: Binding(
                                            get: { settingsService.settings.notificationSettings.reminderDaysInAdvance[category] ?? 1 },
                                            set: { newValue in
                                                Task {
                                                    try? await settingsService.updateReminderDays(for: category, days: newValue)
                                                }
                                            }
                                        )) {
                                            ForEach([1, 3, 7, 14], id: \.self) { days in
                                                Text(days == 1 ? "1 day" : "\(days) days").tag(days)
                                            }
                                        }
                                        .pickerStyle(.menu)
                                        .frame(width: 120)
                                    }
                                    .padding(.leading, 24)
                                }
                            }
                        }
                    } header: {
                        Text("Reminder Categories")
                    } footer: {
                        Text("Choose which types of events you want to be reminded about and how many days in advance.")
                    }
                    
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quiet Hours")
                                .font(.headline)
                            
                            Text("Notifications won't be shown during these hours.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            // This would be expanded with a proper time picker UI
                            // For now, just show current setting
                            if !settingsService.settings.notificationSettings.quietHours.isEmpty {
                                let rangesText = settingsService.settings.notificationSettings.quietHours
                                    .map { "\($0.lowerBound):00 - \($0.upperBound):00" }
                                    .joined(separator: ", ")
                                Text("Currently set to: \(rangesText)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            } else {
                                Text("Not configured")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    } header: {
                        Text("Quiet Hours")
                    }
                }
                #if os(macOS)
                .formStyle(.grouped)
                .scrollContentBackground(.hidden)
                #endif
            }
            .navigationTitle("Notification Settings")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
#else
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
            }
#endif
        }
        #if os(macOS)
        .frame(minWidth: 480, minHeight: 580)
        #endif
    }
    
    private func iconForCategory(_ category: NotificationCategory) -> String {
        switch category {
        case .birthdays: return "gift.fill"
        case .workAnniversaries: return "calendar.badge.clock"
        case .customEvents: return "star.fill"
        }
    }
}

/// Enhanced toggle row for settings with icon and improved styling
struct SettingsToggleRow: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.accentColor)
                .frame(width: 20, height: 20)
            
            Text(title)
                .font(.body)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Preview
#Preview {
    let persistenceService = InMemoryPersistenceService()
    let settingsService = SettingsService(persistenceService: persistenceService)
    
    return SettingsView()
        .environmentObject(settingsService)
}