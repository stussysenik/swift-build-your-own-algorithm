import Foundation

struct SavedSpace: Identifiable, Equatable, Codable, Sendable {
    let id: String
    var name: String
    var kind: SpaceKind
    var cardIDs: [String]
    var savedQuery: String?
    var createdAt: Date
    var updatedAt: Date
}

enum SpaceKind: String, CaseIterable, Codable, Sendable {
    case manual
    case smart
}

extension SavedSpace {
    static let sampleManual = SavedSpace(
        id: "space:reading",
        name: "Reading List",
        kind: .manual,
        cardIDs: ["card:article1"],
        savedQuery: nil,
        createdAt: Date(timeIntervalSinceNow: -86400 * 7),
        updatedAt: Date(timeIntervalSinceNow: -3600)
    )

    static let sampleSmart = SavedSpace(
        id: "space:tech",
        name: "Tech",
        kind: .smart,
        cardIDs: [],
        savedQuery: "SELECT * FROM card WHERE tags CONTAINS 'tech'",
        createdAt: Date(timeIntervalSinceNow: -86400 * 3),
        updatedAt: Date(timeIntervalSinceNow: -7200)
    )
}
