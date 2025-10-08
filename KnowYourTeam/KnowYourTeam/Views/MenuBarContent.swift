#if os(macOS)
import SwiftUI
import KnowYourCore
import os.log

struct MenuBarContent: View {
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var settingsService: SettingsService
    @State private var searchQuery = ""
    @State private var isEditingProfile = false
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "MenuBar")

    private var recentPeople: [Person] {
        personService.people
            .sorted { $0.lastModifiedDate > $1.lastModifiedDate }
            .prefix(5)
            .map { $0 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Profile editing actions (shown when editing)
            if isEditingProfile {
                HStack(spacing: 0) {
                    Button(action: finishEditing) {
                        Image(systemName: "checkmark")
                            .frame(width: 16, height: 16)
                    }
                    .buttonStyle(.plain)
                    .help("Done")

                    Divider()
                        .frame(height: 12)

                    Button(action: cancelEditing) {
                        Image(systemName: "xmark")
                            .frame(width: 16, height: 16)
                    }
                    .buttonStyle(.plain)
                    .help("Cancel")
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
                )
                Divider()
            }

            if !recentPeople.isEmpty {
                Text("Recent People")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                ForEach(recentPeople) { person in
                    Button(action: { openPerson(person) }) {
                        HStack {
                            if let img = person.profileImage {
                                img.resizable().scaledToFill().frame(width: 20, height: 20).clipShape(Circle())
                            } else {
                                Circle().fill(.quaternary).frame(width: 20, height: 20)
                            }
                            Text(person.displayName)
                            Spacer()
                            Text(person.currentTitle).foregroundStyle(.secondary).font(.caption2)
                        }
                    }
                    .buttonStyle(.plain)
                }
                Divider()
            }
            HStack(spacing: 0) {
                Button(action: addPerson) {
                    Image(systemName: "person.badge.plus")
                        .frame(width: 16, height: 16)
                }
                .buttonStyle(.plain)
                .help("Add Person")

                Divider()
                    .frame(height: 12)

                Button(action: addTeam) {
                    Image(systemName: "person.3.sequence")
                        .frame(width: 16, height: 16)
                }
                .buttonStyle(.plain)
                .help("Add Team")
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
            )
            Divider()
            Button(action: quitApp) {
                Image(systemName: "power")
                    .frame(width: 16, height: 16)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
            )
            .help("Quit KnowYourTeam")
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .frame(minWidth: 220)
        .task { await loadPeopleIfNeeded() }
        .onAppear {
            // Listen for profile editing state changes
            NotificationCenter.default.addObserver(forName: NSNotification.Name("ProfileEditingStarted"), object: nil, queue: .main) { _ in
                isEditingProfile = true
            }
            NotificationCenter.default.addObserver(forName: NSNotification.Name("ProfileEditingFinished"), object: nil, queue: .main) { _ in
                isEditingProfile = false
            }
        }
    }

    private func loadPeopleIfNeeded() async {
        if personService.people.isEmpty {
            do { _ = try await personService.getAllPeople() } catch { logger.error("Failed to load people: \(error.localizedDescription)") } // explicitly ignoring result
        }
    }

    private func openPerson(_ person: Person) {
        // Post notification to open the person profile in the main app
        NotificationCenter.default.post(name: NSNotification.Name("OpenPersonProfile"), object: person.id)
        activateMainAppWindow()
    }

    private func addPerson() {
        // Post notification to show add person sheet in main app
        NotificationCenter.default.post(name: NSNotification.Name("AddPerson"), object: nil)
        activateMainAppWindow()
    }

    private func addTeam() {
        // Post notification to add a new team in the main app
        NotificationCenter.default.post(name: NSNotification.Name("AddTeam"), object: nil)
        activateMainAppWindow()
    }

    private func activateMainAppWindow() {
        NSApp.activate(ignoringOtherApps: true)
    }

    private func quitApp() {
        NSApp.terminate(nil)
    }

    private func finishEditing() {
        // Post notification to finish editing in the main app
        NotificationCenter.default.post(name: NSNotification.Name("FinishProfileEditing"), object: nil)
        activateMainAppWindow()
    }

    private func cancelEditing() {
        // Post notification to cancel editing in the main app
        NotificationCenter.default.post(name: NSNotification.Name("CancelProfileEditing"), object: nil)
        activateMainAppWindow()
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

// Minimal add team placeholder for quick entry; matches add person functionality.
private struct AddTeamShortcutSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var teamService: TeamService
    @State private var teamName = ""
    @State private var selectedColor: TeamColor = .blue
    @State private var isSaving = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Add Team").font(.headline).textCase(.none)
            TextField("Team Name", text: $teamName)
            HStack(spacing: 8) {
                ForEach(TeamColor.allCases, id: \.self) { color in
                    Button(action: { selectedColor = color }) {
                        Circle()
                            .fill(color.color)
                            .frame(width: 20, height: 20)
                            .overlay(
                                Circle()
                                    .stroke(selectedColor == color ? Color.primary : Color.clear, lineWidth: 2)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.caption)
            }
            HStack {
                Spacer()
                Button("Cancel") { isPresented = false }
                Button("Save") { Task { await save() } }
                    .disabled(teamName.isEmpty || isSaving)
            }
        }
        .padding(DesignTokens.Spacing.xxl)
        .frame(width: 320)
    }

    private func save() async {
        guard !isSaving else { return }
        isSaving = true
        do {
            let team = Team(name: teamName, color: selectedColor)
            teamService.addTeam(team)
            isPresented = false
        } catch {
            errorMessage = error.localizedDescription
        }
        isSaving = false
    }
}
#endif
