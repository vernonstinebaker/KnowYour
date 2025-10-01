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
                    .fill(.regularMaterial.opacity(0.6))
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
                            title: "Show Title History",
                            icon: "list.clipboard.fill",
                            isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showTitleHistory },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.titleHistory, isVisible: newValue)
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

// MARK: - Supporting Views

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