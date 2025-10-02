import SwiftUI
import KnowYourCore
#if os(macOS)
import AppKit
#endif

/// Adaptive edit view using a `PersonEditSession` draft to avoid mutating
/// the live model until save. Provides compact (iPhone) Form layout and a
/// wide adaptive layout (iPad/macOS) with a left profile column and right
/// field stack.
struct EditPersonView: View {
    // Original immutable reference used for dirty comparison
    private let originalPerson: Person
    
    // Draft editing session (value type)
    @State private var session: PersonEditSession
    
    // UI State
    @State private var isSaving = false
    @State private var showValidationAlert = false
    @State private var showGenericErrorAlert = false
    @State private var explicitValidationIssues: [PersonEditSession.ValidationError] = []
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var personService: PersonService
    
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var hSize
    #endif
    
    init(person: Person) {
        self.originalPerson = person
        _session = State(initialValue: PersonEditSession(person: person))
    }
    
    // MARK: - Derived State
    private var currentIssues: [PersonEditSession.ValidationError] { session.validate() }
    private var isDirty: Bool { session.isDirty(comparedTo: originalPerson) }
    private var canSave: Bool { isDirty && currentIssues.isEmpty && !isSaving }
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            Group {
                #if os(macOS)
                largeLayout
                #else
                if useLargeLayoutOnIOS {
                    largeLayout
                } else {
                    compactFormLayout
                }
                #endif
            }
            .navigationTitle("Edit \(originalPerson.displayName)")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
        .toolbar { toolbarContent }
        .disabled(isSaving)
        .alert("Validation Issues", isPresented: $showValidationAlert) {
            Button("OK", role: .cancel) { }
        } message: { Text(validationIssueMessages.joined(separator: "\n")) }
        .alert("Save Failed", isPresented: $showGenericErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: { Text("An unexpected error occurred while saving. Please try again.") }
    }
    
    // MARK: - Layout Selection
    #if os(iOS)
    private var useLargeLayoutOnIOS: Bool {
        if UIDevice.current.userInterfaceIdiom == .pad { return true }
        // Treat regular horizontal size class (landscape large devices) as large
        if hSize == .regular { return true }
        return false
    }
    #endif
    
    // MARK: - Toolbar
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        #if os(iOS)
        ToolbarItem(placement: .navigationBarLeading) { cancelButton }
        ToolbarItem(placement: .navigationBarTrailing) { saveButton }
        #else
        ToolbarItem { cancelButton }
        ToolbarItem { saveButton }
        #endif
    }
    
    private var cancelButton: some View {
        Button("Cancel") { dismiss() }
        .accessibilityIdentifier("profile.edit.cancel")
    }
    
    private var saveButton: some View {
        Button(role: nil) { performSave() } label: {
            if isSaving {
                ProgressView()
            } else {
                Text("Save")
            }
        }
        .disabled(!canSave)
        .accessibilityIdentifier("profile.edit.save")
    }
    
    // MARK: - Compact Layout (iPhone)
    private var compactFormLayout: some View {
        Form {
            basicInfoSection
            optionalInfoSection
            dateSection
            validationSection
        }
    }
    
    // MARK: - Large Layout (iPad/macOS)
    private var largeLayout: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                let sidebarWidth = max(260, proxy.size.width * 0.28)
                profileSidebar
                    .frame(width: sidebarWidth)
                    .frame(maxHeight: .infinity)
                    .background(sidebarBackground)
                Divider()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        fieldsGroup(title: "Basic Information") {
#if os(iOS)
                            labeledTextField(label: "First Name", text: $session.firstName, id: "firstName", contentType: .givenName)
                            labeledTextField(label: "Middle Name", text: $session.middleName, id: "middleName")
                            labeledTextField(label: "Last Name", text: $session.lastName, id: "lastName", contentType: .familyName)
                            labeledTextField(label: "Preferred", text: $session.preferredName, id: "preferredName")
                            labeledTextField(label: "Job Title", text: $session.currentTitle, id: "currentTitle", contentType: .jobTitle)
#else
                            labeledTextField(label: "First Name", text: $session.firstName, id: "firstName")
                            labeledTextField(label: "Middle Name", text: $session.middleName, id: "middleName")
                            labeledTextField(label: "Last Name", text: $session.lastName, id: "lastName")
                            labeledTextField(label: "Preferred", text: $session.preferredName, id: "preferredName")
                            labeledTextField(label: "Job Title", text: $session.currentTitle, id: "currentTitle")
#endif
                        }
                        fieldsGroup(title: "Dates") {
                            datePickerRow(label: "Onboard Date", date: $session.onboardDate, id: "onboardDate")
                            datePickerRow(label: "Birthday", date: Binding(get: { session.birthday ?? Date() }, set: { session.birthday = $0 }), id: "birthday", optional: true)
                        }
                        if !currentIssues.isEmpty { validationIssuesBox }
                        Spacer(minLength: 12)
                    }
                    .padding(.vertical, 20)
                    .padding(.horizontal, 32)
                }
            }
        }
    }
    
    private var profileSidebar: some View {
        VStack(spacing: 16) {
            // Future: image picker integration; placeholder circle for now
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
                    .aspectRatio(1, contentMode: .fit)
                if let data = session.profileImageData {
#if os(iOS)
                    if let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    } else {
                        Image(systemName: "person.fill")
                            .font(.system(size: 72))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundColor(.secondary)
                    }
#else
                    if let nsImage = NSImage(data: data) {
                        Image(nsImage: nsImage)
                            .resizable()
                            .scaledToFill()
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    } else {
                        Image(systemName: "person.fill")
                            .font(.system(size: 72))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundColor(.secondary)
                    }
#endif
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 72))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: 220)
            .accessibilityIdentifier("profile.edit.headshot")
            
            VStack(spacing: 8) {
                Text(session.firstName + (session.lastName.isEmpty ? "" : " \(session.lastName)"))
                    .font(.title2.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                if !session.currentTitle.isEmpty {
                    Text(session.currentTitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
            Spacer()
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 20)
    }
    
    private var sidebarBackground: some View {
        #if os(macOS)
        ZStack {
            Rectangle().fill(.regularMaterial)
            LinearGradient(
                colors: [Color.white.opacity(0.05), Color.clear, Color.black.opacity(0.1)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        #else
        Color(.secondarySystemBackground)
        #endif
    }
    
    // MARK: - Sections (Compact)
    private var basicInfoSection: some View {
        Section("Basic Information") {
            TextField("First Name", text: $session.firstName)
                .textContentType(.givenName)
                .accessibilityIdentifier("profile.field.firstName")
            TextField("Middle Name", text: $session.middleName)
                .accessibilityIdentifier("profile.field.middleName")
            TextField("Last Name", text: $session.lastName)
                .textContentType(.familyName)
                .accessibilityIdentifier("profile.field.lastName")
            TextField("Preferred Name", text: $session.preferredName)
                .accessibilityIdentifier("profile.field.preferredName")
            TextField("Job Title", text: $session.currentTitle)
                .textContentType(.jobTitle)
                .accessibilityIdentifier("profile.field.currentTitle")
        }
    }
    
    private var optionalInfoSection: some View {
        Section("Optional") {
            DatePicker("Birthday", selection: Binding(get: { session.birthday ?? Date() }, set: { session.birthday = $0 }), displayedComponents: .date)
                .accessibilityIdentifier("profile.field.birthday")
            // Future: relationships, custom fields
        }
    }
    
    private var dateSection: some View {
        Section("Employment") {
            DatePicker("Onboard Date", selection: $session.onboardDate, displayedComponents: .date)
                .accessibilityIdentifier("profile.field.onboardDate")
            TextField("Starting Title", text: $session.onboardTitle)
                .accessibilityIdentifier("profile.field.onboardTitle")
        }
    }
    
    private var validationSection: some View {
        Group {
            if currentIssues.isEmpty {
                EmptyView()
            } else {
                Section("Issues") {
                    ForEach(currentIssues, id: \.self) { issue in
                        Text(message(for: issue)).foregroundColor(.red)
                            .accessibilityIdentifier("profile.validation.inline.\(issueKey(issue))")
                    }
                }
            }
        }
    }
    
    // MARK: - Large Layout Helpers
    private func fieldsGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
                .padding(.leading, 4)
            VStack(spacing: 0) { content() }
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color.white.opacity(0.15), lineWidth: 1)
                        )
                )
        }
    }
    
    #if os(iOS)
    private func labeledTextField(label: String, text: Binding<String>, id: String, contentType: UITextContentType? = nil) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 24) {
            Text(label)
                .frame(width: 140, alignment: .trailing)
                .foregroundColor(.secondary)
            TextField(label, text: text)
                .textContentType(contentType)
                .accessibilityIdentifier("profile.field.\(id)")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(rowDivider)
    }
    #else
    private func labeledTextField(label: String, text: Binding<String>, id: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 24) {
            Text(label)
                .frame(width: 140, alignment: .trailing)
                .foregroundColor(.secondary)
            TextField(label, text: text)
                .accessibilityIdentifier("profile.field.\(id)")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(rowDivider)
    }
    #endif
    
    private func datePickerRow(label: String, date: Binding<Date>, id: String, optional: Bool = false) -> some View {
        HStack(alignment: .center, spacing: 24) {
            Text(label)
                .frame(width: 140, alignment: .trailing)
                .foregroundColor(.secondary)
            DatePicker(label, selection: date, displayedComponents: .date)
                .labelsHidden()
                .accessibilityIdentifier("profile.field.\(id)")
            if optional {
                Button(session.birthday == nil ? "Set" : "Clear") {
                    if session.birthday == nil { session.birthday = Date() } else { session.birthday = nil }
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("profile.field.birthday.toggle")
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(rowDivider)
    }
    
    private var rowDivider: some View {
        VStack(spacing: 0) {
            Divider().opacity(0.15)
            Color.clear.frame(height: 0)
        }
    }
    
    private var validationIssuesBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Issues preventing save:")
                .font(.subheadline.weight(.semibold))
            ForEach(currentIssues, id: \.self) { issue in
                Text("• " + message(for: issue))
                    .foregroundColor(.red)
                    .accessibilityIdentifier("profile.validation.\(issueKey(issue))")
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.red.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.red.opacity(0.25), lineWidth: 1)
                )
        )
        .accessibilityIdentifier("profile.validation.container")
    }
    
    // MARK: - Validation Helpers
    private var validationIssueMessages: [String] { explicitValidationIssues.map { message(for: $0) } }
    private func message(for issue: PersonEditSession.ValidationError) -> String {
        switch issue {
        case .emptyFirstName: return "First name cannot be empty"
        case .emptyLastName: return "Last name cannot be empty"
        case .emptyCurrentTitle: return "Job title cannot be empty"
        }
    }
    private func issueKey(_ issue: PersonEditSession.ValidationError) -> String {
        switch issue {
        case .emptyFirstName: return "firstName"
        case .emptyLastName: return "lastName"
        case .emptyCurrentTitle: return "currentTitle"
        }
    }
    
    // MARK: - Actions
    private func performSave() {
        explicitValidationIssues = currentIssues
        guard explicitValidationIssues.isEmpty else {
            showValidationAlert = true
            return
        }
        guard isDirty else { dismiss(); return }
        isSaving = true
        let draft = session
        Task { @MainActor in
            do {
                try await personService.updatePerson(from: draft)
                dismiss()
            } catch {
                showGenericErrorAlert = true
            }
            isSaving = false
        }
    }
}

// MARK: - Preview
#Preview {
    let samplePerson = Person(
        firstName: "John",
        lastName: "Doe",
        currentTitle: "Software Engineer",
        onboardDate: Date(),
        onboardTitle: "Engineer"
    )
    EditPersonView(person: samplePerson)
        .environmentObject(PersonService(persistenceService: InMemoryPersistenceService()))
}
