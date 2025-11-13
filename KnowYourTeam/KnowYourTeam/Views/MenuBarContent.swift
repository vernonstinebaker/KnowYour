#if os(macOS)
import SwiftUI
import KnowYourCore
import os.log

struct MenuBarContent: View {
    @EnvironmentObject private var personService: PersonService
    @EnvironmentObject private var teamService: TeamService
    @EnvironmentObject private var settingsService: SettingsService
    @EnvironmentObject private var commandCenter: CommandCenter
    private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "MenuBar")

    private var recentPeople: [Person] {
        personService.people
            .sorted { $0.lastModifiedDate > $1.lastModifiedDate }
            .prefix(5)
            .map { $0 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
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
            Button("Add Person…") { addPerson() }
                .buttonStyle(.plain)
            Button("Add Team…") { addTeam() }
                .buttonStyle(.plain)
            Divider()
            Button("Quit KnowYourTeam") { quitApp() }
                .buttonStyle(.plain)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .frame(minWidth: 220)
        .task { await loadPeopleIfNeeded() }
    }

    private func loadPeopleIfNeeded() async {
        if personService.people.isEmpty {
            do { _ = try await personService.getAllPeople() } catch { logger.error("Failed to load people: \(error.localizedDescription)") } // explicitly ignoring result
        }
    }

    private func openPerson(_ person: Person) {
        // Send command to open the person profile in the main app
        commandCenter.send(.openPerson(id: person.id))
        activateMainAppWindow()
    }

    private func addPerson() {
        // Send command to show add person sheet in main app
        commandCenter.send(.addPerson)
        activateMainAppWindow()
    }

    private func addTeam() {
        // Send command to add a new team in the main app
        commandCenter.send(.addTeam)
        activateMainAppWindow()
    }

    private func activateMainAppWindow() {
        NSApp.activate(ignoringOtherApps: true)
    }

    private func quitApp() {
        NSApp.terminate(nil)
    }
}
#endif
