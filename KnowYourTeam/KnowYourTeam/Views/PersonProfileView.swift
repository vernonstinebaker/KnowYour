import SwiftUI
import KnowYourCore
import SwiftData

/// Unified profile view combining read-only and edit modes.
/// Replaces previous PersonDetailView + modal EditPersonView sheet.
struct PersonProfileView: View {
    let person: Person
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    
    // Editing State
    @State private var isEditing = false
    @State private var session: PersonEditSession? = nil
    @State private var showDiscardConfirm = false
    @State private var showValidationAlert = false
    @State private var showSaveErrorAlert = false
    @State private var isSaving = false
    
    // Focus / scrolling
    @FocusState private var focusedField: Field?
    @Namespace private var scrollSpace
    
    private enum Field: Hashable {
        case firstName, middleName, lastName, preferredName, currentTitle
        case onboardDate, birthday
    }
    
    // MARK: - Body
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                #if os(iOS)
                Color(.systemBackground).ignoresSafeArea()
                #else
                macOSBackground
                #endif
                mainAdaptiveLayout(size: geometry.size)
            }
        }
        .alert("Discard Changes?", isPresented: $showDiscardConfirm) {
            Button("Keep Editing", role: .cancel) {}
            Button("Discard", role: .destructive) { cancelEdits(discardConfirmed: true) }
        } message: {
            Text("You have unsaved changes. Discard them?")
        }
        .alert("Validation Issues", isPresented: $showValidationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(validationMessages.joined(separator: "\n"))
        }
        .alert("Save Failed", isPresented: $showSaveErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("An unexpected error occurred while saving. Please try again.")
        }
        .overlay(alignment: .topTrailing) { toolbarButtonCluster }
        #if os(macOS)
        .frame(minWidth: PersonEditLayout.detailMinWidth, minHeight: PersonEditLayout.detailMinHeight)
        #endif
    }
    
    // MARK: - New Unified Adaptive Layout
    @ViewBuilder
    private func mainAdaptiveLayout(size: CGSize) -> some View {
        if isCompactPhone(size: size) {
            phoneLayout(totalSize: size)
        } else {
            // New layout: top 1/4 hero (image + read-only summary + editable basics to the right), scrollable demographics below
            let targetWidth = size.width * 0.9
            let containerWidth = min(targetWidth, size.width - 40)
            VStack(spacing: 0) {
                topHeroSection(size: CGSize(width: containerWidth, height: max(size.height * 0.25, 240)))
                    .frame(width: containerWidth)
                    .frame(height: max(size.height * 0.25, 240))
                Divider().opacity(0.15)
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 32) {
                            // Basic info now in hero; exclude here
                            datesSection
                            relationshipsSection
                            Spacer(minLength: 80)
                        }
                        .padding(.horizontal, 32)
                        .padding(.top, 32)
                        .padding(.bottom, 48)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .onChange(of: focusedField) { old, new in
                            guard let target = new else { return }
                            withAnimation(.easeInOut) { proxy.scrollTo(target, anchor: .center) }
                        }
                    }
                    .frame(width: containerWidth)
                }
                .background(mainPanelBackground)
            }
            .frame(maxWidth: containerWidth)
            .frame(maxWidth: .infinity)
            .frame(height: size.height, alignment: .top)
            .padding(.top, 0)
        }
    }

    private func isCompactPhone(size: CGSize) -> Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .phone && size.width < 700
        #else
        return false
        #endif
    }
    
    // MARK: - macOS Background
    private var macOSBackground: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.12),
                    Color(red: 0.08, green: 0.12, blue: 0.20),
                    Color(red: 0.12, green: 0.08, blue: 0.25),
                    Color(red: 0.06, green: 0.08, blue: 0.15)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            RadialGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.1),
                    Color.cyan.opacity(0.08),
                    Color.clear
                ]),
                center: .center,
                startRadius: 100,
                endRadius: 400
            )
            .ignoresSafeArea()
            Rectangle().fill(.ultraThinMaterial.opacity(0.4)).ignoresSafeArea()
        }
    }
    
    // MARK: - Sidebar Layout (macOS + iPad)
    // Legacy sidebarLayout & phoneLayout removed in favor of adaptive topHero + scroll design

    private func phoneLayout(totalSize: CGSize) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                topHeroSection(size: CGSize(width: totalSize.width, height: max(totalSize.height * 0.32, 300)))
                    .frame(height: max(totalSize.height * 0.32, 300))
                basicInfoFormSection
                datesSection
                relationshipsSection
                Spacer(minLength: 60)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 48)
        }
    }
    // MARK: - Sidebar (Profile) Content
    private var profileSidebar: some View { EmptyView() } // Deprecated by new layout

    private func topHeroSection(size: CGSize) -> some View {
        GeometryReader { geo in
            let available = geo.size
            let squareSide = min(available.height, available.width) * 0.25
            HStack(alignment: .top, spacing: 40) {
                VStack(alignment: .leading, spacing: 12) {
                    profileImageView(size: squareSide)
                        .accessibilityIdentifier("profile.image.display")
                    if !isEditing { // read-only summary under image when not editing
                        VStack(alignment: .leading, spacing: 4) {
                            Text(person.fullName).font(.title2.weight(.semibold))
                            if !person.currentTitle.isEmpty {
                                Text(person.currentTitle)
                                    .font(.callout)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .frame(width: squareSide, alignment: .topLeading)
                VStack(alignment: .leading, spacing: 20) {
                    // Basic demographic info to the right of image (editable)
                    HStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) { editableTextField(label: "First Name", value: Binding(get: { session?.firstName ?? person.firstName }, set: { session?.firstName = $0 }), id: "firstName") }
                        VStack(alignment: .leading, spacing: 8) { editableTextField(label: "Middle Name", value: Binding(get: { session?.middleName ?? (person.middleName ?? "") }, set: { session?.middleName = $0 }), id: "middleName") }
                        VStack(alignment: .leading, spacing: 8) { lastNameField }
                        VStack(alignment: .leading, spacing: 8) { editableTextField(label: "Preferred", value: Binding(get: { session?.preferredName ?? (person.preferredName ?? "") }, set: { session?.preferredName = $0 }), id: "preferredName") }
                    }
                    HStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) { editableTextField(label: "Job Title", value: Binding(get: { session?.currentTitle ?? person.currentTitle }, set: { session?.currentTitle = $0 }), id: "currentTitle") }
                        Spacer()
                    }
                }
                .disabled(!isEditing)
                .opacity(isEditing ? 1 : 0.9)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 32)
            .padding(.top, 28)
            .frame(width: available.width, height: available.height, alignment: .topLeading)
            .background(sidebarBackground)
        }
    }
    
    private var nameTitleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(person.fullName)
                .font(.title.weight(.semibold))
            if !person.currentTitle.isEmpty {
                Text(person.currentTitle)
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Basic Info Edit Fields (large layout)
    private var basicInfoEditFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            editableTextField(label: "First Name", value: Binding(get: { session?.firstName ?? person.firstName }, set: { session?.firstName = $0 }), id: "firstName")
                .focused($focusedField, equals: .firstName)
                .id(Field.firstName)
            editableTextField(label: "Middle Name", value: Binding(get: { session?.middleName ?? (person.middleName ?? "") }, set: { session?.middleName = $0 }), id: "middleName")
                .focused($focusedField, equals: .middleName)
                .id(Field.middleName)
            lastNameField
                .focused($focusedField, equals: .lastName)
                .id(Field.lastName)
            editableTextField(label: "Preferred", value: Binding(get: { session?.preferredName ?? (person.preferredName ?? "") }, set: { session?.preferredName = $0 }), id: "preferredName")
                .focused($focusedField, equals: .preferredName)
                .id(Field.preferredName)
            editableTextField(label: "Job Title", value: Binding(get: { session?.currentTitle ?? person.currentTitle }, set: { session?.currentTitle = $0 }), id: "currentTitle")
                .focused($focusedField, equals: .currentTitle)
                .id(Field.currentTitle)
        }
        .font(.subheadline)
    }

    private var basicInfoFormSection: some View {
        Group {
            sectionHeader("Basic Info")
            basicInfoEditFields
                .disabled(!isEditing)
                .opacity(isEditing ? 1 : 0.85)
        }
    }

    private var lastNameField: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("LAST NAME").font(.caption.weight(.semibold)).foregroundColor(.secondary)
            let binding = Binding(get: { session?.lastName ?? person.lastName }, set: { session?.lastName = $0 })
            ZStack {
                if isEditing && (session?.lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.red.opacity(0.08))
                        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.red.opacity(0.25), lineWidth: 1))
                }
                TextField("Last Name", text: binding)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("profile.field.lastName")
            }
        }
    }
    
    // MARK: - Dates Section
    private var datesSection: some View {
        Group {
            sectionHeader("Dates")
            VStack(alignment: .leading, spacing: 8) {
                if isEditing {
                    DatePicker("Onboard Date", selection: Binding(get: { session?.onboardDate ?? person.onboardDate }, set: { session?.onboardDate = $0 }), displayedComponents: .date)
                        .accessibilityIdentifier("profile.field.onboardDate")
                        .focused($focusedField, equals: .onboardDate)
                        .id(Field.onboardDate)
                    HStack(spacing: 16) {
                        DatePicker("Birthday", selection: Binding(get: { session?.birthday ?? Date() }, set: { session?.birthday = $0 }), displayedComponents: .date)
                            .labelsHidden()
                            .accessibilityIdentifier("profile.field.birthday")
                            .focused($focusedField, equals: .birthday)
                            .id(Field.birthday)
                        Button(session?.birthday == nil ? "Set" : "Clear") {
                            if session?.birthday == nil { session?.birthday = Date() } else { session?.birthday = nil }
                        }
                        .buttonStyle(.borderless)
                        .accessibilityIdentifier("profile.field.birthday.toggle")
                    }
                } else {
                     fieldRow(title: "Onboard Date", value: DateFormatter.localizedString(from: person.onboardDate, dateStyle: .medium, timeStyle: .none))
                    if let birthday = person.birthday { fieldRow(title: "Birthday", value: DateFormatter.localizedString(from: birthday, dateStyle: .medium, timeStyle: .none)) }
                }
            }
            .padding(.bottom, 8)
        }
    }
    
    // MARK: - Relationships Section (placeholder)
    private var relationshipsSection: some View {
        Group {
            // Placeholder for future relationships / custom fields
        }
    }
    
    // MARK: - Helpers
    private func editableTextField(label: String, value: Binding<String>, id: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased()).font(.caption.weight(.semibold)).foregroundColor(.secondary)
            TextField(label, text: value)
                .textFieldStyle(.roundedBorder)
                .accessibilityIdentifier("profile.field.\(id)")
        }
    }
    
    private func fieldRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.headline)
            Text(value).font(.body)
        }
        .padding(.vertical, 4)
    }
    
    private func sectionHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.caption.weight(.semibold))
            .foregroundColor(.secondary)
            .padding(.leading, 4)
    }
    
    private func profileImageView(size: CGFloat) -> some View {
        VStack(spacing: 0) {
            if let image = person.profileImage {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.white.opacity(0.25), lineWidth: 1))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.gray.opacity(0.15))
                        .frame(width: size, height: size)
                    Image(systemName: "person.fill")
                        .font(.system(size: size * 0.45))
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private var sidebarBackground: some View {
        #if os(macOS)
        ZStack {
            Rectangle().fill(.regularMaterial)
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.white.opacity(0.05),
                    Color.clear,
                    Color.black.opacity(0.1)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            HStack { Rectangle().fill(Color.white.opacity(0.15)).frame(width: 0.5); Spacer() }
        }
        #else
        Color(.systemBackground)
        #endif
    }
    
    private var mainPanelBackground: some View {
        #if os(macOS)
        ZStack {
            Rectangle().fill(.regularMaterial)
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.white.opacity(0.05),
                    Color.clear,
                    Color.black.opacity(0.1)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            HStack { Rectangle().fill(Color.white.opacity(0.15)).frame(width: 0.5); Spacer() }
        }
        #else
        Color(.secondarySystemBackground)
        #endif
    }
    
    // MARK: - Toolbar
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent { EmptyToolbarContent() }

    private struct EmptyToolbarContent: ToolbarContent {
        var body: some ToolbarContent {
            ToolbarItem(placement: .automatic) { EmptyView() }
        }
    }

    // Manual overlay cluster since NavigationStack removed
    @ViewBuilder private var toolbarButtonCluster: some View {
        HStack(spacing: 12) {
            if isEditing {
                cancelButton
                saveButton
            } else {
                doneButton
                editButton
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial.opacity(DesignTokens.Opacity.toolbarUltraThin))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5))
        .padding(16)
    }
    
    private var doneButton: some View { Button("Done") { dismiss() } }
    private var editButton: some View { Button("Edit") { beginEditing() }.accessibilityIdentifier("profile.edit.button") }
    private var cancelButton: some View { Button("Cancel") { cancelEdits(discardConfirmed: false) }.accessibilityIdentifier("profile.edit.cancel") }
    private var saveButton: some View { Button(action: performSave) { Group { if isSaving { ProgressView() } else { Text("Save") } } }.disabled(!canSave).accessibilityIdentifier("profile.edit.save") }
    
    // MARK: - Validation & Save Logic
    private var canSave: Bool {
        guard let session else { return false }
        return session.isDirty(comparedTo: person) && session.validate().isEmpty && !isSaving
    }
    private var validationMessages: [String] { (session?.validate() ?? []).map(message(for:)) }
    

    
    private func message(for issue: PersonEditSession.ValidationError) -> String {
        switch issue {
        case .emptyLastName: return "Last name cannot be empty"
        }
    }
    private func issueKey(_ issue: PersonEditSession.ValidationError) -> String {
        switch issue {
        case .emptyLastName: return "lastName"
        }
    }
    
    // MARK: - Editing Actions
    private func beginEditing() {
        session = PersonEditSession(person: person)
        withAnimation { isEditing = true }
        #if os(iOS)
        UIAccessibility.post(notification: .announcement, argument: "Editing profile")
        #endif
    }
    private func cancelEdits(discardConfirmed: Bool) {
        guard let session, session.isDirty(comparedTo: person), !discardConfirmed else {
            // Either no dirty changes or user confirmed discard
            self.session = nil
            withAnimation { isEditing = false }
            return
        }
        showDiscardConfirm = true
    }
    private func performSave() {
        guard let session else { return }
        let issues = session.validate()
        guard issues.isEmpty else { showValidationAlert = true; return }
        guard session.isDirty(comparedTo: person) else {
            // No changes; just exit
            self.session = nil
            withAnimation { isEditing = false }
            return
        }
        isSaving = true
        let draft = session
        Task { @MainActor in
            do {
                try await personService.updatePerson(from: draft)
                self.session = nil
                withAnimation { isEditing = false }
            } catch {
                showSaveErrorAlert = true
            }
            isSaving = false
        }
    }
}

// MARK: - Preview
#Preview {
    let samplePerson = Person(
        firstName: "Jane",
        lastName: "Smith",
        currentTitle: "Product Manager",
        onboardDate: Date(),
        onboardTitle: "Product Manager"
    )
    PersonProfileView(person: samplePerson)
        .environmentObject(PersonService(persistenceService: InMemoryPersistenceService()))
        .environmentObject(TeamService(container: {
            let schema = Schema([
                Person.self,
                Team.self,
                AppSettings.self
            ] as! [any PersistentModel.Type])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            let container = try! ModelContainer(for: schema, configurations: [configuration])
            return container
        }()))
}
