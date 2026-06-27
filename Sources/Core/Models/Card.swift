import Foundation

struct Card: Identifiable, Equatable, Codable, Sendable {
    let id: String
    var type: CardType
    var title: String?
    var content: String?
    var url: URL?
    var imageURL: URL?
    var tags: [String]
    var metadata: [String: String]
    var createdAt: Date
    var updatedAt: Date
    var archivedAt: Date?
    var deletedAt: Date?

    var isActive: Bool { archivedAt == nil && deletedAt == nil }
    var isArchived: Bool { archivedAt != nil && deletedAt == nil }
    var isDeleted: Bool { deletedAt != nil }
}

extension Card {
    static let sampleArticle = Card(
        id: "card:article1",
        type: .article,
        title: "Build Your Own Algorithm",
        content: "Curate your own content feed, free from black-box recommendations.",
        url: URL(string: "https://example.com/byoa"),
        imageURL: nil,
        tags: ["tech", "algorithms", "curation"],
        metadata: [:],
        createdAt: Date(timeIntervalSinceNow: -86400),
        updatedAt: Date(timeIntervalSinceNow: -3600),
        archivedAt: nil,
        deletedAt: nil
    )

    static let sampleNote = Card(
        id: "card:note1",
        type: .note,
        title: "Swift Concurrency Notes",
        content: "Actors serialize access to mutable state. Structured concurrency propagates cancellation automatically.",
        url: nil,
        imageURL: nil,
        tags: ["swift", "concurrency"],
        metadata: [:],
        createdAt: Date(timeIntervalSinceNow: -7200),
        updatedAt: Date(timeIntervalSinceNow: -1800),
        archivedAt: nil,
        deletedAt: nil
    )

    static let sampleBook = Card(
        id: "card:book1",
        type: .book,
        title: "The Algorithm Design Manual",
        content: nil,
        url: URL(string: "https://www.algorist.com"),
        imageURL: nil,
        tags: ["algorithms", "cs", "books"],
        metadata: ["author": "Steven Skiena"],
        createdAt: Date(timeIntervalSinceNow: -3600),
        updatedAt: Date(timeIntervalSinceNow: -1200),
        archivedAt: nil,
        deletedAt: nil
    )

    static let samples: [Card] = [.sampleArticle, .sampleNote, .sampleBook]
}
