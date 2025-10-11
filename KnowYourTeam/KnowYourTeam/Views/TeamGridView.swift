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
    @Binding var selectedPerson: Person?
    let openManageTeams: () -> Void
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "TeamGridView")

    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var settingsService: SettingsService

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


    @State private var showingAddPerson = false
    @State private var showingAddTeam = false
    @State private var showingSettings = false
    @State private var selectedTeam: Team?
    @State private var searchText = ""
    @State private var isSelectionMode = false
    @State private var selectedPeople: Set<UUID> = []
    @State private var showingAddToTeamSheet = false
    @State private var showingDeleteConfirmation = false
    @State private var sortField: SortField = .firstName
    @State private var sortAscending = true
    @State private var showingShareExport = false
    @State private var showingAddMenu = false
    
    @StateObject private var importCoordinator: ImportCoordinator
    
    init(selectedPerson: Binding<Person?>, openManageTeams: @escaping () -> Void, personService: PersonService, teamService: TeamService, settingsService: SettingsService) {
        self._selectedPerson = selectedPerson
        self.openManageTeams = openManageTeams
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
    
    private var filteredPeople: [Person] {
        // Return cached results for immediate UI responsiveness
        return cachedFilteredPeople
    }
    
    // Optimized background filtering function
    private func updateFilteredPeople() {
        // Cancel any existing filtering task
        filteringTask?.cancel()
        
        // Start new background filtering task
        filteringTask = Task { @MainActor in
            let allPeople = personService.people
            let currentSelectedTeam = selectedTeam
            let currentSearchText = searchText
            let currentSortField = sortField
            let currentSortAscending = sortAscending
            
            // Capture team member IDs on main thread if needed
            let teamMemberIds: Set<UUID>? = currentSelectedTeam.map { team in
                Set(teamService.getTeamMembers(teamId: team.id))
            }
            
            // Perform filtering on background queue
            let filtered = await Task.detached {
                var people = allPeople
                
                // Team filtering
                if let memberIds = teamMemberIds {
                    people = people.filter { memberIds.contains($0.id) }
                }
                
                // Search filtering with optimized string matching
                if !currentSearchText.isEmpty {
                    let lowercaseSearch = currentSearchText.lowercased()
                    people = people.filter { person in
                        person.displayName.lowercased().contains(lowercaseSearch) ||
                        person.currentTitle.lowercased().contains(lowercaseSearch)
                    }
                }
                
                // Sorting with pre-computed keys for performance
                let sortedPeople = people.sorted { person1, person2 in
                    let value1: String
                    let value2: String
                    
                    switch currentSortField {
                    case .firstName:
                        value1 = person1.firstName
                        value2 = person2.firstName
                    case .lastName:
                        value1 = person1.lastName
                        value2 = person2.lastName
                    }
                    
                    return currentSortAscending ? value1 < value2 : value1 > value2
                }
                
                return sortedPeople
            }.value
            
            // Update cached results on main thread if task wasn't cancelled
            if !Task.isCancelled {
                cachedFilteredPeople = filtered
            }
        }
    }
    
    var body: some View {
        // Root ZStack to allow content under translucent pill bar
        ZStack(alignment: .top) {
            // Scroll/grid content now starts at top so blur samples it
            mainContentView

            // Pill bar overlay with ultra-thin material
            teamSelectorView
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, topOverlayPadding)
                .zIndex(10)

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
        .navigationTitle(isSelectionMode ? "Select People" : "KnowYourTeam")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
        .searchable(text: $searchText, prompt: "Search names or titles")
        .toolbar { toolbarContent }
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
        .sheet(isPresented: $showingAddPerson) {
            AddPersonView { person in
                Task { try await personService.savePerson(person) }
            }
        }
        .sheet(isPresented: $showingAddTeam) {
            AddTeamView { team in
                Task { try await teamService.saveTeam(team) }
            }
        }
        .sheet(isPresented: $showingSettings) { SettingsView() }
        .sheet(isPresented: $showingAddToTeamSheet) {
            AddToTeamSheet(
                selectedPeople: Array(selectedPeople),
                teams: teamService.teams,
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
                initialScope: selectedTeam.map { .team($0.id) } ?? .all
            )
        }
        
        .task {
            do {
                _ = try await personService.getAllPeople()
                logger.info("Loaded \(personService.people.count) people")
                // Initialize filtered people cache on app start
                updateFilteredPeople()
            } catch {
                logger.error("Failed to load people: \(error.localizedDescription)")
            }
        }
        // State change observers to trigger filtering updates
        .onChange(of: searchText) { _, _ in
            updateFilteredPeople()
        }
        .onChange(of: selectedTeam?.id) { _, _ in
            updateFilteredPeople()
        }
        .onChange(of: sortField) { _, _ in
            updateFilteredPeople()
        }
        .onChange(of: sortAscending) { _, _ in
            updateFilteredPeople()
        }
        .onChange(of: personService.people.count) { _, _ in
            updateFilteredPeople()
        }
        .toolbarMaterial()


    }
    
    // MARK: - Layout Constants
    private var pillBarHeight: CGFloat { DesignTokens.Layout.pillBarHeight }
    private var gridSpacing: CGFloat { DesignTokens.Layout.gridSpacing }
    private var pillVerticalPadding: CGFloat { 2 }
    private var topOverlayPadding: CGFloat { 0 }
    private var gridTopInset: CGFloat { DesignTokens.Layout.gridTopInsetForPillBar }
    
    // MARK: - Components
    @ViewBuilder
    private var teamSelectorView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.m) {
                if !teamService.teams.isEmpty {
                    TeamPillView(allTeams: selectedTeam == nil) { selectedTeam = nil }
                }
                ForEach(teamService.teams) { team in
                    TeamPillView(team: team, isSelected: selectedTeam?.id == team.id) { selectedTeam = team }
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
            CombinedNoTeamsAndMembersEmptyState(
                showingAddPerson: $showingAddPerson,
                showingAddTeam: $showingAddTeam,
                searchText: searchText
            )
            
        } else {
            NoTeamMembersEmptyState(
                showingAddPerson: $showingAddPerson,
                searchText: searchText
            )
            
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
                                  selectedPerson = person
                              }
                          }
                     }
                }
            }
            .padding(.top, DesignTokens.Spacing.xxl)
        }
        .scrollContentBackground(.hidden)
        .padding(.top, DesignTokens.Spacing.m)
    }
    
    private var addMenuButton: some View {
        Menu {
            Button { showingAddPerson = true } label: {
                Label("Add Person", systemImage: "person.fill.badge.plus")
            }
            Button { showingAddTeam = true } label: {
                Label("Add Team", systemImage: "person.3.sequence.fill")
            }
        } label: {
            Image(systemName: "plus")
                .font(.title3.weight(.medium))
                .foregroundStyle(.primary)
                .frame(width: 40, height: 40)
                .background(Circle().fill(.ultraThinMaterial))
        }
        .accessibilityIdentifier("add.person.button")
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
        ToolbarItemGroup(placement: .navigationBarLeading) {
            SelectionToolbar(
                isSelectionMode: $isSelectionMode,
                selectedPeople: $selectedPeople,
                filteredPeople: filteredPeople,
                showAddToTeamSheet: { showAddToTeamSheet() },
                showDeleteConfirmation: { showDeleteConfirmation() }
            )
        }
         ToolbarItemGroup(placement: .navigationBarTrailing) {
            OptionsToolbar(
                showingSettings: $showingSettings,
                sortField: $sortField,
                sortAscending: $sortAscending,
                selectedTeam: selectedTeam,
                 openShareExport: { showingShareExport = true },
                 showImportDialog: { importCoordinator.showingImportPicker = true },
                 openManageTeams: { openManageTeams() }
            )
        }
        #else
        ToolbarItemGroup(placement: .automatic) {
            SelectionToolbar(
                isSelectionMode: $isSelectionMode,
                selectedPeople: $selectedPeople,
                filteredPeople: filteredPeople,
                showAddToTeamSheet: { showAddToTeamSheet() },
                showDeleteConfirmation: { showDeleteConfirmation() }
            )
        }
         ToolbarItemGroup(placement: .automatic) {
            OptionsToolbar(
                showingSettings: $showingSettings,
                sortField: $sortField,
                sortAscending: $sortAscending,
                selectedTeam: selectedTeam,
                 openShareExport: { showingShareExport = true },
                 showImportDialog: { importCoordinator.startImport() },
                 openManageTeams: { openManageTeams() }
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

    TeamGridView(selectedPerson: .constant(nil), openManageTeams: {}, personService: personService, teamService: teamService, settingsService: settingsService)
        .environmentObject(personService)
        .environmentObject(teamService)
        .environmentObject(settingsService)
}
