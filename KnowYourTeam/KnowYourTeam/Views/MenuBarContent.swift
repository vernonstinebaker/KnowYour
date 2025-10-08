#if os(macOS)
import SwiftUI
import KnowYourCore
import os.log

struct MenuBarContent: View {
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var settingsService: SettingsService
    @State private var isAddingPerson = false
    @State private var searchQuery = ""
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "MenuBar")

    private var recentPeople: [Person] {
        personService.people
            .sorted { $0.lastModifiedDate > $1.lastModifiedDate }
            .prefix(5)
            .map { $0 }
    }

    var body: some View {
        Group {
            if !recentPeople.isEmpty {
                Text("Recent People")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)

                ForEach(recentPeople) { person in
                    Button(person.displayName) { openPerson(person) }
                }
                Divider()
            }

            Button("Add Person…") { isAddingPerson = true }
                .keyboardShortcut("n", modifiers: .command)

            Button("Open KnowYourTeam") { activateMainAppWindow() }
                .keyboardShortcut("o", modifiers: [.command, .shift])

            Divider()

            Button("Quit KnowYourTeam") { quitApp() }
                .keyboardShortcut("q", modifiers: .command)
        }
        .task { await loadPeopleIfNeeded() }
        .sheet(isPresented: $isAddingPerson) {
            AddPersonShortcutSheet(isPresented: $isAddingPerson)
                .environmentObject(personService)
                .environmentObject(teamService)
        }
    }

    private func loadPeopleIfNeeded() async {
        if personService.people.isEmpty {
            do { _ = try await personService.getAllPeople() } catch { logger.error("Failed to load people: \(error.localizedDescription)") } // explicitly ignoring result
        }
    }

    private func openPerson(_ person: Person) {
        // Placeholder: could post a notification or use deep-link routing.
        activateMainAppWindow()
    }

    private func activateMainAppWindow() {
        NSApp.activate(ignoringOtherApps: true)
    }

    private func quitApp() {
        NSApp.terminate(nil)
    }
}

// Minimal add person placeholder for quick entry; can be expanded later.
private struct AddPersonShortcutSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var personService: PersonService
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var title = ""
    @State private var isSaving = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Add Person").font(.headline).textCase(.none)
            TextField("First Name", text: $firstName)
            TextField("Last Name", text: $lastName)
            TextField("Title", text: $title)
            if let errorMessage = errorMessage { 
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.caption) 
            }
            HStack {
                Spacer()
                Button("Cancel") { isPresented = false }
                Button("Save") { Task { await save() } }
                    .disabled(firstName.isEmpty || lastName.isEmpty || title.isEmpty || isSaving)
            }
        }
        .padding(DesignTokens.Spacing.xxl)
        .frame(width: 320)
    }

    private func save() async {
        guard !isSaving else { return }
        isSaving = true
        do {
            _ = try await personService.addPerson(firstName: firstName, lastName: lastName, title: title, onboardDate: Date())
            isPresented = false
        } catch {
            errorMessage = error.localizedDescription
        }
        isSaving = false
    }
}
#endif
