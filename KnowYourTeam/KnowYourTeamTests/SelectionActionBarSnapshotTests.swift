import Testing
import SwiftUI
@testable import KnowYourTeam
@testable import KnowYourCore

struct SelectionActionBarSnapshotTests {
    // Minimal helpers to construct test people without external factories
    @MainActor private func makePerson(first: String, last: String, title: String) -> Person {
        Person(
            firstName: first,
            lastName: last,
            currentTitle: title,
            onboardDate: Date(timeIntervalSince1970: 0),
            onboardTitle: title
        )
    }
    @MainActor private func makePeople(count: Int) -> [Person] {
        (0..<count).map { i in
            makePerson(first: "Test\(i)", last: "User\(i)", title: "Role \(i)")
        }
    }
    @Test @MainActor
    func testSelectionActionBarNormalModeSnapshot() async throws {
        let isSelectionMode = Binding.constant(false)
        let selectedPeople = Binding.constant(Set<UUID>())
        let people = makePeople(count: 3)

        let actionBar = SelectionActionBar(
            isSelectionMode: isSelectionMode,
            selectedPeople: selectedPeople,
            filteredPeople: people,
            showAddToTeamSheet: {},
            showDeleteConfirmation: {}
        )

        let hash = SnapshotHelper.hash(actionBar)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(actionBar)
        #expect(text.contains("Enter selection mode"))
    }

    @Test @MainActor
    func testSelectionActionBarSelectionModeSnapshot() async throws {
        let isSelectionMode = Binding.constant(true)
        let selectedPeople = Binding.constant(Set<UUID>())
        let people = makePeople(count: 3)

        let actionBar = SelectionActionBar(
            isSelectionMode: isSelectionMode,
            selectedPeople: selectedPeople,
            filteredPeople: people,
            showAddToTeamSheet: {},
            showDeleteConfirmation: {}
        )

        let hash = SnapshotHelper.hash(actionBar)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(actionBar)
        #expect(text.contains("Exit selection mode"))
    }

    @Test @MainActor
    func testSelectionActionBarWithSelectedPeopleSnapshot() async throws {
        let isSelectionMode = Binding.constant(true)
        let people = makePeople(count: 3)
        let selectedPeople = Binding.constant(Set([people[0].id, people[1].id]))

        let actionBar = SelectionActionBar(
            isSelectionMode: isSelectionMode,
            selectedPeople: selectedPeople,
            filteredPeople: people,
            showAddToTeamSheet: {},
            showDeleteConfirmation: {}
        )

        let hash = SnapshotHelper.hash(actionBar)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(actionBar)
        #expect(text.contains("Exit selection mode"))
        #expect(text.contains("Add selected to team"))
        #expect(text.contains("Delete selected people"))
    }

    @Test @MainActor
    func testSelectionActionBarEmptyPeopleSnapshot() async throws {
        let isSelectionMode = Binding.constant(false)
        let selectedPeople = Binding.constant(Set<UUID>())

        let actionBar = SelectionActionBar(
            isSelectionMode: isSelectionMode,
            selectedPeople: selectedPeople,
            filteredPeople: [],
            showAddToTeamSheet: {},
            showDeleteConfirmation: {}
        )

        let hash = SnapshotHelper.hash(actionBar)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(actionBar)
        // Should not contain toggle button when no people
        #expect(!text.contains("Enter selection mode"))
        #expect(!text.contains("Exit selection mode"))
    }

    @Test @MainActor
    func testSelectionActionBarSingleSelectionSnapshot() async throws {
        let isSelectionMode = Binding.constant(true)
        let people = makePeople(count: 1)
        let selectedPeople = Binding.constant(Set([people[0].id]))

        let actionBar = SelectionActionBar(
            isSelectionMode: isSelectionMode,
            selectedPeople: selectedPeople,
            filteredPeople: people,
            showAddToTeamSheet: {},
            showDeleteConfirmation: {}
        )

        let hash = SnapshotHelper.hash(actionBar)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(actionBar)
        #expect(text.contains("Exit selection mode"))
        #expect(text.contains("Add selected to team"))
        #expect(text.contains("Delete selected people"))
    }

    @Test @MainActor
    func testSelectionActionBarAccessibility() async throws {
        let isSelectionMode = Binding.constant(true)
        let people = makePeople(count: 2)
        let selectedPeople = Binding.constant(Set([people[0].id]))

        let actionBar = SelectionActionBar(
            isSelectionMode: isSelectionMode,
            selectedPeople: selectedPeople,
            filteredPeople: people,
            showAddToTeamSheet: {},
            showDeleteConfirmation: {}
        )

        let text = SnapshotHelper.snapshot(actionBar)
        #expect(text.contains("Exit selection mode"))
        #expect(text.contains("Add selected to team"))
        #expect(text.contains("Delete selected people"))
    }

    @Test @MainActor
    func testSelectionActionBarSelectionModeExitSnapshot() async throws {
        let isSelectionMode = Binding.constant(true)
        let selectedPeople = Binding.constant(Set<UUID>())
        let people = makePeople(count: 3)

        let actionBar = SelectionActionBar(
            isSelectionMode: isSelectionMode,
            selectedPeople: selectedPeople,
            filteredPeople: people,
            showAddToTeamSheet: {},
            showDeleteConfirmation: {}
        )

        let hash = SnapshotHelper.hash(actionBar)
        #expect(!hash.isEmpty)

        let text = SnapshotHelper.snapshot(actionBar)
        #expect(text.contains("Exit selection mode"))
        // Should not show action buttons when no people selected
        #expect(!text.contains("Add selected to team"))
        #expect(!text.contains("Delete selected people"))
    }
}