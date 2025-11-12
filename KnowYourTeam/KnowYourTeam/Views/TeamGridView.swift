import SwiftUI
import SwiftData
import KnowYourCore
import os.log
import UniformTypeIdentifiers

#if os(iOS)
import UIKit
#endif

/// Main view displaying the team members in a grid layout
struct TeamGridView: View {
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "TeamGridView")

    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var settingsService: SettingsService
    @EnvironmentObject private var router: Router

    // Accessibility environment variables
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    #if os(iOS)
    // Used to align grid item width with PersonCard size
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    // Selection management service
    private var selectionManager: SelectionManager {
        SelectionManager(
            personService: personService,
            teamService: teamService
        )
    }

    @State private var showingSettings = false
    @State private var searchText = ""
    @State private var isSelectionMode = false
    @State private var selectedPeople: Set<UUID> = []
    @State private var showingAddToTeamSheet = false
    @State private var showingDeleteConfirmation = false
    @State private var sortField: SortField = .firstName
    @State private var sortAscending = true
    @State private var showingShareExport = false
    @State private var showingAddMenu = false
    @State private var isLoading = false

    @StateObject private var importCoordinator: ImportCoordinator

    init(personService: PersonService, teamService: TeamService, settingsService: SettingsService) {
        self._importCoordinator = StateObject(wrappedValue: ImportCoordinator(
            personService: personService,
            teamService: teamService,
            settingsService: settingsService
        ))
    }
    
    private var gridItems: [GridItem] {
        #if os(iOS)
        // Align grid cell minimum with PersonCard's width to prevent overlap
        let minCardWidth: CGFloat = (horizontalSizeClass == .regular) ? 160 : 110
        let spacing: CGFloat = DesignTokens.Layout.gridSpacing // unified spacing for iOS/iPadOS
        return [
            GridItem(.adaptive(minimum: minCardWidth + spacing, maximum: .infinity), spacing: spacing)
        ]
        #else
        // macOS: adaptive grid with larger cards
        let minCardWidth: CGFloat = 180
        let spacing: CGFloat = DesignTokens.Layout.gridSpacing
        return [
            GridItem(.adaptive(minimum: minCardWidth + spacing, maximum: .infinity), spacing: spacing)
        ]
        #endif
    }

    private var cardSize: CGSize {
        #if os(iOS)
        // Use size class to detect iPad-sized screens
        return horizontalSizeClass == .regular ? CGSize(width: 160, height: 200) : CGSize(width: 110, height: 145)
        #else
        // macOS
        return CGSize(width: 180, height: 220)
        #endif
    }
    
    // Performance-optimized filtered people with background processing and caching
    @State private var cachedFilteredPeople: [Person] = []
    @State private var filteringTask: Task<Void, Never>?

    private struct FilterKey: Equatable {
        let searchText: String
        let selectedTeamId: UUID?
        let sortField: SortField
        let sortAscending: Bool
        let peopleCount: Int
        let membershipLastChanged: Date
    }

    // Sendable projection used for background filtering/sorting
    private struct PersonIndex: Sendable {
        let id: UUID
        let firstName: String
        let lastName: String
        let displayNameLower: String
        let titleLower: String
    }
    
    private var filteredPeople: [Person] {
        // Return cached results for immediate UI responsiveness
        return cachedFilteredPeople
    }
    
    // Optimized background filtering function (Swift 6 Sendable-safe)
    private func updateFilteredPeople() {
        // Cancel any existing filtering task
        filteringTask?.cancel()
        
        // Start new filtering task, orchestrated on MainActor
        filteringTask = Task { @MainActor in
            // Snapshot current UI state and data on the main actor
             let allPeople = personService.people
             let currentSelectedTeamId = teamService.selectedTeamId


            let currentSearchText = searchText
            let currentSortField = sortField
            let currentSortAscending = sortAscending
            
            // Team member IDs snapshot (IDs are Sendable)
            let teamMemberIds: Set<UUID>? = currentSelectedTeamId.flatMap { id in
                Set(teamService.getTeamMembers(teamId: id))
            }
            
            // Build a Sendable projection for background work
            let index: [PersonIndex] = allPeople.map { person in
                PersonIndex(
                    id: person.id,
                    firstName: person.firstName,
                    lastName: person.lastName,
                    displayNameLower: person.displayName.lowercased(),
                    titleLower: person.currentTitle.lowercased()
                )
            }
            
            // Perform filtering/sorting off the main actor using only Sendable data
            let orderedIds: [UUID] = await Task.detached(priority: .userInitiated) {
                var items = index

                if let memberIds = teamMemberIds {
                    items = items.filter { memberIds.contains($0.id) }
                }

                if !currentSearchText.isEmpty {
                    let q = currentSearchText.lowercased()
                    items = items.filter { $0.displayNameLower.contains(q) || $0.titleLower.contains(q) }
                }

                items.sort { a, b in
                    switch currentSortField {
                    case .firstName:
                        return currentSortAscending ? a.firstName < b.firstName : a.firstName > b.firstName
                    case .lastName:
                        return currentSortAscending ? a.lastName < b.lastName : a.lastName > b.lastName
                    }
                }

                return items.map { $0.id }
            }.value
            
            // Map IDs back to live Person instances on the main actor
            if !Task.isCancelled {
                let byId = Dictionary(uniqueKeysWithValues: allPeople.map { ($0.id, $0) })
                cachedFilteredPeople = orderedIds.compactMap { byId[$0] }
            }
        }
    }
    
    var body: some View {
        // Root ZStack for content and floating add button overlay
        ZStack(alignment: .top) {
            // Main scroll/grid content
            mainContentView

            // Floating add button
                if !(personService.people.isEmpty && teamService.teams.isEmpty) {
                     VStack {
                         Spacer()
                         HStack {
                             Spacer()
                             addMenuButton
                         }
                     }
                 }
            }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("team.grid")
        .navigationTitle(isSelectionMode ? "Select People" : "KnowYourTeam")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
        .searchable(text: $searchText, prompt: "Search names or titles")
        .toolbar { toolbarContent }
        .safeAreaInset(edge: .top) {
            teamSelectorView
        }
        .fileImporter(
            isPresented: $importCoordinator.showingImportPicker,
            allowedContentTypes: [.json],
            allowsMultipleSelection: false
        ) { result in
            importCoordinator.handleImportSelection(result.map { $0.first! })
        }
        .sheet(item: $importCoordinator.loadedImportData, onDismiss: {
            importCoordinator.cleanup()
        }) { data in
            ShareImportView(importData: data)
                .environmentObject(personService)
                .environmentObject(teamService)
                .environmentObject(settingsService)
        }
        .alert(
            "Import Error",
            isPresented: .constant(importCoordinator.importErrorMessage != nil),
            actions: {
                Button("OK", role: .cancel) {
                    importCoordinator.importErrorMessage = nil
                }
            },
            message: {
                Text(importCoordinator.importErrorMessage ?? "An unknown error occurred.")
            }
        )
        .sheet(isPresented: $showingSettings) { SettingsView() }
        .sheet(isPresented: $showingAddToTeamSheet) {
            let teamMemberCounts = Dictionary(uniqueKeysWithValues: teamService.teams.map { ($0.id, teamService.getTeamMembers(teamId: $0.id).count) })
            AddToTeamSheet(
                selectedPeople: Array(selectedPeople),
                teams: teamService.teams,
                teamMemberCounts: teamMemberCounts,
                onAssignToTeam: { teamId in
                    Task { await assignSelectedPeopleToTeam(teamId) }
                }
            )
        }
        .alert("Delete Selected People", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                Task { await deleteSelectedPeople() }
            }
        } message: {
            Text("Are you sure you want to delete \(selectedPeople.count) selected people? This action cannot be undone.")
        }
        .sheet(isPresented: $showingShareExport) {
            ShareExportView(
                personService: personService,
                teamService: teamService,
                settingsService: settingsService,
                 onDismiss: { showingShareExport = false },
                 initialScope: teamService.selectedTeamId.map { .team($0) } ?? .all


            )
        }
        
        .task {
            isLoading = true
            do {
                _ = try await personService.getAllPeople()
                logger.info("Loaded \(personService.people.count) people")
                // Initialize filtered people cache on app start
                updateFilteredPeople()
            } catch {
                logger.error("Failed to load people: \(error.localizedDescription)")
            }
            isLoading = false
        }
        // State change observer to trigger filtering updates
             .onChange(of: FilterKey(
             searchText: searchText,
             selectedTeamId: teamService.selectedTeamId,

            sortField: sortField,
            sortAscending: sortAscending,
            peopleCount: personService.people.count,
            membershipLastChanged: teamService.membershipLastChanged
        )) {
            updateFilteredPeople()
        }
    }
    
    // MARK: - Layout Constants
    private var pillBarHeight: CGFloat { DesignTokens.Layout.pillBarHeight }
    private var gridSpacing: CGFloat { DesignTokens.Layout.gridSpacing }
    private var pillVerticalPadding: CGFloat { 2 }
    
    // MARK: - Components
    @ViewBuilder
    private var teamSelectorView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.m) {
                if !teamService.teams.isEmpty {
                 TeamPillView(allTeams: teamService.selectedTeamId == nil) {
                         teamService.selectTeam(id: nil)
                         updateFilteredPeople()
                     }

                }
                 ForEach(teamService.teams) { team in
                     TeamPillView(team: team, isSelected: teamService.selectedTeamId == team.id) {
                         teamService.selectTeam(id: team.id)
                         updateFilteredPeople()
                     }
                 }

            }
            .padding(.horizontal, DesignTokens.Spacing.l)
        }
        .scrollContentBackground(.hidden)
        .frame(height: pillBarHeight)
        .padding(.vertical, pillVerticalPadding)
    }
    
    @ViewBuilder
    private var mainContentView: some View {
        if !filteredPeople.isEmpty {
            teamGridView
        } else if teamService.teams.isEmpty {
            if isLoading {
                ProgressView("Loading...")
            } else {
                 CombinedNoTeamsAndMembersEmptyState(
                     onAddPerson: { router.showAddPerson(for: teamService.selectedTeamId) },

                    onAddTeam: { router.showAddTeam() },
                    searchText: searchText
                )
            }
        } else {
            if isLoading {
                ProgressView("Loading...")
            } else {
                 NoTeamMembersEmptyState(
                     onAddPerson: { router.showAddPerson(for: teamService.selectedTeamId) },

                    searchText: searchText
                )
            }
        }
    }
    
    @ViewBuilder
    private var teamGridView: some View {
        ScrollView {
            VStack(spacing: 0) {
                LazyVGrid(
                    columns: gridItems,
                    spacing: gridSpacing
                ) {
                     ForEach(filteredPeople) { person in
                           PersonRowComponent(
                               person: person,
                               style: .card(cardSize: cardSize),
                               isSelected: selectedPeople.contains(person.id),
                               showSelectionIndicator: isSelectionMode
                           ) {
                               if isSelectionMode {
                                   if selectedPeople.contains(person.id) {
                                       selectedPeople.remove(person.id)
                                   } else {
                                       selectedPeople.insert(person.id)
                                   }
                                } else {
                                    router.showPersonProfile(person)
                                }
                           }
                      }
                 }
            }
        }
//        .scrollContentBackground(.hidden)
    }
    
    private var addMenuButton: some View {
        Menu {
             Button { router.showAddPerson(for: teamService.selectedTeamId) } label: {

                Label("Add Person", systemImage: "person.fill.badge.plus")
            }
            Button { router.showAddTeam() } label: {
                Label("Add Team", systemImage: "person.3.sequence.fill")
            }
        } label: {
            Image(systemName: "plus")
                .font(.title3.weight(.medium))
                .foregroundStyle(.primary)
                .frame(width: 40, height: 40)
                .background(Circle().fill(.ultraThinMaterial))
        }
        .accessibilityIdentifier("plus.menu.button")
        .buttonStyle(.plain)
        .padding(DesignTokens.Spacing.l)
    }
    
    // MARK: - Selection Actions
    private func showAddToTeamSheet() { showingAddToTeamSheet = true }
    private func showDeleteConfirmation() { showingDeleteConfirmation = true }
    private func assignSelectedPeopleToTeam(_ teamId: UUID) async {
        await selectionManager.assignSelectedPeopleToTeam(selectedPeople, teamId: teamId)
        selectedPeople.removeAll(); isSelectionMode = false; showingAddToTeamSheet = false
    }
    private func deleteSelectedPeople() async {
        await selectionManager.deleteSelectedPeople(selectedPeople)
        selectedPeople.removeAll(); isSelectionMode = false
    }
    
    // MARK: - Toolbar
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        #if os(iOS)
        if !filteredPeople.isEmpty {
            ToolbarItemGroup(placement: .navigationBarLeading) {
                SelectionToolbar(
                    isSelectionMode: $isSelectionMode,
                    selectedPeople: $selectedPeople,
                    filteredPeople: filteredPeople,
                    showAddToTeamSheet: { showAddToTeamSheet() },
                    showDeleteConfirmation: { showDeleteConfirmation() }
                )
            }
        }
         ToolbarItemGroup(placement: .navigationBarTrailing) {
             OptionsToolbar(
                  showingSettings: $showingSettings,
                  sortField: $sortField,
                  sortAscending: $sortAscending,
                   selectedTeam: teamService.selectedTeam,

                   openShareExport: { showingShareExport = true },
                   showImportDialog: { importCoordinator.showingImportPicker = true }
             )
        }
        #else
        if !filteredPeople.isEmpty {
            ToolbarItemGroup(placement: .automatic) {
                SelectionToolbar(
                    isSelectionMode: $isSelectionMode,
                    selectedPeople: $selectedPeople,
                    filteredPeople: filteredPeople,
                    showAddToTeamSheet: { showAddToTeamSheet() },
                    showDeleteConfirmation: { showDeleteConfirmation() }
                )
            }
        }
         ToolbarItemGroup(placement: .automatic) {
             OptionsToolbar(
                 showingSettings: $showingSettings,
                  sortField: $sortField,
                  sortAscending: $sortAscending,
                   selectedTeam: teamService.selectedTeam,

                   openShareExport: { showingShareExport = true },
                   showImportDialog: { importCoordinator.startImport() }
             )
        }
        #endif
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
        EmploymentRole.self
    ] as! [any PersistentModel.Type])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])

    let persistenceService = InMemoryPersistenceService()
    let personService = PersonService(persistenceService: persistenceService)
    let teamService = TeamService(container: container)
    let settingsService = SettingsService(persistenceService: persistenceService)

    TeamGridView(personService: personService, teamService: teamService, settingsService: settingsService)
        .environmentObject(personService)
        .environmentObject(teamService)
        .environmentObject(settingsService)
        .environmentObject(Router())
}
