import CoreGraphics
import Foundation
import KnowYourCore
import SwiftData
#if os(macOS)
    import AppKit
#else
    import UIKit
#endif

/// Deterministic, privacy-safe synthetic golden fixtures for screenshots and QA.
/// Activated solely by the `-GoldenFixtures` launch argument using an in-memory store.
@MainActor
enum GoldenFixtureSeeder {
    static let launchArgument = "-GoldenFixtures"

    static func seedIfNeeded(
        container: ModelContainer,
        personService: PersonService,
        teamService: TeamService,
        settingsService: SettingsService
    ) async {
        guard
            ProcessInfo.processInfo.arguments.contains(launchArgument), personService.people.isEmpty,
            teamService.teams.isEmpty else { return }

        let calendar = Calendar.current
        let now = Date()

        func dateOffset(years: Int = 0, months: Int = 0, days: Int = 0) -> Date {
            calendar.date(byAdding: DateComponents(year: years, month: months, day: days), to: now) ?? now
        }

        // Seed teams
        let platformTeam = teamService.addTeam(
            Team(name: "Core Platform", teamDescription: "Reliability, storage, and client frameworks", color: .blue)
        )
        let designTeam = teamService.addTeam(
            Team(name: "Product Design", teamDescription: "Interaction systems and accessibility", color: .teal)
        )
        let researchTeam = teamService.addTeam(
            Team(name: "Field Research", teamDescription: "Customer interviews and usability studies", color: .indigo)
        )
        let leadershipTeam = teamService.addTeam(
            Team(name: "Leadership", teamDescription: "Org health and cross-team planning", color: .purple)
        )

        // Seed an archived team so Archived Teams view has realistic state
        let archivedTeam = teamService.addTeam(
            Team(name: "Legacy Mobile", teamDescription: "Sunset after unified multiplatform release", color: .orange)
        )
        teamService.softDeleteTeam(id: archivedTeam.id)

        struct SeedPerson {
            let first: String
            let last: String
            let preferred: String?
            let title: String
            let onboardYearsAgo: Int
            let birthdayOffsetDays: Int
            let colors: (RGB, RGB)
            let teams: [Team]
            let interests: [(String, String)]
            let relationships: [(RelationshipType, String, String?)]
            let activities: [(Int, String)]
            let company: String
        }

        let specs: [SeedPerson] = [
            SeedPerson(
                first: "Maya", last: "Chen", preferred: nil,
                title: "Principal Engineer", onboardYearsAgo: 4, birthdayOffsetDays: 5,
                colors: (RGB(0.16, 0.36, 0.64), RGB(0.12, 0.56, 0.68)),
                teams: [platformTeam, leadershipTeam],
                interests: [("Pour-over coffee", "Light-roast Ethiopian"), ("Trail running", "Coastal loops")],
                relationships: [(.spouse, "Daniel", nil), (.daughter, "Lina", nil)],
                activities: [
                    (-4, "Reviewed storage migration plan and milestone checklist"),
                    (-21, "Presented architecture retrospective to engineering")
                ],
                company: "Northwind Labs"
            ),
            SeedPerson(
                first: "Liam", last: "Patel", preferred: nil,
                title: "Staff Design Lead", onboardYearsAgo: 3, birthdayOffsetDays: 19,
                colors: (RGB(0.09, 0.44, 0.49), RGB(0.18, 0.65, 0.58)),
                teams: [designTeam, leadershipTeam],
                interests: [("Analog film", "35mm street photography"), ("Cycling", "Gravel climbs")],
                relationships: [(.partner, "Nora", nil)],
                activities: [(-2, "Walked through dark-mode contrast audit"), (-14, "Facilitated onboarding workshop")],
                company: "Northwind Labs"
            ),
            SeedPerson(
                first: "Sofia", last: "Navarro", preferred: nil,
                title: "iOS Systems Engineer", onboardYearsAgo: 2, birthdayOffsetDays: 42,
                colors: (RGB(0.28, 0.27, 0.62), RGB(0.42, 0.46, 0.80)),
                teams: [platformTeam],
                interests: [("Bouldering", "V4 indoor routes"), ("Ceramics", "Wheel-thrown mugs")],
                relationships: [(.sibling, "Mateo", nil)],
                activities: [(-6, "Paired on accessibility focus order and VoiceOver labels")],
                company: "Northwind Labs"
            ),
            SeedPerson(
                first: "Noah", last: "Brooks", preferred: nil,
                title: "User Researcher", onboardYearsAgo: 1, birthdayOffsetDays: 63,
                colors: (RGB(0.18, 0.34, 0.52), RGB(0.32, 0.54, 0.72)),
                teams: [researchTeam],
                interests: [("Sourdough", "Weekend country loaves"), ("Jazz vinyl", "Blue Note pressings")],
                relationships: [(.spouse, "Claire", nil), (.son, "Theo", nil)],
                activities: [(-9, "Synthesized Q4 usability study findings")],
                company: "Northwind Labs"
            ),
            SeedPerson(
                first: "Priya", last: "Raman", preferred: nil,
                title: "Engineering Manager", onboardYearsAgo: 5, birthdayOffsetDays: 12,
                colors: (RGB(0.35, 0.23, 0.54), RGB(0.57, 0.34, 0.68)),
                teams: [platformTeam, leadershipTeam],
                interests: [("Botany", "Balcony citrus trees"), ("Sci-fi novels", "Short story collections")],
                relationships: [(.spouse, "Arjun", nil)],
                activities: [(-1, "Q1 mentoring sync and career growth check-in")],
                company: "Northwind Labs"
            ),
            SeedPerson(
                first: "Ethan", last: "Morales", preferred: nil,
                title: "Product Designer", onboardYearsAgo: 2, birthdayOffsetDays: 88,
                colors: (RGB(0.12, 0.41, 0.56), RGB(0.20, 0.62, 0.76)),
                teams: [designTeam, researchTeam],
                interests: [("Woodworking", "Hand-cut dovetails"), ("Matcha", "Ceremonial grade")],
                relationships: [(.parent, "Elena", nil)],
                activities: [(-11, "Delivered refreshed empty states and settings prototype")],
                company: "Northwind Labs"
            ),
            SeedPerson(
                first: "Hannah", last: "Kim", preferred: nil,
                title: "Research Operations", onboardYearsAgo: 1, birthdayOffsetDays: 29,
                colors: (RGB(0.56, 0.30, 0.34), RGB(0.76, 0.46, 0.40)),
                teams: [researchTeam],
                interests: [("Marathon prep", "Half-marathon pacing"), ("Korean cooking", "Ferments")],
                relationships: [(.sibling, "Jiwon", nil)],
                activities: [(-5, "Coordinated participant calendar for design sprint")],
                company: "Northwind Labs"
            ),
            SeedPerson(
                first: "Owen", last: "Gallagher", preferred: nil,
                title: "Platform Architect", onboardYearsAgo: 6, birthdayOffsetDays: 105,
                colors: (RGB(0.14, 0.31, 0.44), RGB(0.22, 0.49, 0.56)),
                teams: [platformTeam],
                interests: [("Kayaking", "Calm estuary paddles"), ("History books", "Maritime maps")],
                relationships: [(.spouse, "Maeve", nil)],
                activities: [(-16, "Audited strict concurrency boundaries")],
                company: "Northwind Labs"
            )
        ]

        for spec in specs {
            let onboard = calendar.startOfDay(for: dateOffset(years: -spec.onboardYearsAgo, months: -2))
            let birthday = calendar.startOfDay(for: dateOffset(years: -31, days: spec.birthdayOffsetDays))
            let initials = "\(spec.first.prefix(1))\(spec.last.prefix(1))"
            let avatarData = renderAvatarJPEG(initials: initials, top: spec.colors.0, bottom: spec.colors.1)

            let person = Person(
                firstName: spec.first,
                lastName: spec.last,
                preferredName: spec.preferred,
                currentTitle: spec.title,
                onboardDate: onboard,
                onboardTitle: spec.title,
                birthday: birthday,
                profileImageData: avatarData
            )

            let company = EmploymentCompany(
                companyName: spec.company,
                startDate: onboard,
                isCurrent: true,
                roles: [],
                person: person
            )
            let role = EmploymentRole(title: spec.title, startDate: onboard, company: company)
            company.roles.append(role)
            person.employmentHistory.append(company)

            for (name, detail) in spec.interests {
                person.interests.append(Interest(name: name, detail: detail, person: person))
            }

            for (relType, relName, custom) in spec.relationships {
                let relYearsAgo: Int = switch relType {
                case .parent: -58
                case .son, .daughter: -6
                case .spouse, .partner: -30
                case .sibling: -28
                case .other: -31
                }
                person.relationships.append(
                    Relationship(
                        type: relType,
                        name: relName,
                        customLabel: custom,
                        birthday: calendar.startOfDay(for: dateOffset(years: relYearsAgo, days: 40)),
                        anniversary: relType.supportsAnniversary
                            ? calendar.startOfDay(for: dateOffset(years: -5))
                            : nil,
                        person: person
                    )
                )
            }

            for (offsetDays, note) in spec.activities {
                person.activities.append(
                    Activity(
                        startDate: calendar.startOfDay(for: dateOffset(days: offsetDays)),
                        notes: note,
                        person: person
                    )
                )
            }

            try? await personService.savePerson(person)

            for team in spec.teams {
                try? teamService.addPersonToTeam(personId: person.id, teamId: team.id)
            }
        }

        // Historical closed membership for realistic analytics
        if let first = personService.people.first {
            let historical = TeamMembership(
                personId: first.id,
                teamId: designTeam.id,
                startDate: dateOffset(years: -3),
                endDate: dateOffset(years: -2, months: -3),
                team: designTeam
            )
            container.mainContext.insert(historical)
            try? container.mainContext.save()
        }

        // Reset selection to All Teams
        teamService.selectTeam(id: nil)

        // Seed realistic quiet hours
        try? await settingsService.updateQuietHoursRanges([
            QuietHoursRange(
                startHour: 22,
                startMinute: 0,
                endHour: 8,
                endMinute: 0,
                isEnabled: true,
                label: "Overnight Quiet Hours"
            ),
            QuietHoursRange(
                startHour: 12,
                startMinute: 30,
                endHour: 13,
                endMinute: 30,
                isEnabled: false,
                label: "Lunch Break"
            )
        ])
    }

    private struct RGB {
        let r: CGFloat
        let g: CGFloat
        let b: CGFloat
        init(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) {
            self.r = r
            self.g = g
            self.b = b
        }
    }

    private static func renderAvatarJPEG(initials: String, top: RGB, bottom: RGB) -> Data? {
        let width = 360
        let height = 440
        let cs = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: cs,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }

        let topColor = CGColor(colorSpace: cs, components: [top.r, top.g, top.b, 1.0])
        let bottomColor = CGColor(colorSpace: cs, components: [bottom.r, bottom.g, bottom.b, 1.0])
        if
            let topColor, let bottomColor,
            let grad = CGGradient(colorsSpace: cs, colors: [topColor, bottomColor] as CFArray, locations: [0, 1])
        {
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: 0, y: CGFloat(height)),
                end: CGPoint(x: CGFloat(width), y: 0),
                options: []
            )
        }

        // Subtle luminous top glow
        if
            let glowColor = CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.22]),
            let clearColor = CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.0]),
            let glow = CGGradient(colorsSpace: cs, colors: [glowColor, clearColor] as CFArray, locations: [0, 1])
        {
            let center = CGPoint(x: CGFloat(width) * 0.5, y: CGFloat(height) * 0.66)
            ctx.drawRadialGradient(
                glow,
                startCenter: center,
                startRadius: 12,
                endCenter: center,
                endRadius: 230,
                options: []
            )
        }

        // Centered initials drawn via AppKit or UIKit (no inner ring so portrait cards stay clean)
        guard let cgImage = ctx.makeImage() else { return nil }
        #if os(macOS)
            let img = NSImage(cgImage: cgImage, size: NSSize(width: width, height: height))
            img.lockFocus()
            let font = NSFont.systemFont(ofSize: 92, weight: .bold)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor.white.withAlphaComponent(0.92),
                .kern: 2.0
            ]
            let attrStr = NSAttributedString(string: initials, attributes: attrs)
            let textSize = attrStr.size()
            attrStr.draw(at: NSPoint(x: (CGFloat(width) - textSize.width) / 2, y: 268 - textSize.height / 2))
            img.unlockFocus()
            guard let tiff = img.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff) else { return nil }
            return rep.representation(using: .jpeg, properties: [.compressionFactor: 0.90])
        #else
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height))
            let rendered = renderer.image { _ in
                UIImage(cgImage: cgImage).draw(in: CGRect(x: 0, y: 0, width: width, height: height))
                let font = UIFont.systemFont(ofSize: 92, weight: .bold)
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: UIColor.white.withAlphaComponent(0.92),
                    .kern: 2.0
                ]
                let attrStr = NSAttributedString(string: initials, attributes: attrs)
                let textSize = attrStr.size()
                let origin = CGPoint(
                    x: (CGFloat(width) - textSize.width) / 2,
                    y: CGFloat(height) - 268 - textSize.height / 2
                )
                attrStr.draw(at: origin)
            }
            return rendered.jpegData(compressionQuality: 0.90)
        #endif
    }
}
