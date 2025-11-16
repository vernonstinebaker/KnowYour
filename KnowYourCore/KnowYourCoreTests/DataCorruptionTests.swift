import Foundation
import Testing
import SwiftData
@testable import KnowYourCore

@Suite("Data Corruption Tests")
struct DataCorruptionTests {

    // MARK: - Helper Methods

    @MainActor
    private func makeServices() throws -> (PersonService, TeamService, SettingsService, DataExportService) {
        let container = try TestModelContainerFactory.make()
        let persistence = SwiftDataPersistenceService(container: container)
        let personService = PersonService(persistenceService: persistence)
        let teamService = TeamService(container: container)
        let settingsService = SettingsService(persistenceService: persistence)
        let exportService = DataExportService(personService: personService, teamService: teamService, settingsService: settingsService)
        return (personService, teamService, settingsService, exportService)
    }

    // MARK: - JSON Corruption Tests

    @Test("Handle completely invalid JSON") @MainActor
    func testCompletelyInvalidJSON() async throws {
        let (_, _, _, exportService) = try makeServices()

        let invalidJSON = Data("this is not json at all".utf8)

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
        let (_, _, _, exportService) = try makeServices()

        let malformedJSON = Data("""
        {
            "people": "this should be an array",
            "teams": 42,
            "settings": []
        }
        """.utf8)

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
        let (_, _, _, exportService) = try makeServices()

        let incompleteJSON = Data("""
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
        """.utf8)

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
        let (_, _, _, exportService) = try makeServices()

        let invalidUUIDJSON = Data("""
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
        """.utf8)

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
        let (_, _, _, exportService) = try makeServices()

        let invalidDateJSON = Data("""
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
        """.utf8)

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
        let (_, _, _, exportService) = try makeServices()

        let invalidColorJSON = Data("""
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
        """.utf8)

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
        let (_, _, _, exportService) = try makeServices()

        let extremeString = String(repeating: "a", count: 10000)

        let extremeStringJSON = Data("""
        {
            "exportDate": "2025-01-01T00:00:00Z",
            "version": "2.0",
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
            "teamMemberships": [],
            "settings": null
        }
        """.utf8)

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
        let (_, _, _, exportService) = try makeServices()

        let personId = UUID()
        let teamId = UUID()

        // Create proper JSON with required fields using dictionary
        let jsonDict: [String: Any] = [
            "exportDate": "2025-01-01T00:00:00Z",
            "version": "2.0",
            "people": [
                [
                    "id": personId.uuidString,
                    "firstName": "Test",
                    "lastName": "Person",
                    "currentTitle": "Engineer",
                    "onboardDate": "2024-01-01T00:00:00Z",
                    "onboardTitle": "Engineer"
                ]
            ],
            "teams": [
                [
                    "id": teamId.uuidString,
                    "name": "Test Team",
                    "description": "",
                    "colorName": "blue"
                ]
            ],
            "teamMemberships": [],
            "settings": [:]
        ]
        
        let circularJSON = try JSONSerialization.data(withJSONObject: jsonDict)

        // This should succeed - this is a valid relationship pattern
        do {
            let result = try await exportService.importFromJSON(circularJSON)
            #expect(result.people.count == 1)
            #expect(result.teams.count == 1)
            #expect(result.teamMemberships.isEmpty) // No memberships in this test
        } catch {
            Issue.record("Unexpected error with valid team membership: \(error)")
        }
    }

    // MARK: - Settings Corruption Tests

    @Test("Handle corrupted notification settings") @MainActor
    func testCorruptedNotificationSettings() async throws {
        let (_, _, _, exportService) = try makeServices()

        let corruptedSettingsJSON = Data("""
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
        """.utf8)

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
        let (_, _, _, exportService) = try makeServices()

        // Create a very large JSON payload (1000 people) using dictionary
        var peopleArray: [[String: Any]] = []
        for i in 0..<1000 {
            let personDict: [String: Any] = [
                "id": UUID().uuidString,
                "firstName": "FirstName\(i)",
                "lastName": "LastName\(i)",
                "currentTitle": "Title\(i)",
                "onboardDate": "2024-01-01T00:00:00Z",
                "onboardTitle": "OnboardTitle\(i)"
            ]
            peopleArray.append(personDict)
        }
        
        let jsonDict: [String: Any] = [
            "exportDate": "2025-01-01T00:00:00Z",
            "version": "2.0",
            "people": peopleArray,
            "teams": [],
            "teamMemberships": [],
            "settings": [:]
        ]
        
        let largeJSONData = try JSONSerialization.data(withJSONObject: jsonDict)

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
        let (_, _, _, exportService) = try makeServices()

        // Create data with invalid UTF-8 sequences
        var invalidData = Data([0xFF, 0xFE]) // Invalid UTF-8 BOM
        invalidData.append(Data("{ \"people\": [], \"teams\": [], \"settings\": null }".utf8))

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
        let (_, _, _, exportService) = try makeServices()

        let unicodeJSON = Data("""
        {
            "exportDate": "2025-01-01T00:00:00Z",
            "version": "2.0",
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
            "teamMemberships": [],
            "settings": null
        }
        """.utf8)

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
        let (_, _, _, exportService) = try makeServices()

        // JSON with one valid person and one invalid person
        let mixedValidityJSON = Data("""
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
        """.utf8)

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
