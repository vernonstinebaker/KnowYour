import SwiftUI
import KnowYourCore

/// Interactive UI for managing quiet hours ranges
struct QuietHoursPickerView: View {
    @ObservedObject private var settingsService: SettingsService
    @State private var showingAddRange = false
    @State private var editingRange: QuietHoursRange?
    @State private var errorMessage: String?
    
    @Environment(\.accessibilityReduceMotion) var reduceMotion: Bool
    
    init(settingsService: SettingsService) {
        self.settingsService = settingsService
    }
    
    private var quietHoursWindows: [QuietHoursWindow] {
        settingsService.settings.notificationSettings.quietHoursWindows
    }
    
    private var quietHoursRanges: [QuietHoursRange] {
        quietHoursWindows.compactMap { window in
            let startHour = window.startMinutes / 60
            let startMinute = window.startMinutes % 60
            let endHour = window.endMinutes / 60
            let endMinute = window.endMinutes % 60
            return QuietHoursRange(
                id: window.id,
                startHour: startHour,
                startMinute: startMinute,
                endHour: endHour,
                endMinute: endMinute,
                isEnabled: window.isEnabled,
                label: window.label
            )
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerSection
            
            if quietHoursRanges.isEmpty {
                emptyStateView
            } else {
                rangesList
            }
            
            addRangeButton
        }
        .sheet(isPresented: $showingAddRange) {
            QuietHoursRangeEditor(
                range: nil,
                onSave: { range in
                    Task {
                        do {
                            // Normalize range into one or two windows (handles cross-midnight)
                            let newWindows = range.windows
                            let existing = settingsService.settings.notificationSettings.quietHoursWindows
                            let engine = QuietHoursEngine()
                            let updated = engine.normalize(windows: existing + newWindows)
                            try await settingsService.updateQuietHoursWindows(updated)
                            showingAddRange = false
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                },
                onCancel: { showingAddRange = false }
            )
            #if os(iOS)
            .presentationDetents([.medium, .large])
            #endif
        }
        .sheet(item: $editingRange) { range in
            QuietHoursRangeEditor(
                range: range,
                onSave: { updatedRange in
                    Task {
                        do {
                            // Replace the edited window with normalized windows from the updated range
                            var windows = settingsService.settings.notificationSettings.quietHoursWindows
                            windows.removeAll { $0.id == range.id }
                            let replacement = updatedRange.windows
                            let engine = QuietHoursEngine()
                            let updated = engine.normalize(windows: windows + replacement)
                            try await settingsService.updateQuietHoursWindows(updated)
                            editingRange = nil
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                },
                onCancel: { editingRange = nil }
            )
            #if os(iOS)
            .presentationDetents([.medium, .large])
            #endif
        }
        .alert("Error", isPresented: .constant(errorMessage != nil)) {
            Button("OK") { errorMessage = nil }
        } message: {
            if let errorMessage = errorMessage {
                Text(errorMessage)
            }
        }
    }
    
    @ViewBuilder
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Quiet Hours")
                .font(.headline)
            
            Text("Notifications won't be shown during these hours.")
                .font(.subheadline)
                .foregroundColor(.secondary)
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
        LazyVStack(spacing: 8) {
            ForEach(quietHoursRanges) { range in
                QuietHoursRangeRow(
                    range: range,
                    onToggle: {
                        Task {
                            do {
                                try await settingsService.toggleQuietHoursWindowEnabled(id: range.id)
                            } catch {
                                errorMessage = error.localizedDescription
                            }
                        }
                    },
                    onEdit: { editingRange = range },
                    onDelete: {
                        Task {
                            do {
                                try await settingsService.removeQuietHoursWindow(id: range.id)
                            } catch {
                                errorMessage = error.localizedDescription
                            }
                        }
                    }
                )
            }
        }
    }
    
    @ViewBuilder
    private var addRangeButton: some View {
        Button {
            showingAddRange = true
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

/// Individual quiet hours range row
private struct QuietHoursRangeRow: View {
    let range: QuietHoursRange
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    @State private var isEnabled: Bool
    
    init(range: QuietHoursRange, onToggle: @escaping () -> Void, onEdit: @escaping () -> Void, onDelete: @escaping () -> Void) {
        self.range = range
        self.onToggle = onToggle
        self.onEdit = onEdit
        self.onDelete = onDelete
        self._isEnabled = State(initialValue: range.isEnabled)
    }
    
    private var timeDisplayText: String {
        let startTime = String(format: "%02d:%02d", range.startHour, range.startMinute)
        let endTime = String(format: "%02d:%02d", range.endHour, range.endMinute)
        return "\(startTime) - \(endTime)"
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Toggle(isOn: $isEnabled) {
                EmptyView()
            }
            .toggleStyle(.switch)
            .onChange(of: isEnabled) { _, _ in
                onToggle()
            }
            .accessibilityLabel("Enable \(range.label)")
            
            VStack(alignment: .leading, spacing: 2) {
                Text(range.label)
                    .font(.subheadline)
                    .foregroundColor(range.isEnabled ? .primary : .secondary)
                
                Text(timeDisplayText)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Button("Edit") { onEdit() }
                    .font(.caption)
                    .foregroundColor(.accentColor)
                
                Button("Delete") { onDelete() }
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.regularMaterial.opacity(DesignTokens.Opacity.interactiveRegularMin), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("quiet.hours.range.\(range.id)")
        .onChange(of: range.isEnabled) { _, newValue in
            isEnabled = newValue
        }
    }
}

/// Editor for creating/editing quiet hours ranges
private struct QuietHoursRangeEditor: View {
    @State private var label: String
    @State private var startHour: Int
    @State private var startMinute: Int
    @State private var endHour: Int
    @State private var endMinute: Int
    @State private var isEnabled: Bool
    
    let onSave: (QuietHoursRange) -> Void
    let onCancel: () -> Void
    
    private let isEditing: Bool
    private let originalRange: QuietHoursRange?
    
    @State private var validationError: String?
    
    init(range: QuietHoursRange?, onSave: @escaping (QuietHoursRange) -> Void, onCancel: @escaping () -> Void) {
        self.isEditing = range != nil
        self.originalRange = range
        self.onSave = onSave
        self.onCancel = onCancel
        
        // Initialize with existing range or defaults
        if let range = range {
            _label = State(initialValue: range.label)
            _startHour = State(initialValue: range.startHour)
            _startMinute = State(initialValue: range.startMinute)
            _endHour = State(initialValue: range.endHour)
            _endMinute = State(initialValue: range.endMinute)
            _isEnabled = State(initialValue: range.isEnabled)
        } else {
            _label = State(initialValue: "Do Not Disturb")
            _startHour = State(initialValue: 22)
            _startMinute = State(initialValue: 0)
            _endHour = State(initialValue: 24)
            _endMinute = State(initialValue: 0)
            _isEnabled = State(initialValue: true)
        }
        
        _validationError = State(initialValue: nil)
    }
    
    private var isValidRange: Bool {
        !label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        isValidTimeRange
    }
    
    private var isValidTimeRange: Bool {
        let startMinutes = startHour * 60 + startMinute
        let endMinutes = endHour * 60 + endMinute
        
        // For midnight-crossing ranges, end time should be after start time in the 24-hour cycle
        if startMinutes <= endMinutes {
            // Same day range
            return startMinutes < endMinutes
        } else {
            // Midnight-crossing range - this is valid
            return true
        }
    }
    
    private func validateInputs() {
        let trimmedLabel = label.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedLabel.isEmpty {
            validationError = "Label cannot be empty"
        } else if !isValidTimeRange {
            validationError = "End time must be after start time"
        } else {
            validationError = nil
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Label", text: $label)
                        .accessibilityIdentifier("quiet.hours.editor.label")
                        .onChange(of: label) { _, _ in
                            validateInputs()
                        }
                } header: {
                    Text("Label")
                }
                
                Section {
                    DatePicker(
                        "Start Time",
                        selection: Binding(
                            get: { Calendar.current.date(bySettingHour: startHour, minute: startMinute, second: 0, of: Date()) ?? Date() },
                            set: { date in
                                let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                                startHour = components.hour ?? 0
                                startMinute = components.minute ?? 0
                                validateInputs()
                            }
                        ),
                        displayedComponents: .hourAndMinute
                    )
                    .accessibilityIdentifier("quiet.hours.editor.start.time")
                    
                    DatePicker(
                        "End Time",
                        selection: Binding(
                            get: { Calendar.current.date(bySettingHour: endHour, minute: endMinute, second: 0, of: Date()) ?? Date() },
                            set: { date in
                                let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                                endHour = components.hour ?? 0
                                endMinute = components.minute ?? 0
                                validateInputs()
                            }
                        ),
                        displayedComponents: .hourAndMinute
                    )
                    .accessibilityIdentifier("quiet.hours.editor.end.time")
                } header: {
                    Text("Time Range")
                } footer: {
                    Text("Times can cross midnight (e.g., 22:00 to 08:00)")
                }
                
                Section {
                    Toggle("Enabled", isOn: $isEnabled)
                        .accessibilityIdentifier("quiet.hours.editor.enabled")
                } header: {
                    Text("Settings")
                }
                
                // Validation error display
                if let error = validationError {
                    Section {
                        ValidationBanner(messages: [error], severity: .error)
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Quiet Hours" : "Add Quiet Hours")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        validateInputs()
                        if validationError == nil {
                            let range = QuietHoursRange(
                                id: originalRange?.id ?? UUID(),
                                startHour: startHour,
                                startMinute: startMinute,
                                endHour: endHour,
                                endMinute: endMinute,
                                isEnabled: isEnabled,
                                label: label.trimmingCharacters(in: .whitespacesAndNewlines)
                            )
                            onSave(range)
                        }
                    }
                    .disabled(validationError != nil)
                    .accessibilityIdentifier("quiet.hours.editor.save")
                }
            }
        }
    }
}

struct QuietHoursPickerView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Empty State Preview
            QuietHoursPickerView(settingsService: SettingsService(persistenceService: MockPersistenceService()))
                .previewDisplayName("Empty State")
            
            // With Ranges Preview
            QuietHoursPickerView(settingsService: previewSettingsServiceWithRanges())
                .previewDisplayName("With Ranges")
        }
    }
    
    // Create a simple mock persistence service for preview
    private class MockPersistenceService: PersistenceManaging {
        func loadSettings() async throws -> AppSettings { AppSettings() }
        func saveSettings(_ settings: AppSettings) async throws {}
        func fetchAllPeople() async throws -> [Person] { [] }
        func fetchPerson(withId id: UUID) async throws -> Person? { nil }
        func savePerson(_ person: Person) async throws {}
        func deletePerson(withId id: UUID) async throws {}
    }
    
    private static func previewSettingsServiceWithRanges() -> SettingsService {
        class PreviewPersistenceServiceWithRanges: PersistenceManaging {
            func loadSettings() async throws -> AppSettings { 
                let settings = AppSettings()
                settings.notificationSettings.quietHoursWindows = [
                    QuietHoursWindow(id: UUID(), startMinutes: 1320, endMinutes: 1440, isEnabled: true, label: "Sleep"), // 22:00 - 24:00
                    QuietHoursWindow(id: UUID(), startMinutes: 720, endMinutes: 780, isEnabled: false, label: "Lunch Break") // 12:00 - 13:00
                ]
                return settings
            }
            func saveSettings(_ settings: AppSettings) async throws {}
            func fetchAllPeople() async throws -> [Person] { [] }
            func fetchPerson(withId id: UUID) async throws -> Person? { nil }
            func savePerson(_ person: Person) async throws {}
            func deletePerson(withId id: UUID) async throws {}
        }
        
        return SettingsService(persistenceService: PreviewPersistenceServiceWithRanges())
    }
}


