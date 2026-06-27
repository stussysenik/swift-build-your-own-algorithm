import ComposableArchitecture
import Foundation

struct IngestClient: Sendable {
    var enqueueCard: @Sendable (IngestPayload) async throws -> PendingCard
    var archiveCard: @Sendable (String) async throws -> Void
    var deleteCard: @Sendable (String) async throws -> Void
    var restoreCard: @Sendable (String) async throws -> Void
    var createSpace: @Sendable (CreateSpacePayload) async throws -> SavedSpace
    var addCardToSpace: @Sendable (_ cardID: String, _ spaceID: String) async throws -> Void
    var removeCardFromSpace: @Sendable (_ cardID: String, _ spaceID: String) async throws -> Void
}

struct IngestPayload: Sendable {
    var url: URL?
    var text: String?
    var imageData: Data?
    var type: CardType
    var tags: [String]
}

struct PendingCard: Identifiable, Sendable {
    let id: String
    let type: CardType
    let status: PendingStatus

    enum PendingStatus: String, Sendable {
        case pending, processing, completed, failed
    }
}

struct CreateSpacePayload: Sendable {
    var name: String
    var kind: SpaceKind
    var savedQuery: String?
}

extension DependencyValues {
    var ingestClient: IngestClient {
        get { self[IngestClient.self] }
        set { self[IngestClient.self] = newValue }
    }
}

extension IngestClient: DependencyKey {
    static var liveValue: IngestClient { .live }
    static var previewValue: IngestClient { .mock }
}
