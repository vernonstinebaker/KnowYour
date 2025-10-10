import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@Suite("Data Corruption Tests")
struct DataCorruptionTests {
    
    // MARK: - Helper Methods
    
    @MainActor
    private func makeServices() async throws -> (PersonService, TeamService, SettingsService, DataExportService) {
        let container = try await TestModelContainerFactory.make()
        let persistence = await SwiftDataPersistenceService(container: container)
        let personService = await PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = await SettingsService(persistenceService: persistence)
        let exportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
        return (personService, teamService, settingsService, exportService)
    }
    
    // MARK: - JSON Corruption Tests
    
    @Test("Handle completely invalid JSON") @MainActor
    func testCompletelyInvalidJSON() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        let invalidJSON = "this is not json at all".data(using: .utf8)!
        
        do {
            _ = try await exportService.importFromJSON(invalidJSON)
            Issue.record("Expected JSON parsing error")
        } catch is DecodingError {
            // Expected: JSONDecoder should throw DecodingError
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
    
    @Test("Handle malformed JSON structure") @MainActor  
    func testMalformedJSONStructure() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        let malformedJSON = """
        {
            "people": "this should be an array",
            "teams": 42,
            "settings": []
        }
        """.data(using: .utf8)!
        
        do {
            _ = try await exportService.importFromJSON(malformedJSON)
            Issue.record("Expected JSON structure error")
        } catch is DecodingError {
            // Expected: Wrong types should cause DecodingError
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
    
    @Test("Handle JSON with missing required fields") @MainActor
    func testJSONMissingRequiredFields() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        let incompleteJSON = """
        {
            "people": [
                {
                    "id": "550e8400-e29b-41d4-a716-446655440000",
                    "firstName": "John"
                    // Missing lastName, currentTitle, onboardDate, onboardTitle
                }
            ],
            "teams": [],
            "settings": null
        }
        """.data(using: .utf8)!
        
        do {
            _ = try await exportService.importFromJSON(incompleteJSON)
            Issue.record("Expected missing field error")
        } catch is DecodingError {
            // Expected: Missing required fields should cause DecodingError
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
    
    @Test("Handle JSON with invalid UUID format") @MainActor
    func testJSONInvalidUUIDs() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        let invalidUUIDJSON = """
        {
            "people": [
                {
                    "id": "not-a-valid-uuid",
                    "firstName": "John",
                    "lastName": "Doe", 
                    "currentTitle": "Developer",
                    "onboardDate": "2024-01-01T00:00:00Z",
                    "onboardTitle": "Junior Developer"
                }
            ],
            "teams": [],
            "settings": null
        }
        """.data(using: .utf8)!
        
        do {
            _ = try await exportService.importFromJSON(invalidUUIDJSON)
            Issue.record("Expected UUID format error")
        } catch is DecodingError {
            // Expected: Invalid UUID format should cause DecodingError
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
    
    @Test("Handle JSON with invalid date format") @MainActor
    func testJSONInvalidDateFormat() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        let invalidDateJSON = """
        {
            "people": [
                {
                    "id": "550e8400-e29b-41d4-a716-446655440000",
                    "firstName": "John",
                    "lastName": "Doe",
                    "currentTitle": "Developer", 
                    "onboardDate": "not a date",
                    "onboardTitle": "Junior Developer"
                }
            ],
            "teams": [],
            "settings": null
        }
        """.data(using: .utf8)!
        
        do {
            _ = try await exportService.importFromJSON(invalidDateJSON)  
            Issue.record("Expected date format error")
        } catch is DecodingError {
            // Expected: Invalid date format should cause DecodingError
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
    
    // MARK: - Data Validation Tests
    
    @Test("Handle team with invalid color") @MainActor
    func testTeamInvalidColor() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        let invalidColorJSON = """
        {
            "people": [],
            "teams": [
                {
                    "id": "550e8400-e29b-41d4-a716-446655440000",
                    "name": "Test Team",
                    "description": null,
                    "color": "invalidcolor",
                    "createdDate": "2024-01-01T00:00:00Z",
                    "isDeleted": false,
                    "deletedDate": null,
                    "memberIds": []
                }
            ],
            "settings": null
        }
        """.data(using: .utf8)!
        
        do {
            _ = try await exportService.importFromJSON(invalidColorJSON)
            Issue.record("Expected invalid color error")
        } catch is DecodingError {
            // Expected: Invalid color should cause DecodingError
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
    
    @Test("Handle person with extreme string lengths") @MainActor  
    func testPersonExtremeStringLengths() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        let extremeString = String(repeating: "a", count: 10000)
        
        let extremeStringJSON = """
        {
            "people": [
                {
                    "id": "550e8400-e29b-41d4-a716-446655440000",
                    "firstName": "\(extremeString)",
                    "lastName": "\(extremeString)",
                    "currentTitle": "\(extremeString)",
                    "onboardDate": "2024-01-01T00:00:00Z",
                    "onboardTitle": "\(extremeString)"
                }
            ],
            "teams": [],
            "settings": null
        }
        """.data(using: .utf8)!
        
        // This should actually succeed - we don't limit string lengths
        do {
            let result = try await exportService.importFromJSON(extremeStringJSON)
            #expect(result.people.count == 1)
            #expect(result.people.first?.firstName == extremeString)
        } catch {
            Issue.record("Unexpected error with extreme string lengths: \(error)")
        }
    }
    
    @Test("Handle circular team membership references") @MainActor
    func testCircularTeamMembershipReferences() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        let personId = UUID()
        let teamId = UUID()
        
        let circularJSON = """
        {
            "people": [
                {
                    "id": "\(personId.uuidString)",
                    "firstName": "John",
                    "lastName": "Doe",
                    "currentTitle": "Developer",
                    "onboardDate": "2024-01-01T00:00:00Z", 
                    "onboardTitle": "Junior Developer"
                }
            ],
            "teams": [
                {
                    "id": "\(teamId.uuidString)",
                    "name": "Test Team",
                    "description": null,
                    "color": "blue",
                    "createdDate": "2024-01-01T00:00:00Z",
                    "isDeleted": false,
                    "deletedDate": null,
                    "memberIds": ["\(personId.uuidString)"]
                }
            ],
            "settings": null
        }
        """.data(using: .utf8)!
        
        // This should succeed - this is a valid relationship pattern
        do {
            let result = try await exportService.importFromJSON(circularJSON)
            #expect(result.people.count == 1)
            #expect(result.teams.count == 1)
            #expect(result.teams.first?.memberIds.contains(personId) == true)
        } catch {
            Issue.record("Unexpected error with valid team membership: \(error)")
        }
    }
    
    // MARK: - Settings Corruption Tests
    
    @Test("Handle corrupted notification settings") @MainActor
    func testCorruptedNotificationSettings() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        let corruptedSettingsJSON = """
        {
            "people": [],
            "teams": [],
            "settings": {
                "biographicalDisplay": {
                    "showBirthday": true,
                    "showAnniversary": true
                },
                "notificationSettings": {
                    "enabledCategories": ["invalid_category"],
                    "reminderTiming": {
                        "birthdays": "invalid_timing"
                    },
                    "quietHoursRanges": "not an array"
                }
            }
        }
        """.data(using: .utf8)!
        
        do {
            _ = try await exportService.importFromJSON(corruptedSettingsJSON)
            Issue.record("Expected settings corruption error")
        } catch is DecodingError {
            // Expected: Invalid settings structure should cause DecodingError
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
    
    // MARK: - Large Data Corruption Tests
    
    @Test("Handle oversized JSON payload") @MainActor
    func testOversizedJSONPayload() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        // Create JSON with many duplicate people to test memory handling
        var largeJSON = "{ \"people\": ["
        for i in 0..<1000 {
            let personJSON = """
            {
                "id": "\(UUID().uuidString)",
                "firstName": "Person\(i)",
                "lastName": "LastName\(i)",
                "currentTitle": "Title\(i)",
                "onboardDate": "2024-01-01T00:00:00Z",
                "onboardTitle": "OnboardTitle\(i)"
            }
            """
            largeJSON += personJSON
            if i < 999 { largeJSON += "," }
        }
        largeJSON += "], \"teams\": [], \"settings\": null }"
        
        let largeJSONData = largeJSON.data(using: .utf8)!
        
        // This should succeed but test memory handling
        do {
            let result = try await exportService.importFromJSON(largeJSONData)
            #expect(result.people.count == 1000)
        } catch {
            Issue.record("Unexpected error with large dataset: \(error)")
        }
    }
    
    // MARK: - Character Encoding Tests
    
    @Test("Handle invalid character encoding") @MainActor
    func testInvalidCharacterEncoding() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        // Create data with invalid UTF-8 sequences
        var invalidData = Data([0xFF, 0xFE]) // Invalid UTF-8 BOM
        invalidData.append("{ \"people\": [], \"teams\": [], \"settings\": null }".data(using: .utf8)!)
        
        do {
            _ = try await exportService.importFromJSON(invalidData)
            Issue.record("Expected character encoding error")
        } catch {
            // Expected: Invalid encoding should cause some form of error
            // The exact error type depends on how JSONDecoder handles invalid UTF-8
        }
    }
    
    @Test("Handle unicode edge cases") @MainActor
    func testUnicodeEdgeCases() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        let unicodeJSON = """
        {
            "people": [
                {
                    "id": "550e8400-e29b-41d4-a716-446655440000",
                    "firstName": "🎉🔥💯",
                    "lastName": "﷽",
                    "currentTitle": "👨‍💻",
                    "onboardDate": "2024-01-01T00:00:00Z",
                    "onboardTitle": "🚀"
                }
            ],
            "teams": [],
            "settings": null
        }
        """.data(using: .utf8)!
        
        // This should succeed - Unicode is valid
        do {
            let result = try await exportService.importFromJSON(unicodeJSON)
            #expect(result.people.count == 1)
            #expect(result.people.first?.firstName == "🎉🔥💯")
        } catch {
            Issue.record("Unexpected error with Unicode data: \(error)")
        }
    }
    
    // MARK: - Partial Corruption Recovery Tests
    
    @Test("Handle partially valid data with some corrupted entries") @MainActor
    func testPartiallyValidDataWithCorruption() async throws {
        let (_, _, _, exportService) = try await makeServices()
        
        // JSON with one valid person and one invalid person
        let mixedValidityJSON = """
        {
            "people": [
                {
                    "id": "550e8400-e29b-41d4-a716-446655440000",
                    "firstName": "Valid",
                    "lastName": "Person",
                    "currentTitle": "Developer",
                    "onboardDate": "2024-01-01T00:00:00Z",
                    "onboardTitle": "Junior Developer"
                },
                {
                    "id": "invalid-uuid",
                    "firstName": "Invalid",
                    "lastName": "Person",
                    "currentTitle": "Developer",
                    "onboardDate": "not-a-date",
                    "onboardTitle": "Junior Developer"
                }
            ],
            "teams": [],
            "settings": null
        }
        """.data(using: .utf8)!
        
        do {
            _ = try await exportService.importFromJSON(mixedValidityJSON)
            Issue.record("Expected partial corruption error")
        } catch is DecodingError {
            // Expected: Any invalid entry should cause the entire import to fail
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
}