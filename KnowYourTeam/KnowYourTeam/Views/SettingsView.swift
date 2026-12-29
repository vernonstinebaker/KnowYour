import KnowYourCore
import SwiftUI
import UserNotifications

// MARK: - Settings Sections (macOS sidebar)

private enum SettingsSection: String, CaseIterable, Identifiable {
    case display
    case notifications
    case quietHours
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .display: "Display"
        case .notifications: "Notifications"
        case .quietHours: "Quiet Hours"
        case .about: "About"
        }
    }

    var systemImage: String {
        switch self {
        case .display: "person.text.rectangle"
        case .notifications: "bell.badge"
        case .quietHours: "moon.zzz"
        case .about: "info.circle"
        }
    }

    var subtitle: String {
        switch self {
        case .display: "Choose which biographical details appear on profiles."
        case .notifications: "Configure reminders for birthdays, anniversaries, and events."
        case .quietHours: "Pause reminder delivery during focused or overnight windows."
        case .about: "Build version, storage privacy, and project information."
        }
    }
}

/// Settings view for configuring biographical information display, notifications, quiet hours, and version info.
struct SettingsView: View {
    var showsDoneButton: Bool = false

    @Environment(SettingsService.self) private var settingsService
    @Environment(NotificationService.self) private var notificationService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var showingPermissionAlert = false
    @State private var permissionAlertMessage = ""
    @State private var showingNotificationSettings = false
    @State private var selectedSection: SettingsSection = .display
    @Namespace private var sidebarSelection

    var body: some View {
        #if os(macOS)
            macSettingsShell
        #else
            iosSettingsForm
        #endif
    }

    // MARK: - macOS Settings Shell (llmchat-mac-settings-ui)

    #if os(macOS)
        private var macSettingsShell: some View {
            HStack(spacing: 0) {
                macSidebar
                Rectangle()
                    .fill(Color.primary.opacity(0.08))
                    .frame(width: 1)
                macContentArea
            }
            .frame(minWidth: 820, idealWidth: 900, minHeight: 580, idealHeight: 680)
            .background(Color(nsColor: .windowBackgroundColor))
            .onAppear {
                if ProcessInfo.processInfo.arguments.contains("-OpenQuietHours") {
                    selectedSection = .quietHours
                } else if ProcessInfo.processInfo.arguments.contains("-OpenAbout") {
                    selectedSection = .about
                }
            }
            .onExitCommand { dismiss() }
            .alert("Notification Permission", isPresented: $showingPermissionAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(permissionAlertMessage)
            }
        }

        private var macSidebar: some View {
            VStack(alignment: .leading, spacing: 0) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                            .font(.caption.weight(.semibold))
                        Text("Back to People")
                            .font(.subheadline)
                    }
                    .foregroundStyle(.secondary)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.escape, modifiers: [])
                .accessibilityIdentifier("settings.back")
                .padding(.bottom, 14)

                Text("Settings")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 14)

                VStack(spacing: 2) {
                    ForEach(SettingsSection.allCases) { section in
                        MacSettingsSidebarItem(
                            section: section,
                            isSelected: selectedSection == section,
                            namespace: sidebarSelection
                        ) {
                            withAnimation(.easeOut(duration: 0.2)) {
                                selectedSection = section
                            }
                        }
                    }
                }

                Spacer(minLength: 0)

                Text(AppVersionInfo.current.shortVersion)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 12)
            }
            .padding(.top, 20)
            .padding(.bottom, 16)
            .padding(.horizontal, 12)
            .frame(width: 210)
            .background(Color(nsColor: .windowBackgroundColor))
        }

        private var macContentArea: some View {
            VStack(alignment: .leading, spacing: 0) {
                SettingsHeader(title: selectedSection.title, description: selectedSection.subtitle) {
                    Button("Done") { dismiss() }
                        .buttonStyle(SettingsButtonStyle(isPrimary: true))
                        .accessibilityIdentifier("settings.done.button")
                }

                ScrollView {
                    Group {
                        switch selectedSection {
                        case .display:
                            macDisplaySection
                        case .notifications:
                            macNotificationsSection
                        case .quietHours:
                            QuietHoursSettingsSection()
                        case .about:
                            macAboutSection
                        }
                    }
                    .settingsPageInsets()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color(nsColor: .windowBackgroundColor))
        }

        private var macDisplaySection: some View {
            VStack(alignment: .leading, spacing: 20) {
                SettingsSectionCard(
                    title: "Profile Fields",
                    systemImage: "slider.horizontal.3",
                    description: "Toggle which biographical details are shown on team member profiles."
                ) {
                    VStack(spacing: 0) {
                        displayToggleRow(
                            icon: "gift.fill",
                            title: "Show Birthday",
                            isOn: biographicalBinding(for: .birthday)
                        )
                        SettingsDivider().padding(.vertical, 8)
                        displayToggleRow(
                            icon: "calendar.badge.clock",
                            title: "Show Age",
                            isOn: biographicalBinding(for: .age)
                        )
                        SettingsDivider().padding(.vertical, 8)
                        displayToggleRow(
                            icon: "calendar.badge.plus",
                            title: "Show Onboard Date",
                            isOn: biographicalBinding(for: .onboardDate)
                        )
                        SettingsDivider().padding(.vertical, 8)
                        displayToggleRow(
                            icon: "building.2.fill",
                            title: "Show Years with Company",
                            isOn: biographicalBinding(for: .yearsWithCompany)
                        )
                        SettingsDivider().padding(.vertical, 8)
                        displayToggleRow(
                            icon: "person.2.fill",
                            title: "Show Relationships",
                            isOn: biographicalBinding(for: .relationships)
                        )
                        SettingsDivider().padding(.vertical, 8)
                        displayToggleRow(
                            icon: "list.bullet.rectangle",
                            title: "Show Custom Fields",
                            isOn: biographicalBinding(for: .customFields)
                        )
                    }
                }
            }
        }

        private var macNotificationsSection: some View {
            VStack(alignment: .leading, spacing: 20) {
                SettingsSectionCard(
                    title: "Status & Delivery",
                    systemImage: "bell.fill"
                ) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Enable Reminders")
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                Text("Schedule local notifications for upcoming dates.")
                                    .font(.system(size: 12))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Toggle("Enable Reminders", isOn: notificationsEnabledBinding)
                                .labelsHidden()
                                .toggleStyle(.switch)
                        }

                        SettingsDivider()

                        HStack {
                            HStack(spacing: 8) {
                                ServiceDot(state: permissionIndicatorState)
                                Text("Permission Status")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.secondary)
                                TagBadge(text: permissionStatusText)
                            }
                            Spacer()
                            if !notificationService.isAuthorized {
                                Button("Request Permission") {
                                    Task { await requestNotificationPermission() }
                                }
                                .buttonStyle(SettingsButtonStyle(isPrimary: false))
                            }
                        }
                    }
                }

                SettingsSectionCard(
                    title: "Reminder Categories",
                    systemImage: "calendar.badge.exclamationmark",
                    description: "Select event types and lead times for reminders."
                ) {
                    VStack(spacing: 0) {
                        ForEach(Array(NotificationCategory.allCases.enumerated()), id: \.element) { index, category in
                            if index > 0 {
                                SettingsDivider().padding(.vertical, 10)
                            }
                            notificationCategoryRow(category)
                        }
                    }
                }
            }
        }

        private var macAboutSection: some View {
            VStack(alignment: .leading, spacing: 20) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    InsightStatCard(
                        value: AppVersionInfo.current.shortVersion,
                        label: "Version",
                        detail: "Date-based release stamp"
                    )
                    InsightStatCard(
                        value: AppVersionInfo.current.buildNumber,
                        label: "Build",
                        detail: "Commit \(AppVersionInfo.current.gitCommit)"
                    )
                }

                SettingsSectionCard(
                    title: "Build Information",
                    systemImage: "info.circle.fill"
                ) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Full Version")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(AppVersionInfo.current.formatted)
                                .font(.system(size: 12, design: .monospaced))
                                .monospacedDigit()
                                .textSelection(.enabled)
                                .accessibilityIdentifier("settings.version.value")
                        }
                        SettingsDivider()
                        HStack {
                            Text("Storage")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("Local SwiftData (no third-party sharing)")
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    #endif

    // MARK: - iOS / iPadOS Form

    private var iosSettingsForm: some View {
        ZStack {
            #if os(iOS)
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
            #endif

            Form {
                Section("Biographical Information Display") {
                    displayToggleRow(
                        icon: "gift.fill",
                        title: "Show Birthday",
                        isOn: biographicalBinding(for: .birthday)
                    )
                    displayToggleRow(
                        icon: "calendar.badge.clock",
                        title: "Show Age",
                        isOn: biographicalBinding(for: .age)
                    )
                    displayToggleRow(
                        icon: "calendar.badge.plus",
                        title: "Show Onboard Date",
                        isOn: biographicalBinding(for: .onboardDate)
                    )
                    displayToggleRow(
                        icon: "building.2.fill",
                        title: "Show Years with Company",
                        isOn: biographicalBinding(for: .yearsWithCompany)
                    )
                    displayToggleRow(
                        icon: "person.2.fill",
                        title: "Show Relationships",
                        isOn: biographicalBinding(for: .relationships)
                    )
                    displayToggleRow(
                        icon: "slider.horizontal.3",
                        title: "Show Custom Fields",
                        isOn: biographicalBinding(for: .customFields)
                    )
                }

                Section("Notifications & Reminders") {
                    displayToggleRow(
                        icon: "bell.fill",
                        title: "Enable Notifications",
                        isOn: notificationsEnabledBinding
                    )

                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                        HStack {
                            Text("Permission Status")
                                .font(DesignTokens.Typography.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(permissionStatusText)
                                .font(DesignTokens.Typography.subheadline)
                                .foregroundStyle(permissionStatusColor)
                        }

                        if !notificationService.isAuthorized {
                            Button("Request Permission") {
                                Task { await requestNotificationPermission() }
                            }
                            .font(DesignTokens.Typography.subheadline)
                        }
                    }

                    Button {
                        showingNotificationSettings = true
                    } label: {
                        HStack {
                            Image(systemName: "bell.badge.fill")
                                .font(DesignTokens.Typography.scaledSystem(
                                    size: 16,
                                    weight: .medium,
                                    dynamicTypeSize: dynamicTypeSize
                                ))
                                .foregroundStyle(Color.accentColor)
                                .frame(width: 20, height: 20)
                            Text("Notification Settings")
                                .font(DesignTokens.Typography.body)
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, DesignTokens.Spacing.xs)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                Section("About") {
                    HStack(alignment: .center) {
                        Label("Version", systemImage: "info.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.primary)
                        Spacer(minLength: 12)
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(AppVersionInfo.current.shortVersion)
                                .font(.subheadline.weight(.medium))
                                .monospacedDigit()
                                .foregroundStyle(.primary)
                            Text("\(AppVersionInfo.current.buildNumber) · \(AppVersionInfo.current.gitCommit)")
                                .font(.caption2.monospaced())
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        .textSelection(.enabled)
                        .accessibilityIdentifier("settings.version.value")
                    }
                }
            }
        }
        .navigationTitle("Settings")
        #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if showsDoneButton {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") { dismiss() }
                    }
                }
            }
        #endif
            .alert("Notification Permission", isPresented: $showingPermissionAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(permissionAlertMessage)
            }
            .sheet(isPresented: $showingNotificationSettings) {
                NotificationSettingsDetailView()
            }
            .onAppear {
                if ProcessInfo.processInfo.arguments.contains("-OpenQuietHours") {
                    showingNotificationSettings = true
                }
            }
    }

    // MARK: - Shared Rows & Bindings

    private func displayToggleRow(icon: String, title: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Image(systemName: icon)
                .font(DesignTokens.Typography.scaledSystem(size: 15, weight: .medium, dynamicTypeSize: dynamicTypeSize))
                .foregroundStyle(Color.accentColor)
                .frame(width: 22, height: 22)
            Text(title)
                .font(DesignTokens.Typography.body)
            Spacer()
            Toggle(title, isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
        }
    }

    private func notificationCategoryRow(_ category: NotificationCategory) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: categoryIcon(for: category))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 22)
                Text(category.displayName)
                    .font(.system(size: 13, weight: .medium))
                Spacer()
                Toggle(
                    category.displayName,
                    isOn: Binding(
                        get: { settingsService.settings.notificationSettings.enabledCategories.contains(category) },
                        set: { newValue in
                            Task { try? await settingsService.toggleNotificationCategory(category, isEnabled: newValue)
                            }
                        }
                    )
                )
                .labelsHidden()
                .toggleStyle(.switch)
            }

            if settingsService.settings.notificationSettings.enabledCategories.contains(category) {
                HStack {
                    Text("Remind me")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Picker(
                        "Lead time for \(category.displayName)",
                        selection: Binding(
                            get: { settingsService.settings.notificationSettings.reminderDaysInAdvance[category] ?? 1 },
                            set: { newValue in
                                Task { try? await settingsService.updateReminderDays(for: category, days: newValue) }
                            }
                        )
                    ) {
                        ForEach([1, 3, 7, 14], id: \.self) { days in
                            Text(days == 1 ? "1 day before" : "\(days) days before").tag(days)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 140)
                }
                .padding(.leading, 30)
            }
        }
    }

    private func biographicalBinding(for field: BiographicalField) -> Binding<Bool> {
        Binding(
            get: {
                let d = settingsService.settings.biographicalDisplay
                switch field {
                case .birthday: return d.showBirthday
                case .age: return d.showAge
                case .onboardDate: return d.showOnboardDate
                case .yearsWithCompany: return d.showYearsWithCompany
                case .relationships: return d.showRelationships
                case .customFields: return d.showCustomFields
                }
            },
            set: { newValue in
                Task { try? await settingsService.toggleBiographicalField(field, isVisible: newValue) }
            }
        )
    }

    private var notificationsEnabledBinding: Binding<Bool> {
        Binding(
            get: { settingsService.settings.notificationSettings.isEnabled },
            set: { newValue in
                Task {
                    try? await settingsService.toggleNotificationsEnabled(newValue)
                    if newValue {
                        await requestNotificationPermission()
                    }
                }
            }
        )
    }

    private func categoryIcon(for category: NotificationCategory) -> String {
        switch category {
        case .birthdays: "gift.fill"
        case .workAnniversaries: "calendar.badge.clock"
        case .customEvents: "star.fill"
        }
    }

    private var permissionStatusText: String {
        switch notificationService.authorizationStatus {
        case .authorized: "Authorized"
        case .denied: "Denied"
        case .notDetermined: "Not Requested"
        case .provisional: "Provisional"
        #if os(iOS)
            case .ephemeral: "Ephemeral"
        #endif
        @unknown default: "Unknown"
        }
    }

    private var permissionStatusColor: Color {
        switch notificationService.authorizationStatus {
        case .authorized: .green
        case .denied: .red
        default: .orange
        }
    }

    private var permissionIndicatorState: ServiceIndicatorState {
        switch notificationService.authorizationStatus {
        case .authorized: .healthy
        case .denied: .unhealthy
        case .provisional: .degraded
        default: .unknown
        }
    }

    private func requestNotificationPermission() async {
        do {
            let granted = try await notificationService.ensureAuthorization()
            permissionAlertMessage = granted
                ? "Notification permission granted. You will now receive reminders for upcoming events."
                : "Notification permission was denied. You can enable notifications later in System Settings."
        } catch {
            permissionAlertMessage = "Failed to request notification permission: \(error.localizedDescription)"
        }
        showingPermissionAlert = true
    }
}

// MARK: - macOS Sidebar Item

#if os(macOS)
    private struct MacSettingsSidebarItem: View {
        let section: SettingsSection
        let isSelected: Bool
        let namespace: Namespace.ID
        let action: () -> Void

        @State private var isHovering = false

        var body: some View {
            Button(action: action) {
                HStack(spacing: 10) {
                    Image(systemName: section.systemImage)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                        .frame(width: 24)
                    Text(section.title)
                        .font(.system(size: 13, weight: isSelected ? .semibold : .regular, design: .rounded))
                        .foregroundStyle(isSelected ? .primary : .secondary)
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    ZStack {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.accentColor.opacity(0.12))
                                .matchedGeometryEffect(id: "settings_selection", in: namespace)
                        } else if isHovering {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.primary.opacity(0.04))
                        }
                    }
                )
                .contentShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("settings.sidebar.\(section.rawValue)")
            .onHover { hovering in
                withAnimation(.easeOut(duration: 0.15)) {
                    isHovering = hovering
                }
            }
        }
    }
#endif

// MARK: - Notification Settings Detail View (iOS/iPadOS)

struct NotificationSettingsDetailView: View {
    @Environment(SettingsService.self) private var settingsService
    @Environment(NotificationService.self) private var notificationService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var permissionAlertMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                if !notificationService.isAuthorized {
                    Section("Permissions") {
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
                            Text("Notifications are not enabled")
                                .font(DesignTokens.Typography.headline)
                            Text("Allow notifications to receive reminders for birthdays and important events.")
                                .font(DesignTokens.Typography.body)
                                .foregroundStyle(.secondary)
                            Button("Enable Notifications") {
                                Task {
                                    do {
                                        let granted = try await notificationService.ensureAuthorization()
                                        permissionAlertMessage = granted
                                            ? "Notification permission granted."
                                            : "Notifications are disabled. You can enable them later in System Settings."
                                    } catch {
                                        permissionAlertMessage = error.localizedDescription
                                    }
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .accessibilityIdentifier("notification.settings.enable.button")
                        }
                    }
                }

                Section {
                    ForEach(NotificationCategory.allCases, id: \.self) { category in
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                            HStack {
                                Image(systemName: iconForCategory(category))
                                    .font(DesignTokens.Typography.scaledSystem(
                                        size: 16,
                                        weight: .medium,
                                        dynamicTypeSize: dynamicTypeSize
                                    ))
                                    .foregroundStyle(Color.accentColor)
                                    .frame(width: 20, height: 20)
                                Text(category.displayName)
                                    .font(DesignTokens.Typography.body)
                                Spacer()
                                Toggle(
                                    category.displayName,
                                    isOn: Binding(
                                        get: {
                                            settingsService.settings.notificationSettings.enabledCategories
                                                .contains(category)
                                        },
                                        set: { newValue in
                                            Task { try? await settingsService.toggleNotificationCategory(
                                                category,
                                                isEnabled: newValue
                                            ) }
                                        }
                                    )
                                )
                                .labelsHidden()
                                .toggleStyle(.switch)
                            }

                            if settingsService.settings.notificationSettings.enabledCategories.contains(category) {
                                HStack {
                                    Text("Remind me")
                                        .font(DesignTokens.Typography.subheadline)
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    Picker(
                                        "Remind me",
                                        selection: Binding(
                                            get: {
                                                settingsService.settings.notificationSettings
                                                    .reminderDaysInAdvance[category] ?? 1
                                            },
                                            set: { newValue in
                                                Task { try? await settingsService.updateReminderDays(
                                                    for: category,
                                                    days: newValue
                                                ) }
                                            }
                                        )
                                    ) {
                                        ForEach([1, 3, 7, 14], id: \.self) { days in
                                            Text(days == 1 ? "1 day" : "\(days) days").tag(days)
                                        }
                                    }
                                    .labelsHidden()
                                    .pickerStyle(.menu)
                                    .fixedSize()
                                }
                                .padding(.leading, DesignTokens.Spacing.xxl)
                            }
                        }
                    }
                } header: {
                    Text("Reminder Categories")
                } footer: {
                    Text("Choose which events trigger reminders and how many days in advance.")
                }

                Section("Quiet Hours") {
                    QuietHoursInlineEditor()
                }
            }
            .navigationTitle("Notification Settings")
            #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") { dismiss() }
                    }
                }
            #endif
                .alert(
                    "Notification Permission",
                    isPresented: Binding(
                        get: { permissionAlertMessage != nil },
                        set: { if !$0 { permissionAlertMessage = nil } }
                    )
                ) {
                    Button("OK", role: .cancel) { permissionAlertMessage = nil }
                } message: {
                    Text(permissionAlertMessage ?? "")
                }
        }
    }

    private func iconForCategory(_ category: NotificationCategory) -> String {
        switch category {
        case .birthdays: "gift.fill"
        case .workAnniversaries: "calendar.badge.clock"
        case .customEvents: "star.fill"
        }
    }
}

// MARK: - Quiet Hours Settings Section (macOS: Add button under list, single dialog, pencil/trash per row)

struct QuietHoursSettingsSection: View {
    @Environment(SettingsService.self) private var settingsService
    @State private var editorContext: QuietHoursEditorContext?
    @State private var errorMessage: String?

    private var ranges: [QuietHoursRange] {
        settingsService.settings.notificationSettings.quietHoursRanges
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsSubsection(label: "Configured Windows") {
                VStack(alignment: .leading, spacing: 12) {
                    if ranges.isEmpty {
                        SettingsEmptyState(
                            title: "No Quiet Hours Configured",
                            subtitle: "Add a window to hold reminder notifications until morning or after focus time.",
                            systemImage: "moon.zzz"
                        )
                    } else {
                        VStack(spacing: 10) {
                            ForEach(ranges, id: \.id) { range in
                                QuietHoursRow(
                                    range: range,
                                    onToggle: { enabled in
                                        var updated = range
                                        updated.isEnabled = enabled
                                        Task {
                                            do {
                                                try await settingsService.updateQuietHoursRange(updated)
                                            } catch {
                                                errorMessage = error.localizedDescription
                                            }
                                        }
                                    },
                                    onEdit: {
                                        editorContext = QuietHoursEditorContext(range: range, isNew: false)
                                    },
                                    onDelete: {
                                        Task {
                                            do {
                                                try await settingsService.removeQuietHoursRange(id: range.id)
                                            } catch {
                                                errorMessage = error.localizedDescription
                                            }
                                        }
                                    }
                                )
                            }
                        }
                    }

                    Button {
                        editorContext = QuietHoursEditorContext(
                            range: QuietHoursRange(
                                startHour: 22,
                                startMinute: 0,
                                endHour: 8,
                                endMinute: 0,
                                label: "Quiet Time"
                            ),
                            isNew: true
                        )
                    } label: {
                        Label("Add Quiet Hours", systemImage: "plus")
                    }
                    .buttonStyle(SettingsButtonStyle(isPrimary: true))
                    .accessibilityIdentifier("quiet.hours.add.button")
                }
            }
        }
        .sheet(item: $editorContext) { context in
            QuietHoursEditorSheet(
                initialRange: context.range,
                isNew: context.isNew,
                onSave: { saved in
                    Task {
                        do {
                            if context.isNew {
                                try await settingsService.addQuietHoursRange(saved)
                            } else {
                                try await settingsService.updateQuietHoursRange(saved)
                            }
                            editorContext = nil
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                },
                onCancel: {
                    editorContext = nil
                }
            )
        }
        .alert(
            "Quiet Hours Error",
            isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }
}

private struct QuietHoursEditorContext: Identifiable {
    let id = UUID()
    let range: QuietHoursRange
    let isNew: Bool
}

private struct QuietHoursRow: View {
    let range: QuietHoursRange
    let onToggle: (Bool) -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                ServiceDot(state: range.isEnabled ? .healthy : .unavailable)
                Text(range.label)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(range.isEnabled ? .primary : .secondary)
                    .lineLimit(1)
                Spacer(minLength: 4)
                Toggle(
                    "Enable \(range.label)",
                    isOn: Binding(get: { range.isEnabled }, set: { onToggle($0) })
                )
                .labelsHidden()
                .toggleStyle(.switch)
            }

            HStack(spacing: 8) {
                Text(formattedWindow)
                    .font(.system(size: 11, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                TagBadge(text: range.isEnabled ? "Active" : "Paused")
                Spacer(minLength: 4)
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.system(size: 12, weight: .medium))
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.borderless)
                .help("Edit quiet hours")
                .accessibilityLabel("Edit \(range.label)")
                .accessibilityIdentifier("quiet.hours.edit.\(range.id)")

                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 12, weight: .medium))
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.borderless)
                .help("Delete quiet hours")
                .accessibilityLabel("Delete \(range.label)")
                .accessibilityIdentifier("quiet.hours.delete.\(range.id)")
            }
            .padding(.leading, 18)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background {
            InputSurface(cornerRadius: 12)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("quiet.hours.range.\(range.id)")
    }

    private var formattedWindow: String {
        String(format: "%02d:%02d – %02d:%02d", range.startHour, range.startMinute, range.endHour, range.endMinute)
    }
}

/// Shared Add/Edit dialog for quiet hours ranges.
struct QuietHoursEditorSheet: View {
    let isNew: Bool
    let onSave: (QuietHoursRange) -> Void
    let onCancel: () -> Void

    @State private var draft: QuietHoursRange
    @State private var startTime: Date
    @State private var endTime: Date

    init(
        initialRange: QuietHoursRange,
        isNew: Bool,
        onSave: @escaping (QuietHoursRange) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.isNew = isNew
        self.onSave = onSave
        self.onCancel = onCancel
        _draft = State(initialValue: initialRange)
        let cal = Calendar.current
        let now = Date()
        _startTime = State(initialValue: cal.date(
            bySettingHour: initialRange.startHour,
            minute: initialRange.startMinute,
            second: 0,
            of: now
        ) ?? now)
        _endTime = State(initialValue: cal.date(
            bySettingHour: initialRange.endHour,
            minute: initialRange.endMinute,
            second: 0,
            of: now
        ) ?? now)
    }

    private var isValid: Bool {
        !draft.label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Label")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                    StyledSettingsTextField(text: $draft.label, placeholder: "e.g., Overnight Quiet Hours")
                        .accessibilityIdentifier("quiet.hours.editor.label")
                }

                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Start")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                        DatePicker("Start Time", selection: $startTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                            .accessibilityIdentifier("quiet.hours.new.start")
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("End")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                        DatePicker("End Time", selection: $endTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                            .accessibilityIdentifier("quiet.hours.new.end")
                    }
                }

                Toggle("Enabled", isOn: $draft.isEnabled)
                    .toggleStyle(.switch)
                    .accessibilityIdentifier("quiet.hours.new.enabled")

                Spacer(minLength: 0)
            }
            .padding(22)
            .navigationTitle(isNew ? "Add Quiet Hours" : "Edit Quiet Hours")
            #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
            #endif
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", action: onCancel)
                            .accessibilityIdentifier("quiet.hours.new.cancel")
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            var updated = draft
                            updated.label = draft.label.trimmingCharacters(in: .whitespacesAndNewlines)
                            let cal = Calendar.current
                            let startComps = cal.dateComponents([.hour, .minute], from: startTime)
                            let endComps = cal.dateComponents([.hour, .minute], from: endTime)
                            updated.startHour = startComps.hour ?? 22
                            updated.startMinute = startComps.minute ?? 0
                            updated.endHour = endComps.hour ?? 8
                            updated.endMinute = endComps.minute ?? 0
                            onSave(updated)
                        }
                        .disabled(!isValid)
                        .accessibilityIdentifier("quiet.hours.editor.save")
                    }
                }
        }
        #if os(macOS)
        .frame(minWidth: 380, minHeight: 280)
        #endif
        .accessibilityIdentifier("quiet.hours.new.container")
    }
}

/// Inline quiet hours list & single Add/Edit sheet used on iOS/iPadOS.
struct QuietHoursInlineEditor: View {
    @Environment(SettingsService.self) private var settingsService
    @State private var editorContext: QuietHoursEditorContext?
    @State private var errorMessage: String?

    init(showDraftEditor: Bool = false) {
        if showDraftEditor {
            _editorContext = State(initialValue: QuietHoursEditorContext(
                range: QuietHoursRange(
                    startHour: 22,
                    startMinute: 0,
                    endHour: 8,
                    endMinute: 0,
                    label: "Do Not Disturb"
                ),
                isNew: true
            ))
        }
    }

    private var ranges: [QuietHoursRange] {
        settingsService.settings.notificationSettings.quietHoursRanges
    }

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.l) {
            if ranges.isEmpty {
                EmptyStateComponent(configuration: .quietHoursEmpty())
            } else {
                VStack(spacing: DesignTokens.Spacing.m) {
                    ForEach(ranges, id: \.id) { range in
                        QuietHoursRow(
                            range: range,
                            onToggle: { enabled in
                                var updated = range
                                updated.isEnabled = enabled
                                Task {
                                    do {
                                        try await settingsService.updateQuietHoursRange(updated)
                                    } catch {
                                        errorMessage = error.localizedDescription
                                    }
                                }
                            },
                            onEdit: {
                                editorContext = QuietHoursEditorContext(range: range, isNew: false)
                            },
                            onDelete: {
                                Task {
                                    do {
                                        try await settingsService.removeQuietHoursRange(id: range.id)
                                    } catch {
                                        errorMessage = error.localizedDescription
                                    }
                                }
                            }
                        )
                    }
                }
            }

            Button {
                editorContext = QuietHoursEditorContext(
                    range: QuietHoursRange(
                        startHour: 13,
                        startMinute: 0,
                        endHour: 15,
                        endMinute: 0,
                        label: "Quiet Time"
                    ),
                    isNew: true
                )
            } label: {
                Label("Add Quiet Hours", systemImage: "plus.circle.fill")
                    .font(DesignTokens.Typography.subheadline)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("quiet.hours.add.button")
        }
        .sheet(item: $editorContext) { context in
            QuietHoursEditorSheet(
                initialRange: context.range,
                isNew: context.isNew,
                onSave: { saved in
                    Task {
                        do {
                            if context.isNew {
                                try await settingsService.addQuietHoursRange(saved)
                            } else {
                                try await settingsService.updateQuietHoursRange(saved)
                            }
                            editorContext = nil
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                },
                onCancel: {
                    editorContext = nil
                }
            )
        }
        .alert(
            "Error",
            isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }
}

#Preview {
    let persistenceService = InMemoryPersistenceService()
    let settingsService = SettingsService(persistenceService: persistenceService)
    let notificationService = NotificationService()

    SettingsView()
        .environment(settingsService)
        .environment(notificationService)
}
