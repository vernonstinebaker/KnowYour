import Testing
import Foundation
#if canImport(UIKit)
import UIKit
#endif
@testable import KnowYourCore

@Suite("Sample Data Provider Tests")
struct SampleDataProviderTests {
    
    @Test("Creates correct number of sample people")
    func testCreateSamplePeopleCount() async throws {
        #if DEBUG
        let people = SampleDataProvider.createSamplePeople()
        #expect(people.count == 30)
        #endif
    }
    
    @Test("Sample people have valid data structure")
    func testSamplePeopleDataStructure() async throws {
        #if DEBUG
        let people = SampleDataProvider.createSamplePeople()
        
        for person in people {
            // Verify required fields are not empty
            #expect(!person.firstName.isEmpty)
            #expect(!person.lastName.isEmpty)
            #expect(!person.currentTitle.isEmpty)
            #expect(!person.onboardTitle.isEmpty)
            
            // Verify onboard date is in the past
            #expect(person.onboardDate <= Date())
            
            // Verify display name is set correctly
            #expect(person.displayName == person.firstName)
            
            // Verify full name includes both names
            #expect(person.fullName.contains(person.firstName))
            #expect(person.fullName.contains(person.lastName))
            
            // Verify ID is generated
            #expect(!person.id.uuidString.isEmpty)
        }
        #endif
    }
    
    @Test("Sample people have diverse job titles and experience")
    func testSamplePeopleDiversity() async throws {
        #if DEBUG
        let people = SampleDataProvider.createSamplePeople()
        
        // Collect unique titles to verify diversity
        let currentTitles = Set(people.map { $0.currentTitle })
        let onboardTitles = Set(people.map { $0.onboardTitle })
        
        // Should have multiple different titles
        #expect(currentTitles.count > 10)
        #expect(onboardTitles.count > 5)
        
        // Verify some expected titles exist
        #expect(currentTitles.contains("Senior Software Engineer"))
        #expect(currentTitles.contains("Product Manager"))
        #expect(currentTitles.contains("UX Designer"))
        #endif
    }
    
    @Test("Sample people have realistic tenure distribution")
    func testSamplePeopleTenureDistribution() async throws {
        #if DEBUG
        let people = SampleDataProvider.createSamplePeople()
        
        let tenures = people.map { $0.yearsWithCompany }
        
        // Should have a range of tenures
        let minTenure = tenures.min() ?? 0
        let maxTenure = tenures.max() ?? 0
        
        #expect(minTenure >= 0)
        #expect(maxTenure > 0)
        #expect(maxTenure <= 15) // Reasonable max tenure
        
        // Should have variety in tenure lengths
        let uniqueTenures = Set(tenures)
        #expect(uniqueTenures.count > 5)
        #endif
    }
    
    @Test("Creates correct number of sample teams")
    func testCreateSampleTeamsCount() async throws {
        #if DEBUG
        let teams = await SampleDataProvider.createSampleTeams()
        #expect(teams.count == 5)
        #endif
    }
    
    @Test("Sample teams have valid structure and colors")
    func testSampleTeamsStructure() async throws {
        #if DEBUG
        let teams = SampleDataProvider.createSampleTeams()
        
        let expectedTeams = ["Engineering", "Product", "Design", "Marketing", "Operations"]
        let expectedColors: [TeamColor] = [.blue, .green, .purple, .orange, .red]
        
        for (index, team) in teams.enumerated() {
            // Verify name
            #expect(team.name == expectedTeams[index])
            
            // Verify description exists
            #expect(team.teamDescription?.isEmpty == false)
            
            // Verify color
            #expect(team.color == expectedColors[index])
            
            // Verify ID is generated
            #expect(!team.id.uuidString.isEmpty)
        }
        #endif
    }
    
    @Test("Sample data export distributes people across teams")
    func testSampleDataExportTeamDistribution() async throws {
        #if DEBUG
        let exportData = SampleDataProvider.createSampleDataExport()
        
        // Should have 30 people and 5 teams
        #expect(exportData.people.count == 30)
        #expect(exportData.teams.count == 5)
        
        // Each team should have approximately equal members (30 / 5 = 6)
        for team in exportData.teams {
            #expect(team.memberIds.count == 6)
        }
        
        // All people should be assigned to exactly one team
        let allMemberIds = exportData.teams.flatMap { $0.memberIds }
        #expect(allMemberIds.count == 30)
        #expect(Set(allMemberIds).count == 30) // No duplicates
        #endif
    }
    
    @Test("JSON export produces valid formatted output")
    func testJSONExportFormatting() async throws {
        #if DEBUG
        // Test pretty printed
        let prettyData = try SampleDataProvider.exportSampleDataAsJSON(prettyPrinted: true)
        let prettyString = String(data: prettyData, encoding: .utf8)!
        #expect(prettyString.contains("\n"))
        #expect(prettyString.contains("  "))
        
        // Test compact
        let compactData = try SampleDataProvider.exportSampleDataAsJSON(prettyPrinted: false)
        let compactString = String(data: compactData, encoding: .utf8)!
        #expect(!compactString.contains("\n"))
        
        // Both should be valid JSON
        _ = try JSONSerialization.jsonObject(with: prettyData)
        _ = try JSONSerialization.jsonObject(with: compactData)
        #endif
    }
    
    @Test("File save operation works correctly")
    func testSaveSampleDataToFile() async throws {
        #if DEBUG
        // Create temporary file path
        let tempDir = FileManager.default.temporaryDirectory
        let tempFile = tempDir.appendingPathComponent("test-sample-data-\(UUID().uuidString).json")
        
        // Ensure file doesn't exist initially
        if FileManager.default.fileExists(atPath: tempFile.path) {
            try FileManager.default.removeItem(at: tempFile)
        }
        
        // Save sample data
        try SampleDataProvider.saveSampleDataToFile(filePath: tempFile.path, prettyPrinted: true)
        
        // Verify file was created
        #expect(FileManager.default.fileExists(atPath: tempFile.path))
        
        // Verify file contains valid JSON
        let fileData = try Data(contentsOf: tempFile)
        _ = try JSONSerialization.jsonObject(with: fileData)
        
        // Verify we can decode it back
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let importedData = try decoder.decode(TeamDataExport.self, from: fileData)
        #expect(importedData.people.count == 30)
        #expect(importedData.teams.count == 5)
        
        // Clean up
        try FileManager.default.removeItem(at: tempFile)
        #endif
    }
    
    @Test("Sample data is consistent across multiple calls")
    func testSampleDataConsistency() async throws {
        #if DEBUG
        let people1 = SampleDataProvider.createSamplePeople()
        let people2 = SampleDataProvider.createSamplePeople()
        
        #expect(people1.count == people2.count)
        
        // Verify first few people are identical
        for i in 0..<min(5, people1.count) {
            let p1 = people1[i]
            let p2 = people2[i]
            
            #expect(p1.firstName == p2.firstName)
            #expect(p1.lastName == p2.lastName)
            #expect(p1.currentTitle == p2.currentTitle)
            #expect(p1.onboardTitle == p2.onboardTitle)
        }
        
        let teams1 = await SampleDataProvider.createSampleTeams()
        let teams2 = await SampleDataProvider.createSampleTeams()
        
        #expect(teams1.count == teams2.count)
        
        for i in 0..<teams1.count {
            #expect(teams1[i].name == teams2[i].name)
            #expect(teams1[i].teamDescription == teams2[i].teamDescription)
            #expect(teams1[i].color == teams2[i].color)
        }
        #endif
    }
    
    #if os(iOS)
    @Test("Profile placeholder creation works on iOS")
    func testCreateProfilePlaceholder() async throws {
        #if DEBUG
        let testPerson = Person(
            firstName: "Test",
            lastName: "User",
            currentTitle: "Tester",
            onboardDate: Date(),
            onboardTitle: "Junior Tester"
        )
        
        let placeholderData = await SampleDataProvider.createProfilePlaceholder(for: testPerson)
        #expect(placeholderData != nil)
        #expect(!placeholderData!.isEmpty)
        
        // Verify it's valid image data
        let image = UIImage(data: placeholderData!)
        #expect(image != nil)
        #expect(image!.size.width == 120)
        #expect(image!.size.height == 120)
        #endif
    }
    #endif
}