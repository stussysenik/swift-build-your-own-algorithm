import Foundation

enum CardType: String, CaseIterable, Codable, Sendable {
    case article
    case image
    case note
    case product
    case book

    var displayName: String {
        switch self {
        case .article: "Article"
        case .image: "Image"
        case .note: "Note"
        case .product: "Product"
        case .book: "Book"
        }
    }

    var systemImage: String {
        switch self {
        case .article: "doc.text"
        case .image: "photo"
        case .note: "note.text"
        case .product: "bag"
        case .book: "book"
        }
    }
}
