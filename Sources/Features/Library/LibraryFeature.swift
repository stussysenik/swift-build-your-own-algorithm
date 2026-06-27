import ComposableArchitecture
import Foundation

@Reducer
struct LibraryFeature {
    @ObservableState
    struct State: Equatable {
        var cards: [Card] = []
        var isConnected = false
        var connectionError: String?
    }

    enum Action {
        case onAppear
        case onDisappear
        case liveEvent(LiveEvent<Card>)
        case connectionFailed(String)
    }

    private enum CancelID { case liveSubscription }

    @Dependency(\.surrealClient) var surrealClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.connectionError = nil
                return .run { send in
                    for try await event in surrealClient.liveCards() {
                        await send(.liveEvent(event))
                    }
                } catch: { error, send in
                    await send(.connectionFailed(error.localizedDescription))
                }
                .cancellable(id: CancelID.liveSubscription, cancelInFlight: true)

            case .onDisappear:
                return .cancel(id: CancelID.liveSubscription)

            case let .liveEvent(event):
                state.isConnected = true
                state.connectionError = nil
                state.cards.apply(event)
                return .none

            case let .connectionFailed(message):
                state.isConnected = false
                state.connectionError = message
                return .none
            }
        }
    }
}

private extension Array where Element == Card {
    mutating func apply(_ event: LiveEvent<Card>) {
        switch event {
        case let .created(card):
            guard !contains(where: { $0.id == card.id }) else { return }
            insert(card, at: 0)
        case let .updated(card):
            guard let idx = firstIndex(where: { $0.id == card.id }) else { return }
            self[idx] = card
        case let .deleted(id):
            removeAll { $0.id == id }
        }
    }
}
