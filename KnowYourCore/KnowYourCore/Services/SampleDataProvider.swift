import Foundation
import SwiftUI

#if DEBUG
    /// Provides sample data for development and testing purposes
    public class SampleDataProvider {
        /// Loads profile image data from a given file path
        private static func loadImageData(from filePath: String) -> Data? {
            guard FileManager.default.fileExists(atPath: filePath) else { return nil }
            return try? Data(contentsOf: URL(fileURLWithPath: filePath))
        }

        /// Gets the path to a headshot image by index
        private static func headshotPath(for index: Int) -> String? {
            // Path to the KnowYourTeam test resources
            let baseDir = "/Volumes/X9Pro/Local/Programming/Swift/KnowYour/KnowYourTeam/KnowYourTeamTests/headshots/headshots"
            let filename = String(format: "headshot_%03d.jpg", (index % 48) + 1) // Cycle through available images
            return "\(baseDir)/\(filename)"
        }

        /// Creates 30 comprehensive sample people with realistic data
        public static func createSamplePeople() -> [Person] {
            let sampleData: [(String, String, String, String, Int)] = [
                // Engineering Team
                ("Sarah", "Chen", "Senior Software Engineer", "Software Engineer", 3),
                ("Michael", "Rodriguez", "DevOps Manager", "DevOps Engineer", 15),
                ("Emily", "Johnson", "Full Stack Developer", "Junior Developer", 27),
                ("David", "Kim", "Principal Engineer", "Senior Engineer", 39),
                ("Rachel", "Thompson", "Frontend Developer", "Developer", 51),
                ("James", "Wilson", "Backend Developer", "Developer", 63),

                // Product Team
                ("Lisa", "Anderson", "Senior Product Manager", "Product Manager", 7),
                ("Kevin", "Brown", "Product Owner", "Associate PM", 4),
                ("Amanda", "Garcia", "Product Analyst", "Business Analyst", 2),
                ("Ryan", "Davis", "VP of Product", "Product Manager", 10),
                ("Jessica", "Miller", "Technical Product Manager", "PM", 6),
                ("Alex", "Martinez", "Product Designer", "UX Designer", 5),

                // Design Team
                ("Sophie", "Taylor", "Head of Design", "Senior Designer", 11),
                ("Daniel", "Lee", "UX Designer", "Designer", 4),
                ("Maya", "Patel", "Visual Designer", "Graphic Designer", 3),
                ("Chris", "Moore", "Design Systems Lead", "UX Designer", 8),
                ("Anna", "White", "User Researcher", "UX Researcher", 6),
                ("Jordan", "Jackson", "Motion Designer", "Designer", 5),

                // Marketing Team
                ("Nicole", "Harris", "Marketing Director", "Marketing Manager", 9),
                ("Tyler", "Clark", "Content Marketing Manager", "Content Writer", 4),
                ("Samantha", "Lewis", "Social Media Manager", "Marketing Coordinator", 3),
                ("Andrew", "Walker", "Growth Marketing Lead", "Marketing Analyst", 6),
                ("Megan", "Hall", "Brand Manager", "Marketing Associate", 5),
                ("Brandon", "Young", "Performance Marketing Specialist", "Digital Marketer", 4),

                // Operations Team
                ("Jennifer", "Allen", "Head of Operations", "Operations Manager", 12),
                ("Steven", "King", "HR Business Partner", "HR Coordinator", 7),
                ("Lauren", "Scott", "Finance Manager", "Financial Analyst", 8),
                ("Matthew", "Green", "Customer Success Manager", "Account Manager", 5),
                ("Ashley", "Adams", "Executive Assistant", "Assistant", 6),
                ("Joshua", "Baker", "IT Support Specialist", "IT Technician", 4)
            ]

            return sampleData.enumerated().map { index, sampleItem in
                let (firstName, lastName, currentTitle, onboardTitle, monthsAgo) = sampleItem
                let onboardDate = Calendar.current.date(byAdding: .month, value: -monthsAgo, to: Date()) ?? Date()

                // Load real headshot image for this person
                let profileImageData: Data?
                if
                    let imagePath = headshotPath(for: index),
                    let imageData = loadImageData(from: imagePath)
                {
                    profileImageData = imageData
                } else {
                    // Fallback to placeholder if image loading fails
                    #if os(iOS)
                        profileImageData = createProfilePlaceholder(for: Person(
                            firstName: firstName,
                            lastName: lastName,
                            currentTitle: currentTitle,
                            onboardDate: onboardDate,
                            onboardTitle: onboardTitle
                        ))
                    #else
                        profileImageData = nil
                    #endif
                }

                return Person(
                    firstName: firstName,
                    lastName: lastName,
                    currentTitle: currentTitle,
                    onboardDate: onboardDate,
                    onboardTitle: onboardTitle,
                    profileImageData: profileImageData
                )
            }
        }

        /// Creates sample teams with descriptions and colors
        public static func createSampleTeams() -> [Team] {
            [
                Team(
                    name: "Engineering",
                    teamDescription: "Software development and technical innovation",
                    color: .blue
                ),
                Team(name: "Product", teamDescription: "Product strategy and user experience", color: .green),
                Team(name: "Design", teamDescription: "Creative design and brand experience", color: .purple),
                Team(name: "Marketing", teamDescription: "Growth, marketing, and customer acquisition", color: .orange),
                Team(name: "Operations", teamDescription: "Business operations and support", color: .red)
            ]
        }

        /// Creates exportable sample data structure
        public static func createSampleDataExport() -> TeamDataExport {
            #if DEBUG
                let people = createSamplePeople()
                let teams = createSampleTeams()

                // Convert to DTOs
                let personDTOs = people.map { PersonDTO(model: $0) }
                let teamDTOs = teams.map { TeamDTO(model: $0) }

                // Create membership history (distribute people across teams)
                var memberships: [TeamMembershipDTO] = []
                for (index, person) in people.enumerated() {
                    let teamIndex = index % teams.count
                    let membership = TeamMembershipDTO(personId: person.id, teamId: teams[teamIndex].id)
                    memberships.append(membership)
                }

                return TeamDataExport(
                    people: personDTOs,
                    teams: teamDTOs,
                    teamMemberships: memberships
                )
            #else
                return TeamDataExport(people: [], teams: [])
            #endif
        }

        /// Exports sample data as JSON
        public static func exportSampleDataAsJSON(prettyPrinted: Bool = true) throws -> Data {
            let exportData = createSampleDataExport()
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            if prettyPrinted {
                encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            }
            return try encoder.encode(exportData)
        }

        /// Saves sample data export to file
        public static func saveSampleDataToFile(filePath: String, prettyPrinted: Bool = true) throws {
            let jsonData = try exportSampleDataAsJSON(prettyPrinted: prettyPrinted)
            let fileURL = URL(fileURLWithPath: filePath)
            let directoryURL = fileURL.deletingLastPathComponent()

            // Create directory if it doesn't exist, ignore if it already exists
            try FileManager.default.createDirectory(
                at: directoryURL,
                withIntermediateDirectories: true,
                attributes: nil
            )

            // Remove existing file if it exists
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.removeItem(at: fileURL)
            }

            try jsonData.write(to: fileURL)
        }

        #if os(iOS)
            /// Creates a gray square placeholder image with head icon for a person
            public static func createProfilePlaceholder(for person: Person) -> Data? {
                let size = CGSize(width: 120, height: 120)
                let rendererFormat = UIGraphicsImageRendererFormat()
                rendererFormat.scale = 1
                let renderer = UIGraphicsImageRenderer(size: size, format: rendererFormat)

                let image = renderer.image { context in
                    // Draw gray square background
                    UIColor.systemGray4.setFill()
                    context.cgContext.fill(CGRect(origin: .zero, size: size))

                    // Draw person head icon using SF Symbol
                    let iconSize: CGFloat = 60
                    let iconRect = CGRect(
                        x: (size.width - iconSize) / 2,
                        y: (size.height - iconSize) / 2,
                        width: iconSize,
                        height: iconSize
                    )

                    // Create person.fill SF Symbol
                    let symbolConfig = UIImage.SymbolConfiguration(pointSize: iconSize, weight: .medium)
                    if let personIcon = UIImage(systemName: "person.fill", withConfiguration: symbolConfig) {
                        UIColor.systemGray2.setFill()
                        personIcon.draw(in: iconRect, blendMode: .normal, alpha: 1.0)
                    }
                }

                return image.pngData()
            }
        #endif
    }
#endif
