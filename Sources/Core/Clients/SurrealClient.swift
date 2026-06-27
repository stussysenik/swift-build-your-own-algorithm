import ComposableArchitecture
import Foundation

struct SurrealClient: Sendable {
    var connect: @Sendable (SurrealConfig) async throws -> Void
    var disconnect: @Sendable () async -> Void
    var query: @Sendable (String) async throws -> Data
    var liveCards: @Sendable () -> AsyncThrowingStream<LiveEvent<Card>, Error>
    var liveSpaces: @Sendable () -> AsyncThrowingStream<LiveEvent<SavedSpace>, Error>
}

struct SurrealConfig: Sendable {
    let endpoint: URL
    let namespace: String
    let database: String
    let token: String

    static var fromEnvironment: SurrealConfig {
        let env = ProcessInfo.processInfo.environment
        return SurrealConfig(
            endpoint: URL(string: env["SURREAL_URL"] ?? "ws://127.0.0.1:8000/rpc")!,
            namespace: env["SURREAL_NS"] ?? "byoa",
            database: env["SURREAL_DB"] ?? "production",
            token: env["SURREAL_TOKEN"] ?? ""
        )
    }
}

enum LiveEvent<T: Sendable>: Sendable {
    case created(T)
    case updated(T)
    case deleted(id: String)
}

extension DependencyValues {
    var surrealClient: SurrealClient {
        get { self[SurrealClient.self] }
        set { self[SurrealClient.self] = newValue }
    }
}

extension SurrealClient: DependencyKey {
    static var liveValue: SurrealClient { .live }
    static var previewValue: SurrealClient { .mock }
}
