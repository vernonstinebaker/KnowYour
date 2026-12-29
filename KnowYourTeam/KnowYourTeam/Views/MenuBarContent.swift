#if os(macOS)
    import KnowYourCore
    import os.log
    import SwiftUI

    struct MenuBarContent: View {
        @Environment(PersonService.self) private var personService
        @Environment(TeamService.self) private var teamService
        @Environment(SettingsService.self) private var settingsService
        @Environment(CommandCenter.self) private var commandCenter
        @Environment(\.openWindow) private var openWindow
        private let logger = Logger(subsystem: "plus.agility.KnowYourTeam", category: "MenuBar")

        private var recentPeople: [Person] {
            Array(personService.people.sorted { $0.lastModifiedDate > $1.lastModifiedDate }.prefix(5))
        }

        var body: some View {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label("KnowYourTeam", systemImage: "person.3.sequence.fill")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                    Spacer()
                    Text("\(personService.people.count)")
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .padding(.bottom, 4)

                Divider()

                if !recentPeople.isEmpty {
                    Text("RECENT PEOPLE")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.tertiary)
                        .tracking(0.55)
                        .padding(.top, 2)

                    ForEach(recentPeople) { person in
                        Button {
                            openPerson(person)
                        } label: {
                            HStack(spacing: 8) {
                                if let img = person.profileImage {
                                    img.resizable().scaledToFill()
                                        .frame(width: 22, height: 22)
                                        .clipShape(Circle())
                                } else {
                                    Circle()
                                        .fill(Color.accentColor.opacity(0.18))
                                        .frame(width: 22, height: 22)
                                        .overlay(
                                            Text(person.initials)
                                                .font(.system(size: 9, weight: .bold))
                                                .foregroundStyle(Color.accentColor)
                                        )
                                }
                                VStack(alignment: .leading, spacing: 0) {
                                    Text(person.displayName)
                                        .font(.system(size: 12, weight: .medium))
                                        .lineLimit(1)
                                    Text(person.currentTitle)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 3)
                            .padding(.horizontal, 6)
                            .contentShape(RoundedRectangle(cornerRadius: 6))
                        }
                        .buttonStyle(.plain)
                    }

                    Divider()
                }

                MenuBarActionRow(title: "Add Person…", systemImage: "person.badge.plus") {
                    commandCenter.send(.addPerson)
                    activateMainAppWindow()
                }

                MenuBarActionRow(title: "Add Team…", systemImage: "person.3.sequence") {
                    commandCenter.send(.addTeam)
                    activateMainAppWindow()
                }

                MenuBarActionRow(title: "Manage Teams", systemImage: "square.grid.2x2") {
                    commandCenter.send(.manageTeams)
                    activateMainAppWindow()
                }

                MenuBarActionRow(title: "Settings…", systemImage: "gearshape") {
                    commandCenter.send(.settings)
                    activateMainAppWindow()
                }

                Divider()

                MenuBarActionRow(title: "Quit KnowYourTeam", systemImage: "power") {
                    NSApp.terminate(nil)
                }
            }
            .padding(12)
            .frame(minWidth: 250)
            .task { await loadPeopleIfNeeded() }
        }

        private func loadPeopleIfNeeded() async {
            guard personService.people.isEmpty else { return }
            do {
                _ = try await personService.getAllPeople()
            } catch {
                logger.error("Failed to load people: \(error.localizedDescription)")
            }
        }

        private func openPerson(_ person: Person) {
            commandCenter.send(.openPerson(id: person.id))
            activateMainAppWindow()
        }

        private func activateMainAppWindow() {
            NSApp.activate(ignoringOtherApps: true)
            if NSApp.windows.filter({ $0.canBecomeMain && $0.isVisible }).isEmpty {
                openWindow(id: "main")
            }
        }
    }

    private struct MenuBarActionRow: View {
        let title: String
        let systemImage: String
        let action: () -> Void
        @State private var isHovered = false

        var body: some View {
            Button(action: action) {
                Label(title, systemImage: systemImage)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(isHovered ? Color.primary.opacity(0.08) : Color.clear)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)
            .onHover { isHovered = $0 }
        }
    }
#endif
