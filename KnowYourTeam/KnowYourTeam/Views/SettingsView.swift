import SwiftUI
import KnowYourCore
import UserNotifications

/// Settings view for configuring biographical information display
struct SettingsView: View {
    @EnvironmentObject private var settingsService: SettingsService
    @EnvironmentObject private var notificationService: NotificationService
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingPermissionAlert = false
    @State private var permissionAlertMessage = ""
    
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
                        HStack {
                            Image(systemName: "gift.fill")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                            Text("Show Birthday")
                                .font(.body)
                            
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
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                            Text("Show Age")
                                .font(.body)
                            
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
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                            Text("Show Onboard Date")
                                .font(.body)
                            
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
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                            Text("Show Years with Company")
                                .font(.body)
                            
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
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                            Text("Show Relationships")
                                .font(.body)
                            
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
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                            Text("Show Custom Fields")
                                .font(.body)
                            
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
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.accentColor)
                                .frame(width: 20, height: 20)
                            
                            Text("Enable Notifications")
                                .font(.body)
                            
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
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Permission Status")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                Text(permissionStatusText)
                                    .font(.subheadline)
                                    .foregroundColor(permissionStatusColor)
                            }
                            
                            if !notificationService.isAuthorized {
                                Button(action: {
                                    Task {
                                        await requestNotificationPermission()
                                    }
                                }) {
                                    Text("Request Permission")
                                        .font(.subheadline)
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                        
                        NavigationLink(destination: NotificationSettingsDetailView()) {
                            HStack {
                                Image(systemName: "bell.badge.fill")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.accentColor)
                                    .frame(width: 20, height: 20)
                                
                                Text("Notification Settings")
                                    .font(.body)
                                
                                Spacer()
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
            .alert("Notification Permission", isPresented: $showingPermissionAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(permissionAlertMessage)
            }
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
    
    var body: some View {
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
                    ForEach(NotificationCategory.allCases, id: \ .self) { category in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: iconForCategory(category))
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.accentColor)
                                    .frame(width: 20, height: 20)
                                
                                Text(category.displayName)
                                    .font(.body)
                                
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
                                        ForEach([1, 3, 7, 14], id: \ .self) { days in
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
    @State private var newRangeDraft: QuietHoursRange? = nil
    @State private var editingRangeDraft: QuietHoursRange? = nil
    @State private var editingWindowIDs: [UUID]? = nil
    @State private var errorMessage: String?

    init(showDraftEditor: Bool = false) {
        if showDraftEditor {
            _newRangeDraft = State(initialValue: QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Do Not Disturb"))
        }
    }
    
    private var windows: [QuietHoursWindow] {
        settingsService.settings.notificationSettings.quietHoursWindows
    }
    
    // Merge cross-midnight split windows back into a single display range
    private var displayRanges: [(range: QuietHoursRange, windowIDs: [UUID])] {
        var results: [(QuietHoursRange, [UUID])] = []
        var consumed = Set<UUID>()
        func baseLabel(_ label: String) -> String {
            if label.hasSuffix(" (Late)") { return String(label.dropLast(7)) }
            if label.hasSuffix(" (Early)") { return String(label.dropLast(8)) }
            return label
        }
        let sorted = windows.sorted { $0.startMinutes < $1.startMinutes }
        for w in sorted {
            if consumed.contains(w.id) { continue }
            // Try to pair Late [..,1440) with Early [0,..)
            let isLate = w.endMinutes == 1440 && w.startMinutes > 0
            if isLate {
                let bLabel = baseLabel(w.label)
                if let early = sorted.first(where: { !consumed.contains($0.id) && $0.startMinutes == 0 && baseLabel($0.label) == bLabel }) {
                    let startHour = w.startMinutes / 60
                    let startMinute = w.startMinutes % 60
                    let endHour = early.endMinutes / 60
                    let endMinute = early.endMinutes % 60
                    let enabled = w.isEnabled && early.isEnabled
                    let range = QuietHoursRange(id: w.id, startHour: startHour, startMinute: startMinute, endHour: endHour, endMinute: endMinute, isEnabled: enabled, label: bLabel)
                    results.append((range, [w.id, early.id]))
                    consumed.insert(w.id)
                    consumed.insert(early.id)
                    continue
                }
            }
            // Fallback: single window
            let startHour = w.startMinutes / 60
            let startMinute = w.startMinutes % 60
            let endHour = w.endMinutes / 60
            let endMinute = w.endMinutes % 60
            let range = QuietHoursRange(id: w.id, startHour: startHour, startMinute: startMinute, endHour: endHour, endMinute: endMinute, isEnabled: w.isEnabled, label: baseLabel(w.label))
            results.append((range, [w.id]))
            consumed.insert(w.id)
        }
        return results
    }
    
    var body: some View {
        VStack(spacing: 16) {
            if displayRanges.isEmpty && newRangeDraft == nil && editingRangeDraft == nil {
                emptyStateView
            } else {
                rangesList
            }
            
            if let draft = newRangeDraft {
                newRangeEditor(draft: Binding(get: { draft }, set: { newValue in newRangeDraft = newValue }))
            } else if let draft = editingRangeDraft {
                editor(draft: Binding(get: { draft }, set: { newValue in editingRangeDraft = newValue }))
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
        VStack(spacing: 12) {
            Image(systemName: "moon.zzz")
                .font(.system(size: 32))
                .foregroundColor(.secondary)
            
            Text("No quiet hours configured")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text("Add quiet hours to prevent notifications during specific times.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }
    
    @ViewBuilder
    private var rangesList: some View {
        VStack(spacing: 12) {
            ForEach(displayRanges, id: \ .range.id) { item in
                rangeDisplayRow(item.range, windowIDs: item.windowIDs)
            }
        }
    }
    
    private func setEnabled(for ids: [UUID], to enabled: Bool) async throws {
        var updated = windows
        for (idx, win) in updated.enumerated() where ids.contains(win.id) {
            updated[idx] = QuietHoursWindow(id: win.id, startMinutes: win.startMinutes, endMinutes: win.endMinutes, isEnabled: enabled, label: win.label)
        }
        let engine = QuietHoursEngine()
        let normalized = engine.normalize(windows: updated)
        try await settingsService.updateQuietHoursWindows(normalized)
    }
    
    private func remove(ids: [UUID]) async throws {
        let remaining = windows.filter { !ids.contains($0.id) }
        try await settingsService.updateQuietHoursWindows(remaining)
    }
    
    private func rangeDisplayRow(_ range: QuietHoursRange, windowIDs: [UUID]) -> some View {
        HStack(spacing: 12) {
            Toggle(isOn: Binding(
                get: { range.isEnabled },
                set: { newValue in
                    Task {
                        do {
                            try await setEnabled(for: windowIDs, to: newValue)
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
            
            VStack(alignment: .leading, spacing: 2) {
                Text(range.label)
                    .font(.subheadline)
                    .foregroundColor(range.isEnabled ? .primary : .secondary)
                
                let startTime = String(format: "%02d:%02d", range.startHour, range.startMinute)
                let endTime = String(format: "%02d:%02d", range.endHour, range.endMinute)
                Text("\(startTime) - \(endTime)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Button("Edit") {
                    editingRangeDraft = range
                    editingWindowIDs = windowIDs
                }
                .font(.caption)
                .foregroundColor(.accentColor)
                .accessibilityIdentifier("quiet.hours.edit.\(range.id)")
                
                Button("Delete") {
                    Task {
                        do {
                            try await remove(ids: windowIDs)
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                }
                .font(.caption)
                .foregroundColor(.red)
                .accessibilityIdentifier("quiet.hours.delete.\(range.id)")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.regularMaterial.opacity(DesignTokens.Opacity.interactiveRegularMin), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("quiet.hours.range.\(range.id)")
    }
    
    private func editor(draft: Binding<QuietHoursRange?>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("Label", text: Binding(
                        get: { draft.wrappedValue?.label ?? "Do Not Disturb" },
                        set: { newValue in
                            if draft.wrappedValue != nil {
                                draft.wrappedValue!.label = newValue
                            }
                        }
                    ))
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("quiet.hours.new.label")
                    
                    HStack(spacing: 12) {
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
                
                VStack(spacing: 8) {
                    Button("Save") {
                        if let range = draft.wrappedValue {
                            Task {
                                do {
                                    // Remove previous windows, then add replacement from updated range
                                    if let ids = editingWindowIDs { try await remove(ids: ids) }
                                    let newWindows = range.windows
                                    let engine = QuietHoursEngine()
                                    let updated = engine.normalize(windows: windows + newWindows)
                                    try await settingsService.updateQuietHoursWindows(updated)
                                    editingRangeDraft = nil
                                    editingWindowIDs = nil
                                } catch {
                                    errorMessage = error.localizedDescription
                                }
                            }
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .font(.caption)
                    .disabled(draft.wrappedValue?.label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
                    
                    Button("Cancel") {
                        editingRangeDraft = nil
                        editingWindowIDs = nil
                    }
                    .buttonStyle(.bordered)
                    .font(.caption)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(.regularMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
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
            newRangeDraft = QuietHoursRange(startHour: 22, startMinute: 0, endHour: 8, endMinute: 0, label: "Do Not Disturb")
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Add Quiet Hours")
            }
            .font(.subheadline)
            .foregroundColor(.accentColor)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("quiet.hours.add.button")
    }
}



// MARK: - Preview
#Preview {
    let persistenceService = InMemoryPersistenceService()
    let settingsService = SettingsService(persistenceService: persistenceService)
    let notificationService = NotificationService()
    
    return SettingsView()
        .environmentObject(settingsService)
        .environmentObject(notificationService)
}