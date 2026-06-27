import Foundation

extension SurrealClient {
    static let mock = SurrealClient(
        connect: { _ in
            try await Task.sleep(for: .milliseconds(50))
        },
        disconnect: { },
        query: { _ in Data("[]".utf8) },
        liveCards: {
            let (stream, continuation) = AsyncThrowingStream<LiveEvent<Card>, Error>.makeStream()
            Task {
                for card in Card.samples {
                    continuation.yield(.created(card))
                    try? await Task.sleep(for: .milliseconds(50))
                }
                // Stream stays open — simulates a persistent live query
            }
            return stream
        },
        liveSpaces: {
            let (stream, continuation) = AsyncThrowingStream<LiveEvent<SavedSpace>, Error>.makeStream()
            Task {
                continuation.yield(.created(SavedSpace.sampleManual))
                continuation.yield(.created(SavedSpace.sampleSmart))
                // Stream stays open
            }
            return stream
        }
    )
}
