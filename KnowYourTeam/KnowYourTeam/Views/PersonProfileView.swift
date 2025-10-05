// NOTE 2025-10-03 (W): Employment tab & UI integration complete (see AGENTS.md Implementation Note W).
import SwiftUI
import KnowYourCore
import SwiftData

/// Enhanced profile view with improved visual hierarchy and additional functionality.
/// Features dynamic hero section, tabbed navigation, and enhanced visual design.
struct PersonProfileView: View {
    let person: Person
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    // MARK: - Dynamic Type Helpers
    private func scaledFont(_ style: Font.TextStyle, weight: Font.Weight? = nil) -> Font {
        let baseFont = Font.system(style, design: .default)
        return weight.map { baseFont.weight($0) } ?? baseFont
    }
    
    private func scaledTitleFont(weight: Font.Weight = .semibold) -> Font {
        scaledFont(.title2, weight: weight)
    }
    
    private func scaledBodyFont(weight: Font.Weight = .regular) -> Font {
        scaledFont(.body, weight: weight)
    }
    
    private func scaledCaptionFont(weight: Font.Weight = .regular) -> Font {
        scaledFont(.caption, weight: weight)
    }
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var communicationService: CommunicationService
    
    // Editing State
    @State private var isEditing = false
    @State private var session: PersonEditSession? = nil
    @State private var showDiscardDialog = false
    @State private var showSaveErrorAlert = false
    @State private var isSaving = false
    @State private var previousValidationErrorCount = 0
    
    // Tab Navigation
    @State private var selectedTab: ProfileTab = .overview
    
    // Focus / scrolling
    @FocusState private var focusedField: Field?
    @Namespace private var scrollSpace
    
    private enum Field: Hashable {
        case firstName, middleName, lastName, preferredName, currentTitle
        case onboardDate, birthday
    }
    
    private enum ProfileTab: String, CaseIterable {
        case overview = "Overview"
        case relationships = "Relationships"
        case employment = "Employment"
        case activity = "Activity"
    }
    
    // MARK: - Accessibility-Aware Materials
    private var accessibleUltraThinMaterial: AnyShapeStyle {
        if reduceTransparency {
            #if os(iOS)
            return AnyShapeStyle(Color(.systemBackground))
            #else
            return AnyShapeStyle(Color(NSColor.controlBackgroundColor))
            #endif
        } else {
            return AnyShapeStyle(.ultraThinMaterial)
        }
    }
    
    private var accessibleRegularMaterial: AnyShapeStyle {
        if reduceTransparency {
            #if os(iOS)
            return AnyShapeStyle(Color(.secondarySystemBackground))
            #else
            return AnyShapeStyle(Color(NSColor.controlColor))
            #endif
        } else {
            return AnyShapeStyle(.regularMaterial)
        }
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
                
                if shouldUseTwoColumnLayout(size: geometry.size) {
                    twoColumnLayout(availableWidth: geometry.size.width)
                } else {
                    singleColumnLayout(availableWidth: geometry.size.width)
                }
            }
        }
        .onChange(of: session) { oldValue, newValue in
            announceValidationErrorsIfNeeded()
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
                    onDiscard: { cancelEdits(discardConfirmed: true) },
                    onCancel: { showDiscardDialog = false }
                )
                .presentationDetents([.medium])
            }
        }
        .overlay(alignment: .topTrailing) { toolbarButtonCluster }
        #if os(macOS)
        .frame(minWidth: max(400, PersonEditLayout.detailMinWidth), minHeight: max(300, PersonEditLayout.detailMinHeight))
        #endif
    }
    
    // MARK: - Layout Detection
    private func shouldUseTwoColumnLayout(size: CGSize) -> Bool {
        #if os(macOS)
        return size.width > 1000
        #else
        return UIDevice.current.userInterfaceIdiom == .pad && size.width > 800
        #endif
    }
    
    // MARK: - Two Column Layout (macOS & iPad)
    private func twoColumnLayout(availableWidth: CGFloat) -> some View {
        let sidebarWidth = max(PersonEditLayout.sidebarMinWidth, min(400, availableWidth * 0.35))
        
        return HStack(spacing: 0) {
            // Sidebar Column
            sidebarColumn
                .frame(width: sidebarWidth)
                .background(
                    Rectangle()
                        .fill(accessibleUltraThinMaterial)
                        .overlay(
                            Rectangle()
                                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
                        )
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
        VStack(spacing: 0) {
            // Profile Header
            VStack(spacing: 24) {
                profileImageView(size: 120)
                    .accessibilityIdentifier("profile.image.display")
                    .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
                
                 VStack(spacing: 8) {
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
                
                    // Inline Team List + Quick Stats (tenure)
                    VStack(spacing: 8) {
                        if !teamService.teams(for: person.id).isEmpty {
                            let teams = teamService.teams(for: person.id)
                            let teamNames = teams.map { $0.name }.sorted { $0.lowercased() < $1.lowercased() }
                            Text(teamNames.joined(separator: ", "))
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .accessibilityIdentifier("profile.header.teams")
                        }
                        HStack(spacing: 32) {
                            tenureStat
                        }
                    }
                    .padding(.top, 8)
            }
            .padding(.horizontal, 24)
            .padding(.top, 40)
            .padding(.bottom, 32)
            
            Divider()
            
            // Quick Actions
            VStack(spacing: 16) {
                quickActionRow(icon: "phone.fill", title: "Call", action: makePhoneCall)
                quickActionRow(icon: "message.fill", title: "Message", action: composeMessage)
                quickActionRow(icon: "envelope", title: "Send Email", action: composeEmail)
                quickActionRow(icon: "calendar.badge.plus", title: "Schedule Meeting", action: scheduleMeeting)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
            
Spacer()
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
    
    // MARK: - Quick Action Row
    private func quickActionRow(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                    .frame(width: 24)
                
                Text(title)
                    .font(.body)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(.regularMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - macOS Background
    private var macOSBackground: some View {
        Rectangle()
            .fill(.regularMaterial)
            .ignoresSafeArea()
    }
    
    // MARK: - Enhanced Hero Section
    private func enhancedHeroSection(availableWidth: CGFloat) -> some View {
        let imageSize: CGFloat = {
            #if os(iOS)
            return 120
            #else
            return 160
            #endif
        }()
        
        return VStack(spacing: 0) {
            ZStack(alignment: .top) {
                // Dynamic background with gradient overlay
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.12),
                                Color.white.opacity(0.04),
                                Color.black.opacity(0.08)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                
                VStack(spacing: 20) {
                    HStack(alignment: .top, spacing: 24) {
                        // Profile Image
                        profileImageView(size: imageSize)
                            .accessibilityIdentifier("profile.image.display")
                            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
                        
                        // Name & Info
                         VStack(alignment: .leading, spacing: 8) {
                             Text(person.fullName)
                                 .font(scaledTitleFont())
                                 .foregroundColor(.primary)
                                 .accessibilityIdentifier("profile.hero.name")
                             
                             if !person.currentTitle.isEmpty {
                                 Text(person.currentTitle)
                                     .font(scaledBodyFont())
                                     .foregroundColor(.secondary)
                             }
                            
                            // Quick Stats & Teams
let teams = teamService.teams(for: person.id)
let teamNames = teams.map { $0.name }.sorted { $0.lowercased() < $1.lowercased() }
HStack(alignment: .top, spacing: 16) {
    tenureStat
    if !teamNames.isEmpty {
        HStack(spacing: 8) {
            ForEach(teamNames, id: \.self) { name in
                Text(name)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                                    .background(
                                        Capsule(style: .continuous)
                                            .fill(.regularMaterial)
                                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
                    )
            }
        }
        .accessibilityIdentifier("profile.header.teams")
    }
}
.padding(.top, 8)
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 32)
                    .padding(.top, 56)
                    .padding(.bottom, 24)
                }
            }
            .frame(height: max(200, imageSize + 120))
        }
    }
    
    private func statItem(count: Int, label: String) -> some View {
        VStack(spacing: 4) {
            Text(label.uppercased())
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
            Text("\(count)")
                .font(.system(.title3, design: .default, weight: .semibold))
                .foregroundColor(.primary)
        }
    }
    
    private var tenureStat: some View {
        let now = Date()
        let result: TenureDisplay = {
            if isEditing {
                return TenureFormatter.topLevelTenure(for: person, session: session, now: now)
            } else {
                return TenureFormatter.topLevelTenure(for: person, now: now)
            }
        }()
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
    
        struct TenureFormatter {
            static func topLevelTenure(for person: Person, now: Date) -> TenureDisplay {
                // Selection order simplified (Implementation Note AE): current company start -> onboardDate -> now safeguard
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
                let lt1 = years == 0 && months == 0 && start <= end // Treat same-day start as <1 month (future fallback or first day)
                return TenureDisplay(years: years, months: months, isLessThanOneMonth: lt1)
            }
        }
    
    // MARK: - Tab Navigation Bar
    private var tabNavigationBar: some View {
        HStack(spacing: 0) {
            ForEach(ProfileTab.allCases, id: \.self) { tab in
                Button(action: { selectedTab = tab }) {
                    VStack(spacing: 8) {
                        Text(tab.rawValue)
                            .font(scaledFont(.subheadline, weight: .medium))
                            .foregroundColor(selectedTab == tab ? .primary : .secondary)
                        
                        Rectangle()
                            .fill(selectedTab == tab ? Color.primary : Color.clear)
                            .frame(height: 2)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("profile.tab.\(tab.rawValue.lowercased())")
            }
        }
        .padding(.horizontal, 32)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(
                    Rectangle()
                        .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
                )
        )
    }
    
    // MARK: - Tab Content
    private func tabContentView(availableWidth: CGFloat) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                switch selectedTab {
                case .overview:
                    overviewTabContent(availableWidth: availableWidth)
                case .relationships:
                    relationshipsTabContent(availableWidth: availableWidth)
                case .employment:
                    employmentTabContent(availableWidth: availableWidth)
                case .activity:
                    activityTabContent(availableWidth: availableWidth)
                }
                
                Spacer(minLength: 100)
            }
            .padding(.horizontal, 32)
            .padding(.top, 32)
            .padding(.bottom, 48)
        }
    }
    
    // MARK: - Overview Tab
    private func overviewTabContent(availableWidth: CGFloat) -> some View {
        VStack(spacing: 32) {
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
            if isEditing, let session {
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
        .accessibilityIdentifier("profile.section.relationships")
    }
    
    // MARK: - Employment Tab
    private func employmentTabContent(availableWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 32) {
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
    
      // MARK: - Activity Tab
      private func activityTabContent(availableWidth: CGFloat) -> some View {
          VStack(alignment: .leading, spacing: 24) {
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
          .accessibilityIdentifier("profile.section.activity")
      }

     // MARK: - Activity (Read Mode)
     private var activityReadView: some View {
         Group {
             if person.activities.isEmpty {
                 emptyStateView(
                     icon: "clock.badge.questionmark",
                     title: "No Activity",
                     message: "Add activities to build a timeline of key interactions."
                 )
                 .accessibilityIdentifier("profile.activity.empty")
             } else {
                 infoCard {
                     VStack(alignment: .leading, spacing: 16) {
                        let activities = person.activities.sorted { $0.startDate > $1.startDate }
                        ForEach(activities) { act in
                            activityDisplayRow(act)
                            if act != activities.last { Divider() }
                        }
                    }
                 }
             }
         }
     }

     private func activityDisplayRow(_ activity: Activity) -> some View {
         VStack(alignment: .leading, spacing: 6) {
             HStack(alignment: .firstTextBaseline, spacing: 8) {
                 Text(dateRangeString(start: activity.startDate, end: activity.endDate))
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
         VStack(spacing: 16) {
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
          .padding(16)
          .background(
              RoundedRectangle(cornerRadius: 12, style: .continuous)
                  .fill(.regularMaterial)
          )
          .accessibilityIdentifier("profile.activity.editor")
     }

     private func activityEditRow(draft: Binding<PersonEditSession.ActivityDraft>) -> some View {
         VStack(alignment: .leading, spacing: 12) {
             HStack(alignment: .top, spacing: 12) {
                 VStack(alignment: .leading, spacing: 8) {
                      HStack(spacing: 12) {
                          // Start Date/Time
                          DatePicker(
                              "Start",
                              selection: draft.startDate,
                              displayedComponents: draft.wrappedValue.includesTime ? [.date, .hourAndMinute] : [.date]
                          )
                          .labelsHidden()
                          .accessibilityIdentifier("profile.activity.start.\(draft.wrappedValue.id.uuidString)")
                          // End Date/Time
                          if let end = draft.endDate.wrappedValue {
                              DatePicker(
                                  "End",
                                  selection: Binding(get: { end }, set: { draft.endDate.wrappedValue = $0 }),
                                  displayedComponents: draft.wrappedValue.includesTime ? [.date, .hourAndMinute] : [.date]
                              )
                              .labelsHidden()
                              .accessibilityIdentifier("profile.activity.end.\(draft.wrappedValue.id.uuidString)")
                              Button("Clear") { draft.endDate.wrappedValue = nil }
                                  .buttonStyle(.bordered)
                                  .accessibilityIdentifier("profile.activity.end.clear.\(draft.wrappedValue.id.uuidString)")
                          } else {
                              Button("Set End") { draft.endDate.wrappedValue = Date() }
                                  .buttonStyle(.bordered)
                                  .accessibilityIdentifier("profile.activity.end.set.\(draft.wrappedValue.id.uuidString)")
                          }
                          // Time Toggle
                          Toggle("Time", isOn: Binding(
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
                          .toggleStyle(.switch)
                          .accessibilityIdentifier("profile.activity.time.toggle.\(draft.wrappedValue.id.uuidString)")
                      }
                     TextField("Notes (optional)", text: draft.notes, axis: .vertical)
                         .textFieldStyle(.roundedBorder)
                         .lineLimit(3, reservesSpace: true)
                         .accessibilityIdentifier("profile.activity.notes.\(draft.wrappedValue.id.uuidString)")
                 }
                 Button(role: .destructive) { draft.wrappedValue.isDeleted = true } label: { Image(systemName: "trash") }
                     .buttonStyle(.borderless)
                     .accessibilityIdentifier("profile.activity.delete.\(draft.wrappedValue.id.uuidString)")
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
         .overlay(alignment: .topTrailing) {
             if validationContainsActivityDateInversion(id: draft.wrappedValue.id) {
                 Text("Date order invalid")
                     .font(.caption2.weight(.semibold))
                     .foregroundColor(.red)
                     .padding(4)
                     .background(
                         Capsule(style: .continuous)
                             .fill(Color.red.opacity(0.15))
                     )
                     .padding(4)
             }
         }
         .accessibilityIdentifier("profile.activity.container.\(draft.wrappedValue.id.uuidString)")
     }

     private func validationContainsActivityDateInversion(id: UUID) -> Bool {
         guard let session else { return false }
         return session.validate().contains { error in
             if case .activityDateInversion(let errorId) = error { return errorId == id }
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
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader("Basic Information")
            
            if isEditing {
                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        editableTextField(
                            label: "First Name",
                            value: Binding(get: { session?.firstName ?? person.firstName }, set: { session?.firstName = $0 }),
                            id: "firstName"
                        )
                        .focused($focusedField, equals: .firstName)
                        .id(Field.firstName)
                        
                        editableTextField(
                            label: "Middle Name",
                            value: Binding(get: { session?.middleName ?? (person.middleName ?? "") }, set: { session?.middleName = $0 }),
                            id: "middleName"
                        )
                        .focused($focusedField, equals: .middleName)
                        .id(Field.middleName)
                    }
                    
                    HStack(spacing: 16) {
                        lastNameField
                            .focused($focusedField, equals: .lastName)
                            .id(Field.lastName)
                        
                        editableTextField(
                            label: "Preferred Name",
                            value: Binding(get: { session?.preferredName ?? (person.preferredName ?? "") }, set: { session?.preferredName = $0 }),
                            id: "preferredName"
                        )
                        .focused($focusedField, equals: .preferredName)
                        .id(Field.preferredName)
                    }
                    
                    editableTextField(
                        label: "Job Title",
                        value: Binding(get: { session?.currentTitle ?? person.currentTitle }, set: { session?.currentTitle = $0 }),
                        id: "currentTitle"
                    )
                    .focused($focusedField, equals: .currentTitle)
                    .id(Field.currentTitle)
                }
            } else {
                infoCard {
                    VStack(spacing: 16) {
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
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader("Important Dates")
            
            if isEditing {
                VStack(spacing: 16) {
                    DatePicker(
                        "Onboard Date",
                        selection: Binding(get: { session?.onboardDate ?? person.onboardDate }, set: { session?.onboardDate = $0 }),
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
                                .foregroundColor(Color.secondary.opacity(0.7))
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
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.regularMaterial)
                )
            } else {
                infoCard {
                    VStack(spacing: 16) {
                        infoRow(
                            label: "Onboard Date",
                            value: DateFormatter.localizedString(from: person.onboardDate, dateStyle: .medium, timeStyle: .none)
                        )
                        
                        if let birthday = person.birthday {
                            Divider()
                            infoRow(
                                label: "Birthday",
                                value: DateFormatter.localizedString(from: birthday, dateStyle: .medium, timeStyle: .none)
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
            
            let hasError = isEditing && (session?.lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
            
            TextField("Last Name", text: binding)
                .textFieldStyle(.roundedBorder)
                .accessibilityIdentifier("profile.field.lastName")
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(hasError ? Color.red.opacity(0.5) : Color.clear, lineWidth: 1.5)
                )
        }
    }
    
    // MARK: - Interests Section
    private var interestsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader("Interests")
            if isEditing {
                VStack(spacing: 12) {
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
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.regularMaterial)
                )
            } else {
                if person.interests.isEmpty {
                    emptyStateView(
                        icon: "sparkles",
                        title: "No Interests",
                        message: "Add interests to better understand engagement topics."
                    )
                    .accessibilityIdentifier("profile.interests.empty")
                } else {
                    infoCard {
                        let columns = [GridItem(.adaptive(minimum: 80), spacing: 8)]
                        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
                            ForEach(person.interests.sorted { $0.name.lowercased() < $1.name.lowercased() }) { interest in
                                Text(interest.name)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule(style: .continuous)
                                            .fill(.regularMaterial)
                                    )
                                    .overlay(
                                        Capsule(style: .continuous)
                                            .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
                                    )
                                    .accessibilityIdentifier("profile.interest.display.\(interest.id.uuidString)")
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Relationships (Read Mode)
    private var relationshipsReadView: some View {
        Group {
            if person.relationships.isEmpty {
                emptyStateView(
                    icon: "heart.text.square",
                    title: "No Relationships",
                    message: "Add family or personal relationships to better understand context."
                )
                .accessibilityIdentifier("profile.relationships.empty")
            } else {
                infoCard {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(person.orderedRelationships) { rel in
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text(rel.displayLabel)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        Capsule(style: .continuous)
                                            .fill(.regularMaterial)
                                    )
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
                                if let years = rel.yearsTogether, years > 0 {
                                    Text("• \(years) yr\(years == 1 ? "" : "s") together")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .accessibilityIdentifier("profile.relationship.display.\(rel.id.uuidString)")
                            if rel != person.relationships.last { Divider() }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Relationships (Edit Mode)
    private var relationshipDraftsEditor: some View {
        VStack(spacing: 16) {
            if let drafts = session?.relationshipDrafts {
                ForEach(Array(drafts.enumerated()), id: \.element.id) { idx, _ in
                    if let binding = bindingForRelationshipDraft(at: idx), !binding.wrappedValue.isDeleted {
                        relationshipEditRow(draft: binding)
                    }
                }
                Button {
                    addRelationshipDraft()
                } label: {
                    Label("Add Relationship", systemImage: "plus")
                        .labelStyle(.titleAndIcon)
                }
                .accessibilityIdentifier("profile.relationships.add")
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(.regularMaterial)
        )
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
                    
                    TextField("Name", text: draft.name)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityIdentifier("profile.relationship.name.\(draft.wrappedValue.id.uuidString)")
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(draft.wrappedValue.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.red.opacity(0.5) : Color.clear, lineWidth: 1)
                        )
                    
                    if draft.wrappedValue.type == .other {
                        TextField("Custom Label", text: draft.customLabel)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityIdentifier("profile.relationship.customLabel.\(draft.wrappedValue.id.uuidString)")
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
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(.regularMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
    }
    
    @ViewBuilder private func disclosureDateEditors(draft: Binding<PersonEditSession.RelationshipDraft>) -> some View {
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
                        .accessibilityIdentifier("profile.relationship.anniversary.clear.\(draft.wrappedValue.id.uuidString)")
                } else {
                    Button("Set Anniversary") { draft.anniversary.wrappedValue = Date() }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("profile.relationship.anniversary.set.\(draft.wrappedValue.id.uuidString)")
                }
            }
        }
        .font(.caption)
    }
    
    // MARK: - Interest Editing Row
    private func employmentCompanyEditRow(draft: Binding<PersonEditSession.EmploymentCompanyDraft>, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("Company Name", text: draft.companyName)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityIdentifier("profile.employment.company.name.\(draft.wrappedValue.id.uuidString)")
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(draft.wrappedValue.companyName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.red.opacity(0.5) : Color.clear, lineWidth: 1)
                        )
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
                            .accessibilityIdentifier("profile.employment.company.end.\(draft.wrappedValue.id.uuidString)")
                            Button("Clear") { draft.endDate.wrappedValue = nil }
                                .buttonStyle(.bordered)
                                .accessibilityIdentifier("profile.employment.company.end.clear.\(draft.wrappedValue.id.uuidString)")
                        } else {
                            Button("Set End") { draft.endDate.wrappedValue = Date() }
                                .buttonStyle(.bordered)
                                .accessibilityIdentifier("profile.employment.company.end.set.\(draft.wrappedValue.id.uuidString)")
                        }
                        Toggle("Current", isOn: Binding(
                            get: { draft.isCurrent.wrappedValue },
                            set: { newValue in
                                draft.isCurrent.wrappedValue = newValue
                                if newValue {
                                    guard var s = session else { return }
                                    for i in s.employmentDrafts.indices where s.employmentDrafts[i].id != draft.wrappedValue.id {
                                        s.employmentDrafts[i].isCurrent = false
                                    }
                                    session = s
                                }
                            }
                        ))
                            .toggleStyle(.switch)
                            .accessibilityIdentifier("profile.employment.company.current.\(draft.wrappedValue.id.uuidString)")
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
                        .accessibilityIdentifier("profile.employment.company.roles.empty.\(draft.wrappedValue.id.uuidString)")
                } else {
                     ForEach(Array(draft.roles.wrappedValue.enumerated()), id: \.element.id) { rIndex, role in
                        if !role.isDeleted, let roleBinding = bindingForEmploymentRoleDraft(companyIndex: index, roleIndex: rIndex) {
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
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(.regularMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
        .accessibilityIdentifier("profile.employment.company.container.\(draft.wrappedValue.id.uuidString)")
    }
    
    private func employmentRoleEditRow(role: Binding<PersonEditSession.EmploymentRoleDraft>, companyId: UUID) -> some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                TextField("Role Title", text: role.title)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("profile.employment.role.title.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)")
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(role.wrappedValue.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.red.opacity(0.5) : Color.clear, lineWidth: 1)
                    )
                HStack(spacing: 12) {
                    DatePicker("Start", selection: role.startDate, displayedComponents: .date)
                        .labelsHidden()
                        .accessibilityIdentifier("profile.employment.role.start.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)")
                    if let end = role.endDate.wrappedValue {
                        DatePicker(
                            "End",
                            selection: Binding(get: { end }, set: { role.endDate.wrappedValue = $0 }),
                            displayedComponents: .date
                        )
                        .labelsHidden()
                        .accessibilityIdentifier("profile.employment.role.end.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)")
                        Button("Clear") { role.endDate.wrappedValue = nil }
                            .buttonStyle(.bordered)
                            .accessibilityIdentifier("profile.employment.role.end.clear.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)")
                    } else {
                        Button("Set End") { role.endDate.wrappedValue = Date() }
                            .buttonStyle(.bordered)
                            .accessibilityIdentifier("profile.employment.role.end.set.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)")
                    }
                }
            }
            Button(role: .destructive) { role.wrappedValue.isDeleted = true } label: { Image(systemName: "trash") }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("profile.employment.role.delete.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)")
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(.regularMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
        )
        .accessibilityIdentifier("profile.employment.role.container.\(companyId.uuidString).\(role.wrappedValue.id.uuidString)")
    }
    

    
    private func dateRangeString(start: Date, end: Date?) -> String {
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
        if let end = end { return "\(startString) – \(formatter.string(from: end))" }
        return "\(startString) – Present"
    }
    
    private var employmentReadView: some View {
        Group {
            if person.employmentHistory.isEmpty {
                emptyStateView(
                    icon: "building.2",
                    title: "No Employment History",
                    message: "Add past and current companies with roles to build a full timeline."
                )
                .accessibilityIdentifier("profile.employment.empty")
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
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(role.title)
                                .font(.body)
                            Spacer()
                            Text(dateRangeString(start: role.startDate, end: role.endDate))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .accessibilityIdentifier("profile.employment.role.display.\(company.id.uuidString).\(role.id.uuidString)")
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
                 ForEach(Array(drafts.enumerated()), id: \.element.id) { idx, element in
                    if let binding = bindingForEmploymentCompanyDraft(at: idx), !binding.wrappedValue.isDeleted {
                        employmentCompanyEditRow(draft: binding, index: idx)
                    }
                }
                Button(action: addEmploymentCompanyDraft) {
                    Label("Add Company", systemImage: "plus")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("profile.employment.company.add")
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(.regularMaterial)
        )
        .accessibilityIdentifier("profile.employment.editor")
    }
    
    private func interestEditRow(draft: Binding<PersonEditSession.InterestDraft>) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                TextField("Interest Name", text: draft.name)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("profile.interest.name.\(draft.wrappedValue.id.uuidString)")
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(draft.wrappedValue.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.red.opacity(0.5) : Color.clear, lineWidth: 1)
                    )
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
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(.regularMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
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
        let newCompany = PersonEditSession.EmploymentCompanyDraft(companyName: "", startDate: Date(), isCurrent: s.employmentDrafts.contains { $0.isCurrent } ? false : true, isNew: true)
        s.employmentDrafts.append(newCompany)
        session = s
    }
    
    private func addEmploymentRoleDraft(companyIndex: Int) {
        guard var s = session else { return }
        guard s.employmentDrafts.indices.contains(companyIndex) else { return }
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
                    return PersonEditSession.InterestDraft(id: UUID(), name: "", detail: "", isNew: false, isDeleted: true)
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
                    return PersonEditSession.EmploymentCompanyDraft(id: UUID(), companyName: "", startDate: Date(), isCurrent: false, roles: [], isNew: false, isDeleted: true)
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
    
    private func bindingForEmploymentRoleDraft(companyIndex: Int, roleIndex: Int) -> Binding<PersonEditSession.EmploymentRoleDraft>? {
        guard let current = session,
              current.employmentDrafts.indices.contains(companyIndex),
              current.employmentDrafts[companyIndex].roles.indices.contains(roleIndex) else { return nil }
        return Binding<PersonEditSession.EmploymentRoleDraft>(
            get: {
                guard let s = session,
                      s.employmentDrafts.indices.contains(companyIndex),
                      s.employmentDrafts[companyIndex].roles.indices.contains(roleIndex) else {
                    return PersonEditSession.EmploymentRoleDraft(id: UUID(), title: "", startDate: Date(), endDate: nil, isNew: false, isDeleted: true)
                }
                return s.employmentDrafts[companyIndex].roles[roleIndex]
            },
            set: { newValue in
                guard var s = session,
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
                    return PersonEditSession.RelationshipDraft(id: UUID(), type: .spouse, name: "", customLabel: "", birthday: nil, anniversary: nil, isNew: false, isDeleted: true)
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
    
    private func sectionHeader(_ title: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(scaledFont(.subheadline, weight: .semibold))
                .foregroundColor(.primary)
                .kerning(0.5)
            Rectangle()
                .fill(Color.primary.opacity(0.1))
                .frame(height: 1)
        }
    }
    
    private func infoCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.regularMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(DesignTokens.Opacity.glassStroke),
                                        Color.white.opacity(0.1),
                                        Color.clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.5
                            )
                    )
            )
            .shadow(color: .black.opacity(DesignTokens.Opacity.glassShadowBase), radius: 8, x: 0, y: 4)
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
                        .aspectRatio(contentMode: .fill)
#else
                    Image(nsImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
#endif
                } else if let existing = person.profileImage { // fallback legacy path
                    existing
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(.regularMaterial)
                        Image(systemName: "person.fill")
                            .font(.system(size: size * 0.4))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.4),
                                Color.white.opacity(0.2),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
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
                                .background(Capsule().fill(.regularMaterial))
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
                                    .background(Capsule().fill(.regularMaterial))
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
    private var toolbarContent: some ToolbarContent { EmptyToolbarContent() }
    private struct EmptyToolbarContent: ToolbarContent {
        var body: some ToolbarContent { ToolbarItem(placement: .automatic) { EmptyView() } }
    }
    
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
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5))
        .padding(16)
    }
    
    private func quickActionButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(.regularMaterial)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
                        )
                )
        }
        .buttonStyle(.plain)
    }
    
    private var doneButton: some View { Button("Done") { dismiss() } }
    private var editButton: some View { Button("Edit") { beginEditing() }.accessibilityIdentifier("profile.edit.button") }
    private var cancelButton: some View { Button("Cancel") { cancelEdits(discardConfirmed: false) }.accessibilityIdentifier("profile.edit.cancel") }
    private var saveButton: some View { Button(action: performSave) { Group { if isSaving { ProgressView() } else { Text("Save") } } }.disabled(!canSave).accessibilityIdentifier("profile.edit.save") }
    // MARK: - Validation & Save Logic
    private var canSave: Bool {
        guard let session else { return false }
        return session.isDirty(comparedTo: person) && !session.hasBlockingErrors() && !isSaving
    }
    
    // MARK: - Editing Actions
    private func beginEditing() {
        session = PersonEditSession(person: person)
        previousValidationErrorCount = 0 // Reset error count when starting edit
        if reduceMotion {
            isEditing = true
        } else {
            withAnimation { isEditing = true }
        }
        #if os(iOS)
        UIAccessibility.post(notification: .announcement, argument: "Editing profile")
        #endif
    }
    private func cancelEdits(discardConfirmed: Bool) {
        guard let session, session.isDirty(comparedTo: person), !discardConfirmed else {
            self.session = nil
            if reduceMotion {
                isEditing = false
            } else {
                withAnimation { isEditing = false }
            }
            return
        }
        showDiscardDialog = true
    }
    
    // MARK: - Accessibility Helpers
    private func announceValidationErrorsIfNeeded() {
        guard isEditing, let session else { return }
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
    private func makePhoneCall() {
        guard let phoneNumber = person.phone else {
            // Could show an alert or toast here
            return
        }
        do {
            try communicationService.makePhoneCall(to: phoneNumber)
        } catch {
            // Handle error - could show alert
            print("Failed to make phone call: \(error)")
        }
    }
    
    private func composeMessage() {
        guard let phoneNumber = person.phone else {
            // Could show an alert or toast here
            return
        }
        do {
            try communicationService.composeMessage(to: phoneNumber, body: nil)
        } catch {
            // Handle error - could show alert
            print("Failed to compose message: \(error)")
        }
    }
        #if os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        let shareText = "\(person.fullName)\n\(person.currentTitle)"
        pasteboard.setString(shareText, forType: .string)
        #else
        let shareText = "\(person.fullName)\n\(person.currentTitle)"
        let activityVC = UIActivityViewController(activityItems: [shareText], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
        #endif
    }
    
    private func composeEmail() {
        let subject = "Re: \(person.fullName)"
        let encodedSubject = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let mailtoURL = "mailto:?subject=\(encodedSubject)"
        
        #if os(macOS)
        if let url = URL(string: mailtoURL) {
            NSWorkspace.shared.open(url)
        }
        #else
        if let url = URL(string: mailtoURL) {
            UIApplication.shared.open(url)
        }
        #endif
    }
    
    private func scheduleMeeting() {
        #if os(macOS)
        if let url = URL(string: "/System/Applications/Calendar.app") {
            NSWorkspace.shared.open(url)
        }
        #else
        if let url = URL(string: "calshow://") {
            UIApplication.shared.open(url)
        }
        #endif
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
            } catch {
                showSaveErrorAlert = true
            }
            isSaving = false
        }
    }

    // MARK: - Local Helpers (Temporary)
    // These helper implementations unblock compilation after extracting PersonProfileView.
    // If more sophisticated styling is needed later, migrate to shared components.
    private func emptyStateView(icon: String, title: String, message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 40, weight: .light))
                .foregroundColor(.secondary)
            Text(title)
                .font(.headline.weight(.semibold))
                .foregroundColor(.primary)
            Text(message)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.regularMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(DesignTokens.Opacity.glassStroke), lineWidth: 0.5)
                )
        )
        .shadow(color: .black.opacity(DesignTokens.Opacity.glassShadowBase), radius: 6, x: 0, y: 3)
    }


}


// MARK: - Preview
#Preview {
    let samplePerson = Person(
        firstName: "Jane",
        lastName: "Smith",
        currentTitle: "Product Manager",
        onboardDate: Date().addingTimeInterval(-86400 * 400),
        onboardTitle: "Product Manager"
    )
    // Seed a sample activity
    let sampleActivity = Activity(startDate: Date().addingTimeInterval(-86400 * 5), endDate: nil, notes: "Met with stakeholder about Q4 roadmap", person: samplePerson)
    samplePerson.activities.append(sampleActivity)
    return PersonProfileView(person: samplePerson)
        .environmentObject(PersonService(persistenceService: InMemoryPersistenceService()))
        .environmentObject(TeamService(container: {
            let schema = Schema([
                Person.self,
                Team.self,
                AppSettings.self,
                Relationship.self,
                Interest.self,
                EmploymentCompany.self,
                EmploymentRole.self,
                Activity.self
            ] as! [any PersistentModel.Type])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            let container = try! ModelContainer(for: schema, configurations: [configuration])
            return container
        }()))
        .environmentObject(CommunicationService())
}
