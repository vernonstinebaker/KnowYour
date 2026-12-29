import Foundation
@testable import KnowYourCore
import Testing

@Suite("Sample Data Export Tests")
struct SampleDataExportTests {
    @Test("Can create sample data export")
    func testCreateSampleDataExport() throws {
        #if DEBUG
            let exportData = SampleDataProvider.createSampleDataExport()

            // Verify export structure
            #expect(exportData.people.count == 30)
            #expect(exportData.teams.count == 5)
            #expect(exportData.version == "2.0")
            #expect(exportData.exportDate <= Date())

            // Verify people have required fields
            let firstPerson = try #require(exportData.people.first)
            #expect(!firstPerson.firstName.isEmpty)
            #expect(!firstPerson.lastName.isEmpty)
            #expect(!firstPerson.currentTitle.isEmpty)
            #expect(!firstPerson.onboardTitle.isEmpty)

            // Verify teams have members
            let engineeringTeam = try #require(exportData.teams.first { $0.name == "Engineering" })
            #expect(exportData.teamMemberships.filter { $0.teamId == engineeringTeam.id }
                .count == 6) // 30 people / 5 teams = 6 per team
        #endif
    }

    @Test("Can export sample data as JSON")
    func testExportSampleDataAsJSON() throws {
        #if DEBUG
            let jsonData = try SampleDataProvider.exportSampleDataAsJSON()

            // Verify it's valid JSON
            let jsonObject = try JSONSerialization.jsonObject(with: jsonData)
            #expect(jsonObject is [String: Any])

            // Verify we can decode it back
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let importedData = try decoder.decode(TeamDataExport.self, from: jsonData)

            #expect(importedData.people.count == 30)
            #expect(importedData.teams.count == 5)
        #endif
    }

    @Test("PersonDTO round-trip conversion")
    func personDTORoundTrip() throws {
        #if DEBUG
            let originalPeople = SampleDataProvider.createSamplePeople()
            let firstPerson = try #require(originalPeople.first)

            // Convert to DTO and back
            let dto = PersonDTO(model: firstPerson)
            let convertedPerson = dto.toModel()

            // Verify essential fields match
            #expect(convertedPerson.id == firstPerson.id)
            #expect(convertedPerson.firstName == firstPerson.firstName)
            #expect(convertedPerson.lastName == firstPerson.lastName)
            #expect(convertedPerson.currentTitle == firstPerson.currentTitle)
            #expect(convertedPerson.onboardTitle == firstPerson.onboardTitle)
            #expect(convertedPerson.onboardDate.timeIntervalSince1970 == firstPerson.onboardDate.timeIntervalSince1970)
        #endif
    }

    @Test("JSON export-import round-trip")
    func jSONRoundTrip() throws {
        #if DEBUG
            let originalExport = SampleDataProvider.createSampleDataExport()

            // Export to JSON
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = .prettyPrinted
            let jsonData = try encoder.encode(originalExport)

            // Import from JSON
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let importedExport = try decoder.decode(TeamDataExport.self, from: jsonData)

            // Verify round-trip preserved data
            #expect(importedExport.people.count == originalExport.people.count)
            #expect(importedExport.teams.count == originalExport.teams.count)
            #expect(importedExport.version == originalExport.version)

            // Verify specific person data
            let originalFirstPerson = try #require(originalExport.people.first)
            let importedFirstPerson = try #require(importedExport.people
                .first(where: { $0.id == originalFirstPerson.id }))
            #expect(importedFirstPerson.firstName == originalFirstPerson.firstName)
            #expect(importedFirstPerson.lastName == originalFirstPerson.lastName)
            #expect(importedFirstPerson.currentTitle == originalFirstPerson.currentTitle)
            #expect(importedFirstPerson.customFields.count == originalFirstPerson.customFields.count)
        #endif
    }
}
