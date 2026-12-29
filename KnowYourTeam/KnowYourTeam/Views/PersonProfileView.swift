import KnowYourCore
import os.log
import SwiftData

// NOTE 2025-10-03 (W): Employment tab & UI integration complete (see AGENTS.md Implementation Note W).
import SwiftUI

/// Enhanced profile view with improved visual hierarchy and additional functionality.
/// Features dynamic hero section, tabbed navigation, and enhanced visual design.
struct PersonProfileView: View {
    let person: Person

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private func scaledFont(_ style: Font.TextStyle, weight: Font.Weight? = nil) -> Font {
        let baseFont = Font.system(style, design: .default)
        return weight.map { baseFont.weight($0) } ?? baseFont
    }

    private func scaledTitleFont(weight: Font.Weight = .semibold) -> Font {
        DesignTokens.Typography.title2.weight(weight)
    }

    private func scaledBodyFont(weight: Font.Weight = .regular) -> Font {
        DesignTokens.Typography.body.weight(weight)
    }

    private func scaledCaptionFont(weight: Font.Weight = .regular) -> Font {
        DesignTokens.Typography.caption.weight(weight)
    }

    @Environment(PersonService.self) private var personService
    @Environment(TeamService.self) private var teamService
    @Environment(SettingsService.self) private var settingsService

    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "PersonProfileView")

    // Editing State
    @State private var isEditing = false
    @State private var session: PersonEditSession?
    @State private var showDiscardDialog = false
    @State private var showSaveErrorAlert = false
    @State private var isSaving = false
    @State private var previousValidationErrorCount = 0
    @State private var submitAttempted = false
    @State private var touchedRelationshipDrafts: Set<UUID> = []
    @State private var notificationTokens: [NSObjectProtocol] = []

    /// Share State
    @State private var showingShareExport = false

    /// Tab Navigation
    @State private var selectedTab: ProfileTab = .overview

    /// Focus / scrolling
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case firstName, middleName, lastName, preferredName, currentTitle
        case onboardDate, birthday
    }

    private enum ProfileTab: String, CaseIterable {
        case overview = "Overview"
        case teams = "Teams"
        case relationships = "Relationships"
        case employment = "Employment"
        case activity = "Activity"
    }

    // MARK: - Accessibility-Aware Materials

    private var accessibleUltraThinMaterial: AnyShapeStyle {
        if reduceTransparency {
            #if os(iOS)
                AnyShapeStyle(Color(.systemBackground))
            #else
                AnyShapeStyle(Color(NSColor.controlBackgroundColor))
            #endif
        } else {
            AnyShapeStyle(.ultraThinMaterial)
        }
    }

    private var accessibleRegularMaterial: AnyShapeStyle {
        if reduceTransparency {
            #if os(iOS)
                AnyShapeStyle(Color(.secondarySystemBackground))
            #else
                AnyShapeStyle(Color(NSColor.controlColor))
            #endif
        } else {
            AnyShapeStyle(.regularMaterial)
        }
    }

    // MARK: - Body

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                #if os(iOS)
                    Color(.systemGroupedBackground).ignoresSafeArea()
                #else
                    macOSBackground
                #endif

                if sizeClass == .regular || proxy.size.width >= 760 {
                    twoColumnLayout(availableWidth: proxy.size.width)
                } else {
                    singleColumnLayout(availableWidth: proxy.size.width)
                }
            }
        }
        .navigationTitle(person.fullName)
        #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
        #endif
            .onChange(of: session) { _, _ in
                announceValidationErrorsIfNeeded()
            }
            .onAppear {
                guard notificationTokens.isEmpty else { return }
                let finishToken = NotificationCenter.default.addObserver(
                    forName: NSNotification.Name("FinishProfileEditing"),
                    object: nil,
                    queue: .main
                ) { _ in
                    MainActor.assumeIsolated {
                        if isEditing {
                            performSave()
                        }
                    }
                }
                let cancelToken = NotificationCenter.default.addObserver(
                    forName: NSNotification.Name("CancelProfileEditing"),
                    object: nil,
                    queue: .main
                ) { _ in
                    MainActor.assumeIsolated {
                        if isEditing {
                            cancelEdits(discardConfirmed: false)
                        }
                    }
                }
                notificationTokens = [finishToken, cancelToken]
                let args = ProcessInfo.processInfo.arguments
                if let idx = args.firstIndex(of: "-OpenProfileTab"), idx + 1 < args.count {
                    let tabName = args[idx + 1].lowercased()
                    if let match = ProfileTab.allCases.first(where: { $0.rawValue.lowercased() == tabName }) {
                        selectedTab = match
                    }
                }
            }
            .onDisappear {
                for token in notificationTokens {
                    NotificationCenter.default.removeObserver(token)
                }
                notificationTokens.removeAll()
            }
            .alert("Save Failed", isPresented: $showSaveErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("An unexpected error occurred while saving. Please try again.")
            }
            .sheet(isPresented: $showDiscardDialog) {
                if let session {
                    DiscardChangesDialog(
                        session: session,
                        originalPerson: person,
                        onDiscard: {
                            showDiscardDialog = false
                            cancelEdits(discardConfirmed: true)
                        },
                        onCancel: {
                            showDiscardDialog = false
                        }
                    )
                } else {
                    // Safety: if session vanished, just close dialog
                    Button("Close") { showDiscardDialog = false }
                }
            }
            .sheet(isPresented: $showingShareExport) {
                ShareExportView(
                    personService: personService,
                    teamService: teamService,
                    settingsService: settingsService,
                    onDismiss: { showingShareExport = false },
                    initialScope: .person(person.id)
                )
            }
            .toolbar { toolbarContent }
        #if os(macOS)
            .frame(
                minWidth: max(400, PersonEditLayout.detailMinWidth),
                minHeight: max(300, PersonEditLayout.detailMinHeight)
            )
        #endif
    }

    // MARK: - Two Column Layout (macOS & iPad)

    private func twoColumnLayout(availableWidth: CGFloat) -> some View {
        let sidebarWidth = max(PersonEditLayout.sidebarMinWidth, min(400, availableWidth * 0.35))

        return HStack(spacing: 0) {
            // Sidebar Column
            sidebarColumn
                .frame(width: sidebarWidth)
                .overlay(
                    Rectangle()
                        .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
                )

            // Main Content Column
            mainContentColumn(availableWidth: max(0, availableWidth - sidebarWidth))
        }
    }

    // MARK: - Single Column Layout (iPhone)

    private func singleColumnLayout(availableWidth: CGFloat) -> some View {
        VStack(spacing: 0) {
            // Enhanced Hero Section
            enhancedHeroSection(availableWidth: availableWidth)

            // Tab Navigation
            tabNavigationBar

            // Tab Content
            tabContentView(availableWidth: availableWidth)
        }
    }

    // MARK: - Sidebar Column

    private var sidebarColumn: some View {
        let assignedTeams = teamService.teams.filter { teamService.getTeamMembers(teamId: $0.id).contains(person.id) }

        return ScrollView {
            VStack(spacing: 0) {
                // Profile Header
                VStack(spacing: DesignTokens.Spacing.xl) {
                    profileImageView(size: 132)
                        .accessibilityIdentifier("profile.image.display")
                        .floatingShadow()

                    VStack(spacing: DesignTokens.Spacing.xs) {
                        Text(person.fullName)
                            .font(scaledTitleFont())
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)

                        if !person.currentTitle.isEmpty {
                            Text(person.currentTitle)
                                .font(scaledBodyFont())
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }

                    if !assignedTeams.isEmpty {
                        FlowLayout(spacing: DesignTokens.Spacing.xs) {
                            ForEach(assignedTeams) { team in
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(team.color.color)
                                        .frame(width: 7, height: 7)
                                    Text(team.name)
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(team.color.color.opacity(0.12), in: Capsule())
                            }
                        }
                    }

                    tenureStat
                        .padding(.top, DesignTokens.Spacing.xs)
                }
                .padding(.horizontal, DesignTokens.Spacing.xxl)
                .padding(.top, DesignTokens.Spacing.profileTopPadding)
                .padding(.bottom, DesignTokens.Spacing.xxl)

                Divider()
                    .padding(.horizontal, DesignTokens.Spacing.xl)

                // At-a-glance facts
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
                    if let birthday = person.birthday, settingsService.settings.biographicalDisplay.showBirthday {
                        sidebarFactRow(
                            icon: "gift.fill",
                            label: "Birthday",
                            value: birthday.formatted(date: .abbreviated, time: .omitted)
                        )
                    }
                    if settingsService.settings.biographicalDisplay.showOnboardDate {
                        sidebarFactRow(
                            icon: "calendar",
                            label: "Started",
                            value: person.onboardDate.formatted(date: .abbreviated, time: .omitted)
                        )
                    }
                    sidebarFactRow(
                        icon: "heart.fill",
                        label: "Relationships",
                        value: "\(person.relationships.count)"
                    )
                    sidebarFactRow(
                        icon: "clock.fill",
                        label: "Activities",
                        value: "\(person.activities.count)"
                    )
                    if let email = person.email, !email.isEmpty {
                        sidebarFactRow(icon: "envelope.fill", label: "Email", value: email)
                    }
                    if let phone = person.phone, !phone.isEmpty {
                        sidebarFactRow(icon: "phone.fill", label: "Phone", value: phone)
                    }
                }
                .padding(.horizontal, DesignTokens.Spacing.xxl)
                .padding(.vertical, DesignTokens.Spacing.xl)
            }
        }
    }

    private func sidebarFactRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: DesignTokens.Spacing.m) {
            Image(systemName: icon)
                .font(.caption.weight(.medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 18)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer(minLength: 8)
            Text(value)
                .font(.caption.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
    }

    // MARK: - Main Content Column

    private func mainContentColumn(availableWidth: CGFloat) -> some View {
        VStack(spacing: 0) {
            // Tab Navigation
            tabNavigationBar

            // Tab Content
            tabContentView(availableWidth: availableWidth)
        }
    }

    // MARK: - macOS Background

    private var macOSBackground: some View {
        Rectangle()
            .fill(.background)
            .ignoresSafeArea()
    }

    // MARK: - Enhanced Hero Section

    private func enhancedHeroSection(availableWidth: CGFloat) -> some View {
        let imageSize: CGFloat = availableWidth < 400 ? 96 : 112

        return HStack(alignment: .center, spacing: DesignTokens.Spacing.l) {
            profileImageView(size: imageSize)
                .accessibilityIdentifier("profile.image.display")
                .floatingShadow()

            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(person.fullName)
                    .font(scaledTitleFont())
                    .foregroundStyle(.primary)
                    .accessibilityIdentifier("profile.hero.name")

                if !person.currentTitle.isEmpty {
                    Text(person.currentTitle)
                        .font(scaledBodyFont())
                        .foregroundStyle(.secondary)
                }

                tenureStat
                    .padding(.top, DesignTokens.Spacing.xs)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, DesignTokens.Spacing.l)
        .padding(.vertical, DesignTokens.Spacing.l)
    }

    private func statItem(count: Int, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label.uppercased())
                .font(.caption2.weight(.semibold))
                .tracking(0.5)
                .foregroundStyle(.secondary)
            Text("\(count)")
                .font(DesignTokens.Typography.title3.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.primary)
        }
    }

    private var tenureStat: some View {
        let now = Date()
        let result: TenureDisplay = if isEditing {
            TenureFormatter.topLevelTenure(for: person, session: session, now: now)
        } else {
            TenureFormatter.topLevelTenure(for: person, now: now)
        }
        let accessibilityValue: String = {
            if result.years >= 1 { return "\(result.years) \(result.years == 1 ? "Year" : "Years")" }
            if result.isLessThanOneMonth { return "Less than 1 Month" }
            return "\(result.months) \(result.months == 1 ? "Month" : "Months")"
        }()
        if result.years >= 1 {
            return AnyView(
                statItem(count: result.years, label: result.years == 1 ? "Year" : "Years")
                    .accessibilityLabel("Tenure")
                    .accessibilityValue(accessibilityValue)
                    .accessibilityIdentifier("profile.header.tenure")
            )
        } else if result.isLessThanOneMonth {
            return AnyView(
                VStack(spacing: 4) {
                    Text("MONTH")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                    Text("<1")
                        .font(.system(.title3, design: .default, weight: .semibold))
                        .foregroundColor(.primary)
                }
                .accessibilityLabel("Tenure")
                .accessibilityValue(accessibilityValue)
                .accessibilityIdentifier("profile.header.tenure")
            )
        } else {
            return AnyView(
                statItem(count: result.months, label: result.months == 1 ? "Month" : "Months")
                    .accessibilityLabel("Tenure")
                    .accessibilityValue(accessibilityValue)
                    .accessibilityIdentifier("profile.header.tenure")
            )
        }
    }

    private func companyTenureView(_ company: EmploymentCompany) -> some View {
        let result = TenureFormatter.companyTenure(company, now: Date())
        let accessibilityValue: String = {
            if result.years >= 1 { return "\(result.years) \(result.years == 1 ? "Year" : "Years")" }
            if result.isLessThanOneMonth { return "Less than 1 Month" }
            return "\(result.months) \(result.months == 1 ? "Month" : "Months")"
        }()
        if result.years >= 1 {
            return AnyView(
                statItem(count: result.years, label: result.years == 1 ? "Year" : "Years")
                    .accessibilityLabel("Company Tenure")
                    .accessibilityValue(accessibilityValue)
                    .accessibilityIdentifier("profile.employment.company.tenure.\(company.id.uuidString)")
            )
        } else if result.isLessThanOneMonth {
            return AnyView(
                VStack(spacing: 4) {
                    Text("MONTH")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                    Text("<1")
                        .font(.system(.title3, design: .default, weight: .semibold))
                        .foregroundColor(.primary)
                }
                .accessibilityLabel("Company Tenure")
                .accessibilityValue(accessibilityValue)
                .accessibilityIdentifier("profile.employment.company.tenure.\(company.id.uuidString)")
            )
        } else {
            return AnyView(
                statItem(count: result.months, label: result.months == 1 ? "Month" : "Months")
                    .accessibilityLabel("Company Tenure")
                    .accessibilityValue(accessibilityValue)
                    .accessibilityIdentifier("profile.employment.company.tenure.\(company.id.uuidString)")
            )
        }
    }

    // MARK: - Tenure Formatting Helpers

    struct TenureDisplay {
        let years: Int
        let months: Int
        let isLessThanOneMonth: Bool
    }

    enum TenureFormatter {
        static func topLevelTenure(for person: Person, now: Date) -> TenureDisplay {
            // Selection order simplified (Implementation Note AE): current company start -> onboardDate -> now
            // safeguard
            let currentCompany = person.employmentHistory.first { $0.isCurrent }
            let preferredStart = currentCompany?.startDate ?? person.onboardDate
            var effective = preferredStart
            if effective > now { // future date protection
                if person.onboardDate <= now {
                    effective = person.onboardDate
                } else {
                    effective = now
                }
            }
            return components(from: effective, to: now)
        }

        static func topLevelTenure(for person: Person, session: PersonEditSession?, now: Date) -> TenureDisplay {
            // Draft-aware: consider current draft company if editing, else fallback to persisted logic
            if let session {
                if let currentDraft = session.employmentDrafts.first(where: { $0.isCurrent && !$0.isDeleted }) {
                    let start = currentDraft.startDate
                    let effectiveStart = start > now ? (session.onboardDate <= now ? session.onboardDate : now) : start
                    return components(from: effectiveStart, to: now)
                } else {
                    let start = session.onboardDate
                    let effectiveStart = start > now ? now : start
                    return components(from: effectiveStart, to: now)
                }
            }
            return topLevelTenure(for: person, now: now)
        }

        static func companyTenure(_ company: EmploymentCompany, now: Date) -> TenureDisplay {
            let end = company.endDate ?? now
            let start = min(company.startDate, end) // prevent negative
            return components(from: start, to: end)
        }

        private static func components(from start: Date, to end: Date) -> TenureDisplay {
            let comps = Calendar.current.dateComponents([.year, .month], from: start, to: end)
            let years = max(0, comps.year ?? 0)
            let months = max(0, comps.month ?? 0)
            let lt1 = years == 0 && months == 0 && start <=
                end // Treat same-day start as <1 month (future fallback or first day)
            return TenureDisplay(years: years, months: months, isLessThanOneMonth: lt1)
        }
    }

    // MARK: - Tab Navigation Bar

    @ViewBuilder
    private var tabNavigationBar: some View {
        #if os(iOS)
            if sizeClass == .compact {
                ScrollViewReader { scrollProxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: DesignTokens.Spacing.s) {
                            ForEach(ProfileTab.allCases, id: \.self) { tab in
                                let isSelected = selectedTab == tab
                                Button {
                                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                                        selectedTab = tab
                                    }
                                } label: {
                                    Text(tab.rawValue)
                                        .font(.subheadline.weight(isSelected ? .semibold : .medium))
                                        .foregroundStyle(isSelected ? .white : .primary)
                                        .lineLimit(1)
                                        .fixedSize()
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 7)
                                        .background(
                                            Capsule()
                                                .fill(isSelected ? Color.accentColor : Color.secondary.opacity(0.12))
                                        )
                                }
                                .buttonStyle(.plain)
                                .id(tab)
                                .accessibilityIdentifier("profile.tab.\(tab.rawValue.lowercased())")
                            }
                        }
                        .padding(.horizontal, DesignTokens.Spacing.l)
                        .padding(.vertical, DesignTokens.Spacing.s)
                    }
                    .onAppear {
                        scrollProxy.scrollTo(selectedTab, anchor: .center)
                    }
                    .onChange(of: selectedTab) { _, newTab in
                        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
                            scrollProxy.scrollTo(newTab, anchor: .center)
                        }
                    }
                }
            } else {
                segmentedTabPicker
                    .padding(.horizontal, DesignTokens.Spacing.l)
                    .padding(.vertical, DesignTokens.Spacing.s)
            }
        #else
            segmentedTabPicker
                .padding(.horizontal, DesignTokens.Spacing.xl)
                .padding(.vertical, DesignTokens.Spacing.s)
        #endif
    }

    private var segmentedTabPicker: some View {
        Picker("", selection: $selectedTab) {
            ForEach(ProfileTab.allCases, id: \.self) { tab in
                Text(tab.rawValue).tag(tab)
                    .accessibilityIdentifier("profile.tab.\(tab.rawValue.lowercased())")
            }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - Tab Content

    private func tabContentView(availableWidth: CGFloat) -> some View {
        let horizontalPadding: CGFloat = {
            #if os(iOS)
                sizeClass == .compact ? DesignTokens.Spacing.l : DesignTokens.Spacing.xxxl
            #else
                DesignTokens.Spacing.xxxl
            #endif
        }()

        return ScrollView {
            VStack(spacing: 0) {
                switch selectedTab {
                case .overview:
                    overviewTabContent(availableWidth: availableWidth)
                case .relationships:
                    relationshipsTabContent(availableWidth: availableWidth)
                case .employment:
                    employmentTabContent(availableWidth: availableWidth)
                case .teams:
                    teamsTabContent(availableWidth: availableWidth)
                case .activity:
                    activityTabContent(availableWidth: availableWidth)
                }

                Spacer(minLength: 100)
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.top, 20)
            .padding(.bottom, 48)
        }
    }

    // MARK: - Overview Tab

    private func overviewTabContent(availableWidth: CGFloat) -> some View {
        VStack(spacing: DesignTokens.Spacing.xxxl) {
            if isEditing, let session {
                let errors = session.errorsForSection(.overview)
                if !errors.isEmpty {
                    ValidationBanner(
                        messages: errors.map(PersonEditSession.message(for:)),
                        severity: .error,
                        title: "Please fix the following issues:"
                    )
                    .accessibilityIdentifier("profile.validation.overview")
                }
            }
            basicInfoSection(availableWidth: availableWidth)
            datesSection(availableWidth: availableWidth)
            interestsSection
        }
    }

    // MARK: - Relationships Tab

    private func relationshipsTabContent(availableWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 32) {
            sectionHeader("Relationships")
            if isEditing, let session, submitAttempted {
                let errors = session.errorsForSection(.relationships)
                if !errors.isEmpty {
                    ValidationBanner(
                        messages: errors.map(PersonEditSession.message(for:)),
                        severity: .error,
                        title: "Please fix the following issues:"
                    )
                    .accessibilityIdentifier("profile.validation.relationships")
                }
            }
            if isEditing {
                relationshipDraftsEditor
            } else {
                relationshipsReadView
            }
        }
        .accessibilityIdentifier("profile.section.relationships.header")
    }

    // MARK: - Employment Tab

    private func employmentTabContent(availableWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xxxl) {
            sectionHeader("Employment History")
            if isEditing, let session {
                let errors = session.errorsForSection(.employment)
                if !errors.isEmpty {
                    ValidationBanner(
                        messages: errors.map(PersonEditSession.message(for:)),
                        severity: .error,
                        title: "Please fix the following issues:"
                    )
                    .accessibilityIdentifier("profile.validation.employment")
                }
            }
            if isEditing {
                employmentDraftsEditor
            } else {
                employmentReadView
            }
        }
        .accessibilityIdentifier("profile.section.employment")
    }

    // MARK: - Teams Tab

    private func teamsTabContent(availableWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xxl) {
            sectionHeader("Team History")

            TeamHistoryView(personId: person.id, teamService: teamService)
        }
        .accessibilityIdentifier("profile.section.teams")
    }

    // MARK: - Activity Tab

    private func activityTabContent(availableWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xxl) {
            sectionHeader("Recent Activity")
            if isEditing, let session {
                let errors = session.errorsForSection(.activity)
                if !errors.isEmpty {
                    ValidationBanner(
                        messages: errors.map(PersonEditSession.message(for:)),
                        severity: .error,
                        title: "Please fix the following issues:"
                    )
                    .accessibilityIdentifier("profile.validation.activity")
                }
            }
            if isEditing {
                activityDraftsEditor
            } else {
                activityReadView
            }
        }
    }

    // MARK: - Activity (Read Mode)

    @ViewBuilder
    private var activityReadView: some View {
        if person.activities.isEmpty {
            EmptyStateComponent(configuration: .personActivityEmpty())
        } else {
            infoCard {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
                    let activities = person.activities.sorted { $0.startDate < $1.startDate }
                    ForEach(activities) { act in
                        activityDisplayRow(act)
                        if act != activities.last { Divider() }
                    }
                }
            }
        }
    }

    private func activityDisplayRow(_ activity: Activity) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(dateRangeString(start: activity.startDate, end: activity.endDate, openEndedLabel: nil))
                    .font(.caption.weight(.semibold))
                Spacer()
            }
            if let notes = activity.notes, !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(notes)
                    .font(.body)
                    .foregroundColor(.primary)
            }
        }
        .accessibilityIdentifier("profile.activity.display.\(activity.id.uuidString)")
    }

    // MARK: - Activity (Edit Mode)

    private var activityDraftsEditor: some View {
        VStack(spacing: DesignTokens.Spacing.l) {
            if let drafts = session?.activityDrafts {
                ForEach(Array(drafts.enumerated()), id: \.element.id) { idx, _ in
                    if let binding = bindingForActivityDraft(at: idx), !binding.wrappedValue.isDeleted {
                        activityEditRow(draft: binding)
                    }
                }

                Button(action: addActivityDraft) {
                    Label("Add Activity", systemImage: "plus")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("profile.activity.add")
            }
        }
        .padding(DesignTokens.Spacing.l)
        .cardMaterial()
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous))
    }

    private func activityEditRow(draft: Binding<PersonEditSession.ActivityDraft>) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            // Row 0: Include time + delete
            HStack(spacing: DesignTokens.Spacing.s) {
                Text("Include time")
                    .font(DesignTokens.Typography.caption)
                    .foregroundColor(.secondary)

                Toggle("", isOn: Binding(
                    get: { draft.wrappedValue.includesTime },
                    set: { newValue in
                        var value = draft.wrappedValue
                        if newValue {
                            value.enableTimeComponents()
                        } else {
                            value.disableTimeComponents()
                        }
                        draft.wrappedValue = value
                    }
                ))
                .labelsHidden()
                .toggleStyle(.switch)
                .accessibilityLabel("Include time")
                .accessibilityIdentifier("profile.activity.time.toggle.\(draft.wrappedValue.id.uuidString)")

                Spacer()

                Button(role: .destructive) {
                    draft.wrappedValue.isDeleted = true
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("profile.activity.delete.\(draft.wrappedValue.id.uuidString)")
            }

            // Row 1+2: Responsive Start/End layout.
            // On wide layouts, show start/end/clear in a single row.
            // On narrow layouts, gracefully stack.
            ViewThatFits {
                // Horizontal layout (preferred when space allows)
                HStack(spacing: DesignTokens.Spacing.m) {
                    DatePicker(
                        "Start",
                        selection: draft.startDate,
                        displayedComponents: draft.wrappedValue.includesTime ? [.date, .hourAndMinute] : [.date]
                    )
                    .labelsHidden()
                    .accessibilityIdentifier("profile.activity.start.\(draft.wrappedValue.id.uuidString)")

                    if let end = draft.endDate.wrappedValue {
                        DatePicker(
                            "End",
                            selection: Binding(get: { end }, set: { draft.endDate.wrappedValue = $0 }),
                            displayedComponents: draft.wrappedValue.includesTime ? [.date, .hourAndMinute] : [.date]
                        )
                        .labelsHidden()
                        .accessibilityIdentifier("profile.activity.end.\(draft.wrappedValue.id.uuidString)")

                        Button(role: .destructive) {
                            draft.endDate.wrappedValue = nil
                        } label: {
                            Image(systemName: "xmark.circle")
                        }
                        .buttonStyle(.borderless)
                        .accessibilityIdentifier("profile.activity.end.clear.\(draft.wrappedValue.id.uuidString)")
                    } else {
                        Button("Set End") {
                            draft.endDate.wrappedValue = Date()
                        }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("profile.activity.end.set.\(draft.wrappedValue.id.uuidString)")
                    }

                    Spacer(minLength: 0)
                }

                // Vertical fallback when horizontal doesn’t fit
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
                    HStack(spacing: DesignTokens.Spacing.m) {
                        DatePicker(
                            "Start",
                            selection: draft.startDate,
                            displayedComponents: draft.wrappedValue.includesTime ? [.date, .hourAndMinute] : [.date]
                        )
                        .labelsHidden()
                        .accessibilityIdentifier("profile.activity.start.\(draft.wrappedValue.id.uuidString)")

                        Spacer(minLength: 0)
                    }

                    HStack(spacing: DesignTokens.Spacing.m) {
                        if let end = draft.endDate.wrappedValue {
                            DatePicker(
                                "End",
                                selection: Binding(get: { end }, set: { draft.endDate.wrappedValue = $0 }),
                                displayedComponents: draft.wrappedValue.includesTime ? [.date, .hourAndMinute] : [.date]
                            )
                            .labelsHidden()
                            .accessibilityIdentifier("profile.activity.end.\(draft.wrappedValue.id.uuidString)")

                            Button(role: .destructive) {
                                draft.endDate.wrappedValue = nil
                            } label: {
                                Image(systemName: "xmark.circle")
                            }
                            .buttonStyle(.borderless)
                            .accessibilityIdentifier("profile.activity.end.clear.\(draft.wrappedValue.id.uuidString)")
                        } else {
                            Button("Set End") {
                                draft.endDate.wrappedValue = Date()
                            }
                            .buttonStyle(.bordered)
                            .accessibilityIdentifier("profile.activity.end.set.\(draft.wrappedValue.id.uuidString)")
                        }

                        Spacer(minLength: 0)
                    }
                }
            }

            // Row 3: Notes
            TextField("Notes (optional)", text: draft.notes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(3, reservesSpace: true)
                .accessibilityIdentifier("profile.activity.notes.\(draft.wrappedValue.id.uuidString)")
        }
        .padding(DesignTokens.Spacing.m)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
        .overlay(alignment: .topTrailing) {
            if validationContainsActivityDateInversion(id: draft.wrappedValue.id) {
                Text("Date order invalid")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.red)
                    .padding(DesignTokens.Spacing.xs)
                    .background(Color.red.opacity(0.1))
                    .clipShape(Capsule(style: .continuous))
                    .padding(DesignTokens.Spacing.xs)
            }
        }
    }

    private func validationContainsActivityDateInversion(id: UUID) -> Bool {
        guard let session else { return false }
        return session.validate().contains { error in
            if case let .activityDateInversion(errorId) = error { return errorId == id }
            return false
        }
    }

    private func addActivityDraft() {
        guard var s = session else { return }
        s.activityDrafts.append(.init(startDate: Date(), isNew: true))
        session = s
    }

    private func bindingForActivityDraft(at index: Int) -> Binding<PersonEditSession.ActivityDraft>? {
        guard let current = session, current.activityDrafts.indices.contains(index) else { return nil }
        return Binding<PersonEditSession.ActivityDraft>(
            get: {
                guard let s = session, s.activityDrafts.indices.contains(index) else {
                    return PersonEditSession.ActivityDraft(id: UUID(), startDate: Date(), isNew: false, isDeleted: true)
                }
                return s.activityDrafts[index]
            },
            set: { newValue in
                guard var s = session, s.activityDrafts.indices.contains(index) else { return }
                s.activityDrafts[index] = newValue
                session = s
            }
        )
    }

    // MARK: - Basic Info Section

    private func basicInfoSection(availableWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
            sectionHeader("Basic Information")

            if isEditing {
                VStack(spacing: DesignTokens.Spacing.l) {
                    HStack(spacing: DesignTokens.Spacing.l) {
                        editableTextField(
                            label: "First Name",
                            value: Binding(
                                get: { session?.firstName ?? person.firstName },
                                set: { session?.firstName = $0 }
                            ),
                            id: "firstName"
                        )
                        .focused($focusedField, equals: .firstName)
                        .id(Field.firstName)

                        editableTextField(
                            label: "Middle Name",
                            value: Binding(
                                get: { session?.middleName ?? (person.middleName ?? "") },
                                set: { session?.middleName = $0 }
                            ),
                            id: "middleName"
                        )
                        .focused($focusedField, equals: .middleName)
                        .id(Field.middleName)
                    }

                    HStack(spacing: DesignTokens.Spacing.l) {
                        lastNameField
                            .focused($focusedField, equals: .lastName)
                            .id(Field.lastName)

                        editableTextField(
                            label: "Preferred Name",
                            value: Binding(
                                get: { session?.preferredName ?? (person.preferredName ?? "") },
                                set: { session?.preferredName = $0 }
                            ),
                            id: "preferredName"
                        )
                        .focused($focusedField, equals: .preferredName)
                        .id(Field.preferredName)
                    }

                    editableTextField(
                        label: "Job Title",
                        value: Binding(
                            get: { session?.currentTitle ?? person.currentTitle },
                            set: { session?.currentTitle = $0 }
                        ),
                        id: "currentTitle"
                    )
                    .focused($focusedField, equals: .currentTitle)
                    .id(Field.currentTitle)
                }
            } else {
                infoCard {
                    VStack(spacing: DesignTokens.Spacing.l) {
                        HStack {
                            infoRow(label: "First Name", value: person.firstName)
                            Divider().frame(height: 40)
                            infoRow(label: "Middle Name", value: person.middleName ?? "—")
                        }

                        Divider()

                        HStack {
                            infoRow(label: "Last Name", value: person.lastName)
                            Divider().frame(height: 40)
                            infoRow(label: "Preferred", value: person.preferredName ?? "—")
                        }

                        if !person.currentTitle.isEmpty {
                            Divider()
                            infoRow(label: "Job Title", value: person.currentTitle)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Dates Section

    private func datesSection(availableWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
            sectionHeader("Important Dates")

            if isEditing {
                VStack(spacing: DesignTokens.Spacing.l) {
                    DatePicker(
                        "Onboard Date",
                        selection: Binding(
                            get: { session?.onboardDate ?? person.onboardDate },
                            set: { session?.onboardDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                    .accessibilityIdentifier("profile.field.onboardDate")
                    .focused($focusedField, equals: .onboardDate)
                    .id(Field.onboardDate)

                    HStack {
                        if let birthday = session?.birthday {
                            DatePicker(
                                "Birthday",
                                selection: Binding(get: { birthday }, set: { session?.birthday = $0 }),
                                displayedComponents: .date
                            )
                            .accessibilityIdentifier("profile.field.birthday")
                            .focused($focusedField, equals: .birthday)
                            .id(Field.birthday)
                        } else {
                            Text("Birthday")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("Not Set")
                                .foregroundColor(Color.secondary.opacity(DesignTokens.Opacity.secondaryTextMuted))
                        }

                        Button(session?.birthday == nil ? "Set" : "Clear") {
                            if session?.birthday == nil {
                                session?.birthday = Date()
                            } else {
                                session?.birthday = nil
                            }
                        }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("profile.field.birthday.toggle")
                    }
                }
                .padding(DesignTokens.Spacing.xl)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous))
            } else {
                infoCard {
                    VStack(spacing: DesignTokens.Spacing.l) {
                        infoRow(
                            label: "Onboard Date",
                            value: DateFormatter.localizedString(
                                from: person.onboardDate,
                                dateStyle: .medium,
                                timeStyle: .none
                            )
                        )

                        if let birthday = person.birthday {
                            Divider()
                            infoRow(
                                label: "Birthday",
                                value: DateFormatter.localizedString(
                                    from: birthday,
                                    dateStyle: .medium,
                                    timeStyle: .none
                                )
                            )
                        }
                    }
                }
            }
        }
    }

    private var lastNameField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("LAST NAME")
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)

            let binding = Binding(
                get: { session?.lastName ?? person.lastName },
                set: { session?.lastName = $0 }
            )

            let hasError = isEditing &&
                (session?.lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)

            TextField("Last Name", text: binding)
                .textFieldStyle(.roundedBorder)
                .accessibilityIdentifier("profile.field.lastName")
                .modifier(validationModifier(hasError))
        }
    }

    // MARK: - Interests Section

    private var interestsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader("Interests")
            if isEditing {
                VStack(spacing: DesignTokens.Spacing.m) {
                    if let drafts = session?.interestDrafts {
                        ForEach(Array(drafts.enumerated()), id: \.element.id) { idx, _ in
                            if let binding = bindingForInterestDraft(at: idx), !binding.wrappedValue.isDeleted {
                                interestEditRow(draft: binding)
                            }
                        }
                        Button(action: addInterestDraft) {
                            Label("Add Interest", systemImage: "plus")
                                .labelStyle(.titleAndIcon)
                        }
                        .accessibilityIdentifier("profile.interests.add")
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding(DesignTokens.Spacing.l)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous))
            } else {
                if person.interests.isEmpty {
                    EmptyStateComponent(configuration: .personInterestsEmpty())
                } else {
                    infoCard {
                        FlowLayout(spacing: DesignTokens.Spacing.s) {
                            ForEach(
                                person.interests
                                    .sorted { $0.name.lowercased() < $1.name.lowercased() }
                            ) { interest in
                                Text(interest.name)
                                    .font(.caption.weight(.medium))
                                    .lineLimit(1)
                                    .fixedSize()
                                    .padding(.horizontal, DesignTokens.Spacing.m)
                                    .padding(.vertical, DesignTokens.Spacing.xs + 2)
                                    .background(Color.accentColor.opacity(0.10))
                                    .clipShape(Capsule(style: .continuous))
                                    .overlay(
                                        Capsule(style: .continuous)
                                            .stroke(
                                                Color.accentColor.opacity(0.22),
                                                lineWidth: 0.75
                                            )
                                    )
                                    .accessibilityIdentifier("profile.interest.display.\(interest.id.uuidString)")
                            }
                        }
                    }
                }
            }
        }
    }

    private var relationshipsReadView: some View {
        if person.relationships.isEmpty {
            AnyView(EmptyStateComponent(configuration: .personRelationshipsEmpty()))
        } else {
            AnyView(infoCard {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
                    ForEach(person.orderedRelationships) { rel in
                        HStack(alignment: .firstTextBaseline, spacing: DesignTokens.Spacing.s) {
                            Text(rel.displayLabel)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, DesignTokens.Spacing.s)
                                .padding(.vertical, DesignTokens.Spacing.xs)
                                .background(.ultraThinMaterial)
                                .clipShape(Capsule(style: .continuous))
                                .overlay(
                                    Capsule(style: .continuous)
                                        .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
                                )
                            Text(rel.name)
                                .font(.body)
                            if let age = rel.age {
                                Text("• Age \(age)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()
                        }
                        .accessibilityIdentifier("profile.relationship.display.\(rel.id.uuidString)")
                        if rel != person.orderedRelationships.last { Divider() }
                    }
                }
            })
        }
    }

    // MARK: - Relationships (Edit Mode)

    private var relationshipDraftsEditor: some View {
        VStack(spacing: 16) {
            // Show existing drafts if there are any
            if let relationshipDrafts = session?.relationshipDrafts, !relationshipDrafts.isEmpty {
                ForEach(Array(relationshipDrafts.enumerated()), id: \.element.id) { idx, _ in
                    if let binding = bindingForRelationshipDraft(at: idx), !binding.wrappedValue.isDeleted {
                        relationshipEditRow(draft: binding)
                    }
                }
            }

            Button {
                addRelationshipDraft()
            } label: {
                Label("Add Relationship", systemImage: "plus")
                    .labelStyle(.titleAndIcon)
            }
            .accessibilityIdentifier("profile.section.relationships")
            .buttonStyle(.borderedProminent)
        }
        .padding(DesignTokens.Spacing.l)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous))
    }

    private func relationshipEditRow(draft: Binding<PersonEditSession.RelationshipDraft>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Picker("Type", selection: draft.type) {
                        ForEach(RelationshipType.allCases, id: \.self) { t in
                            Text(t.displayName).tag(t)
                        }
                    }
                    .pickerStyle(.menu)
                    .accessibilityIdentifier("profile.relationship.type.\(draft.wrappedValue.id.uuidString)")

                    let isNameEmpty = draft.wrappedValue.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    let hasError = isNameEmpty &&
                        (submitAttempted || touchedRelationshipDrafts.contains(draft.wrappedValue.id))
                    TextField("Name", text: draft.name)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityIdentifier("profile.relationship.name.\(draft.wrappedValue.id.uuidString)")
                        .modifier(validationModifier(hasError))
                        .onSubmit { touchedRelationshipDrafts.insert(draft.wrappedValue.id) }

                    if draft.wrappedValue.type == .other {
                        TextField("Custom Label", text: draft.customLabel)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityIdentifier(
                                "profile.relationship.customLabel.\(draft.wrappedValue.id.uuidString)"
                            )
                    }

                    // Dates (Birthday / Anniversary)
                    disclosureDateEditors(draft: draft)
                }

                Button(role: .destructive) {
                    draft.wrappedValue.isDeleted = true
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("profile.relationship.delete.\(draft.wrappedValue.id.uuidString)")
            }
        }
        .padding(DesignTokens.Spacing.m)
        .cardMaterial()
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
    }

    private func disclosureDateEditors(draft: Binding<PersonEditSession.RelationshipDraft>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // Birthday editor
            if let birthday = draft.birthday.wrappedValue {
                DatePicker(
                    "Birthday",
                    selection: Binding(get: { birthday }, set: { draft.birthday.wrappedValue = $0 }),
                    displayedComponents: .date
                )
                .accessibilityIdentifier("profile.relationship.birthday.\(draft.wrappedValue.id.uuidString)")
                Button("Clear Birthday") { draft.birthday.wrappedValue = nil }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("profile.relationship.birthday.clear.\(draft.wrappedValue.id.uuidString)")
            } else {
                Button("Set Birthday") { draft.birthday.wrappedValue = Date() }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("profile.relationship.birthday.set.\(draft.wrappedValue.id.uuidString)")
            }

            // Anniversary only if supported
            if draft.type.wrappedValue.supportsAnniversary {
                if let anniversary = draft.anniversary.wrappedValue {
                    DatePicker(
                        "Anniversary",
                        selection: Binding(get: { anniversary }, set: { draft.anniversary.wrappedValue = $0 }),
                        displayedComponents: .date
                    )
                    .accessibilityIdentifier("profile.relationship.anniversary.\(draft.wrappedValue.id.uuidString)")
                    Button("Clear Anniversary") { draft.anniversary.wrappedValue = nil }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier(
                            "profile.relationship.anniversary.clear.\(draft.wrappedValue.id.uuidString)"
                        )
                } else {
                    Button("Set Anniversary") { draft.anniversary.wrappedValue = Date() }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier(
                            "profile.relationship.anniversary.set.\(draft.wrappedValue.id.uuidString)"
                        )
                }
            }
        }
        .font(.caption)
    }

    // MARK: - Interest Editing Row

    private func employmentCompanyEditRow(
        draft: Binding<PersonEditSession.EmploymentCompanyDraft>,
        index: Int
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    let hasError = draft.wrappedValue.companyName.trimmingCharacters(in: .whitespacesAndNewlines)
                        .isEmpty
                    TextField("Company Name", text: draft.companyName)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityIdentifier("profile.employment.company.name.\(draft.wrappedValue.id.uuidString)")
                        .modifier(validationModifier(hasError))
                    HStack(spacing: 12) {
                        DatePicker(
                            "Start",
                            selection: draft.startDate,
                            displayedComponents: .date
                        )
                        .labelsHidden()
                        .accessibilityIdentifier("profile.employment.company.start.\(draft.wrappedValue.id.uuidString)")
                        if let end = draft.endDate.wrappedValue {
                            DatePicker(
                                "End",
                                selection: Binding(get: { end }, set: { draft.endDate.wrappedValue = $0 }),
                                displayedComponents: .date
                            )
                            .labelsHidden()
                            .accessibilityIdentifier(
                                "profile.employment.company.end.\(draft.wrappedValue.id.uuidString)"
                            )
                            Button("Clear") { draft.endDate.wrappedValue = nil }
                                .buttonStyle(.bordered)
                                .accessibilityIdentifier(
                                    "profile.employment.company.end.clear.\(draft.wrappedValue.id.uuidString)"
                                )
                        } else {
                            Button("Set End") { draft.endDate.wrappedValue = Date() }
                                .buttonStyle(.bordered)
                                .accessibilityIdentifier(
                                    "profile.employment.company.end.set.\(draft.wrappedValue.id.uuidString)"
                                )
                        }
                        Toggle("Current", isOn: Binding(
                            get: { draft.isCurrent.wrappedValue },
                            set: { newValue in
                                draft.isCurrent.wrappedValue = newValue
                                if newValue {
                                    guard var s = session else { return }
                                    for i in s.employmentDrafts.indices
                                        where s.employmentDrafts[i].id != draft.wrappedValue.id
                                    {
                                        s.employmentDrafts[i].isCurrent = false
                                    }
                                    session = s
                                }
                            }
                        ))
                        .toggleStyle(.switch)
                        .accessibilityIdentifier(
                            "profile.employment.company.current.\(draft.wrappedValue.id.uuidString)"
                        )
                    }
                }
                Button(role: .destructive) { draft.wrappedValue.isDeleted = true } label: { Image(systemName: "trash") }
                    .buttonStyle(.borderless)
                    .accessibilityIdentifier("profile.employment.company.delete.\(draft.wrappedValue.id.uuidString)")
            }
            // Roles
            VStack(alignment: .leading, spacing: 8) {
                Text("Roles").font(.caption.weight(.semibold)).foregroundColor(.secondary)
                if draft.roles.wrappedValue.filter({ !$0.isDeleted }).isEmpty {
                    Text("No roles added")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .accessibilityIdentifier(
                            "profile.employment.company.roles.empty.\(draft.wrappedValue.id.uuidString)"
                        )
                } else {
                    ForEach(Array(draft.roles.wrappedValue.enumerated()), id: \.element.id) { rIndex, role in
                        if !role.isDeleted, let roleBinding = bindingForEmploymentRoleDraft(
                            companyIndex: index,
                            roleIndex: rIndex
                        ) {
                            employmentRoleEditRow(role: roleBinding, companyId: draft.wrappedValue.id)
                        }
                    }
                }
                Button(action: { addEmploymentRoleDraft(companyIndex: index) }) {
                    Label("Add Role", systemImage: "plus")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("profile.employment.role.add.\(draft.wrappedValue.id.uuidString)")
            }
        }
        .padding(DesignTokens.Spacing.m)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
        .accessibilityIdentifier("profile.employment.company.container.\(draft.wrappedValue.id.uuidString)")
    }

    private func employmentRoleEditRow(
        role: Binding<PersonEditSession.EmploymentRoleDraft>,
        companyId: UUID
    ) -> some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                let hasError = role.wrappedValue.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                TextField("Role Title", text: role.title)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier(
                        "profile.employment.role.title.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)"
                    )
                    .modifier(validationModifier(hasError))
                HStack(spacing: 12) {
                    DatePicker("Start", selection: role.startDate, displayedComponents: .date)
                        .labelsHidden()
                        .accessibilityIdentifier(
                            "profile.employment.role.start.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)"
                        )
                    if let end = role.endDate.wrappedValue {
                        DatePicker(
                            "End",
                            selection: Binding(get: { end }, set: { role.endDate.wrappedValue = $0 }),
                            displayedComponents: .date
                        )
                        .labelsHidden()
                        .accessibilityIdentifier(
                            "profile.employment.role.end.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)"
                        )
                        Button("Clear") { role.endDate.wrappedValue = nil }
                            .buttonStyle(.bordered)
                            .accessibilityIdentifier(
                                "profile.employment.role.end.clear.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)"
                            )
                    } else {
                        Button("Set End") { role.endDate.wrappedValue = Date() }
                            .buttonStyle(.bordered)
                            .accessibilityIdentifier(
                                "profile.employment.role.end.set.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)"
                            )
                    }
                }
            }
            Button(role: .destructive) { role.wrappedValue.isDeleted = true } label: { Image(systemName: "trash") }
                .buttonStyle(.borderless)
                .accessibilityIdentifier(
                    "profile.employment.role.delete.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)"
                )
        }
        .padding(DesignTokens.Spacing.s)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard, style: .continuous)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
        .accessibilityIdentifier(
            "profile.employment.role.container.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)"
        )
    }

    private func dateRangeString(start: Date, end: Date?, openEndedLabel: String? = "Present") -> String {
        let cal = Calendar.current
        func hasTime(_ date: Date) -> Bool {
            let comps = cal.dateComponents([.hour, .minute, .second], from: date)
            return (comps.hour ?? 0) != 0 || (comps.minute ?? 0) != 0 || (comps.second ?? 0) != 0
        }
        let includeTime = hasTime(start) || (end.map { hasTime($0) } ?? false)
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        if includeTime { formatter.timeStyle = .short } else { formatter.timeStyle = .none }
        let startString = formatter.string(from: start)
        if let end { return "\(startString) – \(formatter.string(from: end))" }
        if let openEndedLabel { return "\(startString) – \(openEndedLabel)" }
        return startString
    }

    @ViewBuilder
    private var employmentReadView: some View {
        if person.employmentHistory.isEmpty {
            EmptyStateComponent(configuration: .personEmploymentEmpty())
        } else {
            infoCard {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(person.orderedEmploymentHistory) { company in
                        employmentCompanyReadRow(company)
                        if company != person.orderedEmploymentHistory.last { Divider() }
                    }
                }
            }
        }
    }

    private func employmentCompanyReadRow(_ company: EmploymentCompany) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(company.companyName)
                            .font(.headline.weight(.semibold))
                        if company.isCurrent {
                            Text("CURRENT")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.accentColor))
                        }
                    }
                    Text(dateRangeString(start: company.startDate, end: company.endDate))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                companyTenureView(company)
            }

            // Roles
            if !company.roles.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(company.roles.sorted { $0.startDate > $1.startDate }) { role in
                        HStack(alignment: .firstTextBaseline, spacing: DesignTokens.Spacing.s) {
                            Text(role.title)
                                .font(.body)
                            Spacer()
                            Text(dateRangeString(start: role.startDate, end: role.endDate))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .accessibilityIdentifier(
                            "profile.employment.role.display.\(company.id.uuidString).\(role.id.uuidString)"
                        )
                    }
                }
                .padding(.leading, 8)
            }
        }
        .accessibilityIdentifier("profile.employment.company.display.\(company.id.uuidString)")
    }

    private var employmentDraftsEditor: some View {
        VStack(spacing: 16) {
            if let drafts = session?.employmentDrafts {
                ForEach(Array(drafts.enumerated()), id: \.element.id) { idx, _ in
                    if let binding = bindingForEmploymentCompanyDraft(at: idx), !binding.wrappedValue.isDeleted {
                        employmentCompanyEditRow(draft: binding, index: idx)
                    }
                }
                Button(action: addEmploymentCompanyDraft) {
                    Label("Add Company", systemImage: "plus")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("profile.employment.add")
            }
        }
        .padding(DesignTokens.Spacing.l)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous))
        .accessibilityIdentifier("profile.employment.editor")
    }

    private func interestEditRow(draft: Binding<PersonEditSession.InterestDraft>) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                let hasError = draft.wrappedValue.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                TextField("Interest Name", text: draft.name)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("profile.interest.name.\(draft.wrappedValue.id.uuidString)")
                    .modifier(validationModifier(hasError))
                TextField("Detail (optional)", text: draft.detail)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("profile.interest.detail.\(draft.wrappedValue.id.uuidString)")
            }
            Button(role: .destructive) {
                draft.wrappedValue.isDeleted = true
            } label: {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .accessibilityIdentifier("profile.interest.delete.\(draft.wrappedValue.id.uuidString)")
        }
        .padding(DesignTokens.Spacing.s)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.standard, style: .continuous)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
    }

    private func addInterestDraft() {
        guard var s = session else { return }
        s.interestDrafts.append(.init(name: "", isNew: true))
        session = s
    }

    private func addEmploymentCompanyDraft() {
        guard var s = session else { return }
        let newCompany = PersonEditSession.EmploymentCompanyDraft(
            companyName: "",
            startDate: Date(),
            isCurrent: s.employmentDrafts.contains { $0.isCurrent } ? false : true,
            isNew: true
        )
        s.employmentDrafts.append(newCompany)
        session = s
    }

    private func addEmploymentRoleDraft(companyIndex: Int) {
        guard var s = session, s.employmentDrafts.indices.contains(companyIndex) else { return }
        let newRole = PersonEditSession.EmploymentRoleDraft(title: "", startDate: Date(), isNew: true)
        s.employmentDrafts[companyIndex].roles.append(newRole)
        session = s
    }

    private func addRelationshipDraft() {
        guard var s = session else { return }
        s.relationshipDrafts.append(.init(type: .spouse, name: "", isNew: true))
        session = s
    }

    private func bindingForInterestDraft(at index: Int) -> Binding<PersonEditSession.InterestDraft>? {
        guard let current = session, current.interestDrafts.indices.contains(index) else { return nil }
        return Binding<PersonEditSession.InterestDraft>(
            get: {
                guard let s = session, s.interestDrafts.indices.contains(index) else {
                    return PersonEditSession.InterestDraft(
                        id: UUID(),
                        name: "",
                        detail: "",
                        isNew: false,
                        isDeleted: true
                    )
                }
                return s.interestDrafts[index]
            },
            set: { newValue in
                guard var s = session, s.interestDrafts.indices.contains(index) else { return }
                s.interestDrafts[index] = newValue
                session = s
            }
        )
    }

    private func bindingForEmploymentCompanyDraft(at index: Int) -> Binding<PersonEditSession.EmploymentCompanyDraft>? {
        guard let current = session, current.employmentDrafts.indices.contains(index) else { return nil }
        return Binding<PersonEditSession.EmploymentCompanyDraft>(
            get: {
                guard let s = session, s.employmentDrafts.indices.contains(index) else {
                    return PersonEditSession.EmploymentCompanyDraft(
                        id: UUID(),
                        companyName: "",
                        startDate: Date(),
                        isCurrent: false,
                        roles: [],
                        isNew: false,
                        isDeleted: true
                    )
                }
                return s.employmentDrafts[index]
            },
            set: { newValue in
                guard var s = session, s.employmentDrafts.indices.contains(index) else { return }
                s.employmentDrafts[index] = newValue
                session = s
            }
        )
    }

    private func bindingForEmploymentRoleDraft(
        companyIndex: Int,
        roleIndex: Int
    ) -> Binding<PersonEditSession.EmploymentRoleDraft>? {
        guard
            let current = session,
            current.employmentDrafts.indices.contains(companyIndex),
            current.employmentDrafts[companyIndex].roles.indices.contains(roleIndex) else { return nil }
        return Binding<PersonEditSession.EmploymentRoleDraft>(
            get: {
                guard
                    let s = session,
                    s.employmentDrafts.indices.contains(companyIndex),
                    s.employmentDrafts[companyIndex].roles.indices.contains(roleIndex) else
                {
                    return PersonEditSession.EmploymentRoleDraft(
                        id: UUID(),
                        title: "",
                        startDate: Date(),
                        endDate: nil,
                        isNew: false,
                        isDeleted: true
                    )
                }
                return s.employmentDrafts[companyIndex].roles[roleIndex]
            },
            set: { newValue in
                guard
                    var s = session,
                    s.employmentDrafts.indices.contains(companyIndex),
                    s.employmentDrafts[companyIndex].roles.indices.contains(roleIndex) else { return }
                s.employmentDrafts[companyIndex].roles[roleIndex] = newValue
                session = s
            }
        )
    }

    private func bindingForRelationshipDraft(at index: Int) -> Binding<PersonEditSession.RelationshipDraft>? {
        guard let current = session, current.relationshipDrafts.indices.contains(index) else { return nil }
        return Binding<PersonEditSession.RelationshipDraft>(
            get: {
                guard let s = session, s.relationshipDrafts.indices.contains(index) else {
                    return PersonEditSession.RelationshipDraft(
                        id: UUID(),
                        type: .spouse,
                        name: "",
                        customLabel: "",
                        birthday: nil,
                        anniversary: nil,
                        isNew: false,
                        isDeleted: true
                    )
                }
                return s.relationshipDrafts[index]
            },
            set: { newValue in
                guard var s = session, s.relationshipDrafts.indices.contains(index) else { return }
                s.relationshipDrafts[index] = newValue
                session = s
            }
        )
    }

    // MARK: - Helpers

    private func editableTextField(label: String, value: Binding<String>, id: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label.uppercased())
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
            TextField(label, text: value)
                .textFieldStyle(.roundedBorder)
                .accessibilityIdentifier("profile.field.\(id)")
        }
    }

    private func validationModifier(_ hasError: Bool) -> some ViewModifier {
        ValidationModifier(hasError: hasError)
    }

    private struct ValidationModifier: ViewModifier {
        let hasError: Bool

        func body(content: Content) -> some View {
            if hasError {
                content.modifier(ValidationErrorModifier())
            } else {
                content
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(scaledFont(.subheadline, weight: .semibold))
                .foregroundColor(.primary)
                .kerning(0.5)
            Rectangle()
                .fill(Color.primary.opacity(DesignTokens.Opacity.divider))
                .frame(height: 1)
        }
    }

    private func infoCard(@ViewBuilder content: () -> some View) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DesignTokens.Spacing.xxl)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(DesignTokens.Opacity.glassStroke),
                                Color.white.opacity(DesignTokens.Opacity.gradientHighlightBottom),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.5
                    )
            )
            .cardShadow()
    }

    private func infoRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label.uppercased())
                .font(scaledCaptionFont(weight: .medium))
                .foregroundColor(.secondary)
            Text(value)
                .font(scaledBodyFont())
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @Environment(\.profileImageSelector) private var profileImageSelector

    private func profileImageView(size: CGFloat) -> some View {
        VStack(spacing: 0) {
            let displayData: Data? = {
                if let session, isEditing { return session.profileImageData }
                return person.profileImageData
            }()
            let platformImage = displayData.flatMap { ImageProcessing.imageFromData($0) }
            Group {
                if let img = platformImage {
                    #if os(iOS)
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                    #else
                        Image(nsImage: img)
                            .resizable()
                            .scaledToFill()
                    #endif
                } else if let existing = person.profileImage { // fallback legacy path
                    existing
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.profile, style: .continuous)
                            .fill(.ultraThinMaterial)
                        Image(systemName: "person.fill")
                            .font(DesignTokens.Typography.scaledSystem(
                                size: size * 0.4,
                                weight: .regular,
                                dynamicTypeSize: dynamicTypeSize
                            ))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.profile, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.profile, style: .continuous)
                    .stroke(
                        DesignTokens.Gradients.profileHero,
                        lineWidth: 2
                    )
            )
            .overlay(alignment: .bottomTrailing) {
                if isEditing {
                    HStack(spacing: 8) {
                        Button {
                            Task { await selectProfileImage() }
                        } label: {
                            Image(systemName: "pencil")
                                .font(.caption.weight(.bold))
                                .padding(6)
                                .background(.ultraThinMaterial)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("profile.image.edit.button")
                        if (session?.profileImageData ?? person.profileImageData) != nil {
                            Button(role: .destructive) {
                                session?.profileImageData = nil
                            } label: {
                                Image(systemName: "trash")
                                    .font(.caption.weight(.bold))
                                    .padding(6)
                                    .background(.ultraThinMaterial)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("profile.image.remove.button")
                        }
                    }
                    .padding(6)
                }
            }
        }
    }

    private func selectProfileImage() async {
        guard isEditing else { return }
        do {
            if let data = try await profileImageSelector.selectImage() {
                if session == nil { session = PersonEditSession(person: person) }
                session?.profileImageData = data
            }
        } catch {
            // Silently ignore for now; future enhancement: surface error toast
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if isEditing {
            ToolbarItem(placement: .cancellationAction) {
                cancelButton
            }
            ToolbarItem(placement: .confirmationAction) {
                saveButton
            }
        } else {
            ToolbarItemGroup(placement: .primaryAction) {
                shareButton
                editButton
            }
        }
    }

    private var editButton: some View {
        Button(action: beginEditing) {
            Image(systemName: "pencil")
                .frame(width: 16, height: 16)
        }
        .accessibilityLabel("Edit")
        .accessibilityIdentifier("profile.edit.button")
    }

    private var cancelButton: some View {
        Button(action: { cancelEdits(discardConfirmed: false) }) {
            Image(systemName: "xmark")
                .frame(width: 16, height: 16)
        }
        .accessibilityLabel("Cancel")
        .accessibilityIdentifier("profile.edit.cancel")
    }

    private var saveButton: some View {
        Button(action: performSave) {
            if isSaving {
                ProgressView()
                    .frame(width: 16, height: 16)
            } else {
                Image(systemName: "checkmark")
                    .frame(width: 16, height: 16)
            }
        }
        .disabled(!canSave)
        .accessibilityLabel("Save")
        .accessibilityIdentifier("profile.edit.save")
    }

    private var shareButton: some View {
        Button(action: shareProfile) {
            Image(systemName: "square.and.arrow.up")
                .frame(width: 16, height: 16)
        }
        .accessibilityLabel("Share Profile")
        .accessibilityIdentifier("profile.share.button")
    }

    // MARK: - Validation & Save Logic

    private var canSave: Bool {
        guard let session else { return false }
        return session.isDirty(comparedTo: person) && !session.hasBlockingErrors() && !isSaving
    }

    // MARK: - Editing Actions

    private func beginEditing() {
        session = PersonEditSession(person: person)
        isEditing = true
        submitAttempted = false
        touchedRelationshipDrafts = []
        // Notify menubar that editing started
        NotificationCenter.default.post(name: NSNotification.Name("ProfileEditingStarted"), object: nil)
        #if os(iOS)
            UIAccessibility.post(notification: .announcement, argument: "Editing profile")
        #endif
    }

    private func cancelEdits(discardConfirmed: Bool) {
        if discardConfirmed || !(session?.isDirty(comparedTo: person) ?? false) {
            session = nil
            isEditing = false
            submitAttempted = false
            touchedRelationshipDrafts = []
            previousValidationErrorCount = 0
            // Notify menubar that editing finished
            NotificationCenter.default.post(name: NSNotification.Name("ProfileEditingFinished"), object: nil)
            withAnimation { isEditing = false }
        } else {
            showDiscardDialog = true
        }
    }

    // MARK: - Accessibility Helpers

    private func announceValidationErrorsIfNeeded() {
        guard isEditing, let session, submitAttempted else { return }
        let currentErrorCount = session.blockingErrors().count

        if currentErrorCount > previousValidationErrorCount {
            // New errors appeared
            let newErrorCount = currentErrorCount - previousValidationErrorCount
            #if os(iOS)
                let announcement = newErrorCount == 1
                    ? "Validation error found"
                    : "\(newErrorCount) validation errors found"
                UIAccessibility.post(notification: .announcement, argument: announcement)
            #endif
        } else if currentErrorCount < previousValidationErrorCount {
            // Errors were resolved
            let resolvedCount = previousValidationErrorCount - currentErrorCount
            #if os(iOS)
                let announcement = resolvedCount == 1
                    ? "Validation error resolved"
                    : "\(resolvedCount) validation errors resolved"
                UIAccessibility.post(notification: .announcement, argument: announcement)
            #endif
        }

        previousValidationErrorCount = currentErrorCount
    }

    // MARK: - Quick Actions

    private func shareProfile() {
        showingShareExport = true
    }

    private func performSave() {
        guard let session else { return }
        guard session.isDirty(comparedTo: person) else {
            self.session = nil
            if reduceMotion {
                isEditing = false
            } else {
                withAnimation { isEditing = false }
            }
            submitAttempted = false
            touchedRelationshipDrafts = []
            previousValidationErrorCount = 0
            // Notify menubar that editing finished
            NotificationCenter.default.post(name: NSNotification.Name("ProfileEditingFinished"), object: nil)
            return
        }
        if session.hasBlockingErrors() {
            submitAttempted = true
            return
        }
        isSaving = true
        let draft = session
        Task { @MainActor in
            do {
                try await personService.updatePerson(from: draft)
                self.session = nil
                if reduceMotion {
                    isEditing = false
                } else {
                    withAnimation { isEditing = false }
                }
                submitAttempted = false
                touchedRelationshipDrafts = []
                previousValidationErrorCount = 0
                // Notify menubar that editing finished
                NotificationCenter.default.post(name: NSNotification.Name("ProfileEditingFinished"), object: nil)
            } catch {
                showSaveErrorAlert = true
                submitAttempted = true
            }
            isSaving = false
        }
    }
}

// MARK: - Preview

#Preview {
    let schema = Schema([
        Person.self,
        Team.self,
        AppSettings.self,
        Relationship.self,
        Interest.self,
        EmploymentCompany.self,
        EmploymentRole.self,
        Activity.self,
        TeamMembership.self
    ])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    if let container = try? ModelContainer(for: schema, configurations: [configuration]) {
        let samplePerson = Person(
            firstName: "Jane",
            lastName: "Smith",
            currentTitle: "Product Manager",
            onboardDate: Date().addingTimeInterval(-86400 * 400),
            onboardTitle: "Product Manager"
        )
        let sampleActivity = Activity(
            startDate: Date().addingTimeInterval(-86400 * 5),
            endDate: nil,
            notes: "Met with stakeholder about Q4 roadmap",
            person: samplePerson
        )
        let _ = samplePerson.activities.append(sampleActivity)
        let persistence = SwiftDataPersistenceService(container: container)
        PersonProfileView(person: samplePerson)
            .environment(PersonService(persistenceService: persistence))
            .environment(TeamService(container: container))
            .environment(SettingsService(persistenceService: persistence))
    } else {
        Text("Preview unavailable")
    }
}
