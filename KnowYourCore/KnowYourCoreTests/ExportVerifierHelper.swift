import Foundation
@testable import KnowYourCore

/// Helper functions for validating export/import round trips and structural expectations.
@MainActor
enum ExportVerifier {
    static func roundTrip(_ export: TeamDataExport) throws -> TeamDataExport {
        let service = DummyExportEncoder()
        let data = try service.encode(export)
        let decoded = try service.decode(data)
        precondition(
            export.people.map(\.id).sorted() == decoded.people.map(\.id).sorted(),
            "People IDs mismatch after round trip"
        )
        precondition(
            export.teams.map(\.id).sorted() == decoded.teams.map(\.id).sorted(),
            "Team IDs mismatch after round trip"
        )
        return decoded
    }

    static func assertSortedKeys(jsonData: Data) {
        if
            let json = String(data: jsonData, encoding: .utf8), let peopleRange = json.range(of: "\"people\""),
            let teamsRange = json.range(of: "\"teams\"")
        {
            precondition(
                peopleRange.lowerBound < teamsRange.lowerBound,
                "Expected 'people' before 'teams' in sorted JSON output"
            )
        }
    }

    @MainActor
    private struct DummyExportEncoder {
        let encoder: JSONEncoder = {
            let e = JSONEncoder()
            e.dateEncodingStrategy = .iso8601
            e.outputFormatting = [.sortedKeys]
            return e
        }()

        let decoder: JSONDecoder = {
            let d = JSONDecoder()
            d.dateDecodingStrategy = .iso8601
            return d
        }()

        func encode(_ export: TeamDataExport) throws -> Data { try encoder.encode(export) }
        func decode(_ data: Data) throws -> TeamDataExport { try decoder.decode(TeamDataExport.self, from: data) }
    }
}
