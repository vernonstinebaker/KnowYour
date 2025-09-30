import SwiftUI
import KnowYourCore

/// Settings view for configuring biographical information display
struct SettingsView: View {
    @EnvironmentObject private var settingsService: SettingsService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Teams") {
                    // Team deletion management
                    TeamManagementSection()
                }
                
                Section("Biographical Information Display") {
                    Toggle("Show Birthday", isOn: Binding(
                        get: { settingsService.settings.biographicalDisplay.showBirthday },
                        set: { newValue in
                            Task {
                                try? await settingsService.toggleBiographicalField(.birthday, isVisible: newValue)
                            }
                        }
                    ))
                    
                    Toggle("Show Age", isOn: Binding(
                        get: { settingsService.settings.biographicalDisplay.showAge },
                        set: { newValue in
                            Task {
                                try? await settingsService.toggleBiographicalField(.age, isVisible: newValue)
                            }
                        }
                    ))
                    
                    Toggle("Show Onboard Date", isOn: Binding(
                        get: { settingsService.settings.biographicalDisplay.showOnboardDate },
                        set: { newValue in
                            Task {
                                try? await settingsService.toggleBiographicalField(.onboardDate, isVisible: newValue)
                            }
                        }
                    ))
                    
                    Toggle("Show Years with Company", isOn: Binding(
                        get: { settingsService.settings.biographicalDisplay.showYearsWithCompany },
                        set: { newValue in
                            Task {
                                try? await settingsService.toggleBiographicalField(.yearsWithCompany, isVisible: newValue)
                            }
                        }
                    ))
                    
                    Toggle("Show Title History", isOn: Binding(
                        get: { settingsService.settings.biographicalDisplay.showTitleHistory },
                        set: { newValue in
                            Task {
                                try? await settingsService.toggleBiographicalField(.titleHistory, isVisible: newValue)
                            }
                        }
                    ))
                    
                    Toggle("Show Relationships", isOn: Binding(
                        get: { settingsService.settings.biographicalDisplay.showRelationships },
                        set: { newValue in
                            Task {
                                try? await settingsService.toggleBiographicalField(.relationships, isVisible: newValue)
                            }
                        }
                    ))
                    
                    Toggle("Show Custom Fields", isOn: Binding(
                        get: { settingsService.settings.biographicalDisplay.showCustomFields },
                        set: { newValue in
                            Task {
                                try? await settingsService.toggleBiographicalField(.customFields, isVisible: newValue)
                            }
                        }
                    ))
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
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
                ToolbarItem {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
#endif
        }
        #if os(macOS)
        .frame(minWidth: 400, minHeight: 500)
        #endif
    }
}

// MARK: - Preview
#Preview {
    let persistenceService = InMemoryPersistenceService()
    let settingsService = SettingsService(persistenceService: persistenceService)
    
    return SettingsView()
        .environmentObject(settingsService)
}