import SwiftUI
import KnowYourCore
import UserNotifications

/// Settings view for configuring biographical information display
struct SettingsView: View {
    @EnvironmentObject private var settingsService: SettingsService
    @EnvironmentObject private var notificationService: NotificationService
     @Environment(\.dismiss) private var dismiss
     @Environment(\.dynamicTypeSize) private var dynamicTypeSize
     @Environment(\.accessibilityReduceMotion) private var reduceMotion
     @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
     @Environment(\.colorScheme) private var colorScheme
    
    @State private var showingPermissionAlert = false
    @State private var permissionAlertMessage = ""
    @State private var showingNotificationSettings = false

    var body: some View {
        ZStack {
            #if os(iOS)
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            #else
            LiquidGlassSheetBackground()
            #endif

            Form {
                Section {
                    HStack {
                         Image(systemName: "gift.fill")
                                 .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                                 .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                             Text("Show Birthday")
                                 .font(DesignTokens.Typography.body)
                            
                            Spacer()
                            
                            Toggle(isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showBirthday },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.birthday, isVisible: newValue)
                                    }
                                }
                            )) {
                                EmptyView()
                            }
                            .toggleStyle(.switch)
                        }
                        
                        HStack {
                             Image(systemName: "calendar.badge.clock")
                                 .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                                 .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                             Text("Show Age")
                                 .font(DesignTokens.Typography.body)
                            
                            Spacer()
                            
                            Toggle(isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showAge },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.age, isVisible: newValue)
                                    }
                                }
                            )) {
                                EmptyView()
                            }
                            .toggleStyle(.switch)
                        }
                        
                        HStack {
                             Image(systemName: "calendar.badge.plus")
                                 .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                                 .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                             Text("Show Onboard Date")
                                 .font(DesignTokens.Typography.body)
                            
                            Spacer()
                            
                            Toggle(isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showOnboardDate },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.onboardDate, isVisible: newValue)
                                    }
                                }
                            )) {
                                EmptyView()
                            }
                            .toggleStyle(.switch)
                        }
                        
                        HStack {
                             Image(systemName: "building.2.fill")
                                 .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                                 .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                             Text("Show Years with Company")
                                 .font(DesignTokens.Typography.body)
                            
                            Spacer()
                            
                            Toggle(isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showYearsWithCompany },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.yearsWithCompany, isVisible: newValue)
                                    }
                                }
                            )) {
                                EmptyView()
                            }
                            .toggleStyle(.switch)
                        }
                        
                        HStack {
                             Image(systemName: "person.2.fill")
                                 .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                                 .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                             Text("Show Relationships")
                                 .font(DesignTokens.Typography.body)
                            
                            Spacer()
                            
                            Toggle(isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showRelationships },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.relationships, isVisible: newValue)
                                    }
                                }
                            )) {
                                EmptyView()
                            }
                            .toggleStyle(.switch)
                        }
                        
                        HStack {
                             Image(systemName: "slider.horizontal.3")
                                 .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                                 .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                             Text("Show Custom Fields")
                                 .font(DesignTokens.Typography.body)
                            
                            Spacer()
                            
                            Toggle(isOn: Binding(
                                get: { settingsService.settings.biographicalDisplay.showCustomFields },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleBiographicalField(.customFields, isVisible: newValue)
                                    }
                                }
                            )) {
                                EmptyView()
                            }
                            .toggleStyle(.switch)
                        }
                    } header: {
                        Text("Biographical Information Display")
                    }
                    
                    Section {
                        HStack {
                             Image(systemName: "bell.fill")
                                 .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                                 .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                             Text("Enable Notifications")
                                 .font(DesignTokens.Typography.body)
                            
                            Spacer()
                            
                            Toggle(isOn: Binding(
                                get: { settingsService.settings.notificationSettings.isEnabled },
                                set: { newValue in
                                    Task {
                                        try? await settingsService.toggleNotificationsEnabled(newValue)
                                        // Request permission when enabling notifications
                                        if newValue {
                                            await requestNotificationPermission()
                                        }
                                    }
                                }
                            )) {
                                EmptyView()
                            }
                            .toggleStyle(.switch)
                        }
                        
                        // Permission status and manual request
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                            HStack {
                             Text("Permission Status")
                                 .font(DesignTokens.Typography.subheadline)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                 Text(permissionStatusText)
                                     .font(DesignTokens.Typography.subheadline)
                                    .foregroundColor(permissionStatusColor)
                            }
                            
                            if !notificationService.isAuthorized {
                                 Button(action: {
                                     Task {
                                         await requestNotificationPermission()
                                     }
                                 }) {
                                     Text("Request Permission")
                                         .font(DesignTokens.Typography.subheadline)
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                        
                        Button(action: { showingNotificationSettings = true }) {
                            HStack {
                                 Image(systemName: "bell.badge.fill")
                                     .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                                     .foregroundColor(.accentColor)
                                    .frame(width: 20, height: 20)
                                
                             Text("Notification Settings")
                                 .font(DesignTokens.Typography.body)
                                 .foregroundColor(.primary)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, DesignTokens.Spacing.xs)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    } header: {
                        Text("Notifications & Reminders")
                    }
                    
                    Section {
                        HStack {
                             Image(systemName: "info.circle.fill")
                                 .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .regular, dynamicTypeSize: dynamicTypeSize))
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
            .alert("Notification Permission", isPresented: $showingPermissionAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(permissionAlertMessage)
            }
        .sheet(isPresented: $showingNotificationSettings) {
            NotificationSettingsDetailView()
        }
        #if os(macOS)
        .frame(minWidth: 480, minHeight: 580)
        #endif
    }
    
    /// Computed property for permission status text
    private var permissionStatusText: String {
        switch notificationService.authorizationStatus {
        case .authorized:
            return "Authorized"
        case .denied:
            return "Denied"
        case .notDetermined:
            return "Not Requested"
        case .provisional:
            return "Provisional"
        #if os(iOS)
        case .ephemeral:
            return "Ephemeral"
        #endif
        @unknown default:
            return "Unknown"
        }
    }
    
    /// Computed property for permission status color
    private var permissionStatusColor: Color {
        switch notificationService.authorizationStatus {
        case .authorized:
            return .green
        case .denied:
            return .red
        default:
            return .orange
        }
    }
    
    /// Request notification permission with user feedback
    private func requestNotificationPermission() async {
        do {
            let granted = try await notificationService.ensureAuthorization()
            if granted {
                permissionAlertMessage = "Notification permission granted! You will now receive reminders for birthdays, work anniversaries, and other important events."
            } else {
                permissionAlertMessage = "Notification permission was denied. You can enable notifications later in Settings > Notifications."
            }
        } catch {
            permissionAlertMessage = "Failed to request notification permission: \(error.localizedDescription)"
        }
        
        showingPermissionAlert = true
    }
}

// MARK: - Notification Settings Detail View

struct NotificationSettingsDetailView: View {
    @EnvironmentObject private var settingsService: SettingsService
    @EnvironmentObject private var notificationService: NotificationService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        NavigationStack {
            ZStack {
                #if os(iOS)
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                #else
                LiquidGlassSheetBackground()
                #endif
                
                Form {
                    if !notificationService.isAuthorized {
                        Section {
                            VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
                                Text("Notifications are not enabled")
                                    .font(DesignTokens.Typography.headline)
                                    .foregroundColor(.primary)
                                
                                Text("To receive reminders for birthdays and other events, you need to allow notifications.")
                                    .font(DesignTokens.Typography.body)
                                    .foregroundColor(.secondary)
                                
                                Button("Enable Notifications") {
                                    Task {
                                        do {
                                            _ = try await notificationService.requestAuthorization()
                                        } catch {
                                            // Handle error - could show alert
                                            print("Failed to request authorization: \(error)")
                                        }
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                .accessibilityIdentifier("notification.settings.enable.button")
                            }
                        } header: {
                            Text("Permissions")
                        }
                    }
                    
                Section {
                    ForEach(NotificationCategory.allCases, id: \ .self) { category in
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                            HStack {
                                 Image(systemName: iconForCategory(category))
                                     .font(DesignTokens.Typography.scaledSystem(size: 16, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                                     .foregroundColor(.accentColor)
                                    .frame(width: 20, height: 20)
                                
                                 Text(category.displayName)
                                     .font(DesignTokens.Typography.body)
                                
                                Spacer()
                                
                                Toggle(isOn: Binding(
                                    get: { settingsService.settings.notificationSettings.enabledCategories.contains(category) },
                                    set: { newValue in
                                        Task {
                                            try? await settingsService.toggleNotificationCategory(category, isEnabled: newValue)
                                        }
                                    }
                                )) {
                                    EmptyView()
                                }
                                .toggleStyle(.switch)
                            }
                            
                            if settingsService.settings.notificationSettings.enabledCategories.contains(category) {
                                HStack {
                                 Text("Remind me")
                                         .font(DesignTokens.Typography.subheadline)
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
                                        ForEach([1, 3, 7, 14], id: \ .self) { days in
                                            Text(days == 1 ? "1 day" : "\(days) days").tag(days)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                    .frame(width: 120)
                                }
                                .padding(.leading, DesignTokens.Spacing.xxl)
                            }
                        }
                    }
                } header: {
                    Text("Reminder Categories")
                } footer: {
                    Text("Choose which types of events you want to be reminded about and how many days in advance.")
                }
                
                Section {
                    QuietHoursInlineEditor()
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

/// Inline editor for quiet hours ranges, consistent with profile editing patterns
struct QuietHoursInlineEditor: View {
    @EnvironmentObject private var settingsService: SettingsService
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    @State private var newRangeDraft: QuietHoursRange? = nil
    @State private var editingRangeDraft: QuietHoursRange? = nil
    @State private var errorMessage: String?
    
    // MARK: - Cross-Platform Background Colors


    init(showDraftEditor: Bool = false) {
        if showDraftEditor {
            _newRangeDraft = State(initialValue: QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Do Not Disturb"))
        }
    }
    
    private var ranges: [QuietHoursRange] {
        settingsService.settings.notificationSettings.quietHoursRanges
    }
    
    // Display ranges directly (no merging needed since stored as ranges)
    private var displayRanges: [QuietHoursRange] {
        ranges
    }
    
    var body: some View {
        VStack(spacing: DesignTokens.Spacing.l) {
            if displayRanges.isEmpty && newRangeDraft == nil && editingRangeDraft == nil {
                emptyStateView
            } else {
                rangesList
            }
            
            if newRangeDraft != nil {
                newRangeEditor(draft: $newRangeDraft)
            } else if editingRangeDraft != nil {
                editor(draft: $editingRangeDraft)
            } else {
                addRangeButton
            }
        }
        .alert("Error", isPresented: .constant(errorMessage != nil)) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            if let errorMessage = errorMessage {
                Text(errorMessage)
            }
        }
    }
    
    @ViewBuilder
    private var emptyStateView: some View {
        EmptyStateComponent(configuration: .quietHoursEmpty())
    }
    
    @ViewBuilder
    private var rangesList: some View {
        VStack(spacing: DesignTokens.Spacing.m) {
            ForEach(displayRanges, id: \ .id) { range in
                rangeDisplayRow(range)
            }
        }
    }
    
    private func setEnabled(for range: QuietHoursRange, to enabled: Bool) async throws {
        var updated = range
        updated.isEnabled = enabled
        try await settingsService.updateQuietHoursRange(updated)
    }
    
    private func remove(range: QuietHoursRange) async throws {
        try await settingsService.removeQuietHoursRange(id: range.id)
    }
    
    private func rangeDisplayRow(_ range: QuietHoursRange) -> some View {
        HStack(spacing: DesignTokens.Spacing.m) {
            Toggle(isOn: Binding(
                get: { range.isEnabled },
                set: { newValue in
                    Task {
                        do {
                            try await setEnabled(for: range, to: newValue)
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                }
            )) {
                EmptyView()
            }
            .toggleStyle(.switch)
            .accessibilityLabel("Enable \(range.label)")
            
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(range.label)
                    .font(DesignTokens.Typography.subheadline)
                    .foregroundColor(range.isEnabled ? .primary : .secondary)
                
                let startTime = String(format: "%02d:%02d", range.startHour, range.startMinute)
                let endTime = String(format: "%02d:%02d", range.endHour, range.endMinute)
                Text("\(startTime) - \(endTime)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: DesignTokens.Spacing.s) {
                Button("Edit") {
                    editingRangeDraft = range
                }
                .font(.caption)
                .foregroundColor(.accentColor)
                .accessibilityIdentifier("quiet.hours.edit.\(range.id)")
                
                Button(role: .destructive) {
                    Task {
                        do {
                            try await remove(range: range)
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("quiet.hours.delete.\(range.id)")
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.m)
        .padding(.vertical, DesignTokens.Spacing.s)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("quiet.hours.range.\(range.id)")
    }
    
    private func editor(draft: Binding<QuietHoursRange?>) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            HStack(alignment: .top, spacing: DesignTokens.Spacing.m) {
                VStack(alignment: .leading, spacing: 8) {

                    HStack(spacing: DesignTokens.Spacing.m) {
                        DatePicker(
                            "Start Time",
                            selection: Binding(
                                get: { 
                                    let range = draft.wrappedValue ?? QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0)
                                    return Calendar.current.date(bySettingHour: range.startHour, minute: range.startMinute, second: 0, of: Date()) ?? Date()
                                },
                                set: { date in
                                    let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                                    if draft.wrappedValue != nil {
                                        draft.wrappedValue!.startHour = components.hour ?? 22
                                        draft.wrappedValue!.startMinute = components.minute ?? 0
                                    }
                                }
                            ),
                            displayedComponents: .hourAndMinute
                        )
                        .labelsHidden()
                        .accessibilityIdentifier("quiet.hours.new.start")
                        
                        DatePicker(
                            "End Time",
                            selection: Binding(
                                get: { 
                                    let range = draft.wrappedValue ?? QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0)
                                    return Calendar.current.date(bySettingHour: range.endHour, minute: range.endMinute, second: 0, of: Date()) ?? Date()
                                },
                                set: { date in
                                    let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                                    if draft.wrappedValue != nil {
                                        draft.wrappedValue!.endHour = components.hour ?? 8
                                        draft.wrappedValue!.endMinute = components.minute ?? 0
                                    }
                                }
                            ),
                            displayedComponents: .hourAndMinute
                        )
                        .labelsHidden()
                        .accessibilityIdentifier("quiet.hours.new.end")
                    }
                    
                    Toggle("Enabled", isOn: Binding(
                        get: { draft.wrappedValue?.isEnabled ?? true },
                        set: { newValue in
                            if draft.wrappedValue != nil {
                                draft.wrappedValue!.isEnabled = newValue
                            }
                        }
                    ))
                        .toggleStyle(.switch)
                        .accessibilityIdentifier("quiet.hours.new.enabled")
                }
                
                Button(role: .destructive) {
                    newRangeDraft = nil
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("quiet.hours.new.cancel")
                
                Button("Save") {
                    if let range = draft.wrappedValue {
                        Task {
                            do {
                                if editingRangeDraft != nil {
                                    // Editing existing
                                    try await settingsService.updateQuietHoursRange(range)
                                } else {
                                    // Adding new
                                    try await settingsService.addQuietHoursRange(range)
                                }
                                editingRangeDraft = nil
                                newRangeDraft = nil
                            } catch {
                                errorMessage = error.localizedDescription
                            }
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .font(.caption)
            }
        }
        .padding(DesignTokens.Spacing.m)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous)
                .background(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
        .accessibilityIdentifier("quiet.hours.new.container")
    }
    
    private func newRangeEditor(draft: Binding<QuietHoursRange?>) -> some View {
        editor(draft: draft)
    }
    
    @ViewBuilder
    private var addRangeButton: some View {
        Button {
            newRangeDraft = QuietHoursRange(startHour: 13, startMinute: 0, endHour: 15, endMinute: 0, label: "Quiet Time")
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Add Quiet Hours")
            }
            .font(DesignTokens.Typography.subheadline)
            .foregroundColor(.accentColor)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("quiet.hours.add.button")
    }
}

#Preview {
    let persistenceService = InMemoryPersistenceService()
    let settingsService = SettingsService(persistenceService: persistenceService)
    let notificationService = NotificationService()
    
    return SettingsView()
        .environmentObject(settingsService)
        .environmentObject(notificationService)
}
