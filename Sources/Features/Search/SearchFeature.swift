import ComposableArchitecture
import Foundation

@Reducer
struct SearchFeature {
    @ObservableState
    struct State: Equatable {
        var query: String = ""
        var results: [Card] = []
        var isSearching = false
        var cachedCards: [Card] = []
    }

    enum Action {
        case queryChanged(String)
        case onAppear
        case onDisappear
        case liveEvent(LiveEvent<Card>)
        case resultsReady([Card])
    }

    private enum CancelID { case liveSubscription, debounce }

    @Dependency(\.surrealClient) var surrealClient
    @Dependency(\.continuousClock) var clock

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .queryChanged(query):
                state.query = query
                let trimmed = query.trimmingCharacters(in: .whitespaces)
                guard !trimmed.isEmpty else {
                    state.results = []
                    state.isSearching = false
                    return .cancel(id: CancelID.debounce)
                }
                state.isSearching = true
                let cached = state.cachedCards
                return .run { send in
                    try await clock.sleep(for: .milliseconds(300))
                    let matched = cached.filter { $0.matches(trimmed) }
                    await send(.resultsReady(matched))
                }
                .cancellable(id: CancelID.debounce, cancelInFlight: true)

            case .onAppear:
                return .run { send in
                    for try await event in surrealClient.liveCards() {
                        await send(.liveEvent(event))
                    }
                } catch: { _, _ in }
                .cancellable(id: CancelID.liveSubscription, cancelInFlight: true)

            case .onDisappear:
                return .cancel(id: CancelID.liveSubscription)

            case let .liveEvent(event):
                state.cachedCards.apply(event)
                return .none

            case let .resultsReady(results):
                state.results = results
                state.isSearching = false
                return .none
            }
        }
    }
}

private extension Card {
    func matches(_ query: String) -> Bool {
        title?.localizedCaseInsensitiveContains(query) == true
            || content?.localizedCaseInsensitiveContains(query) == true
            || tags.contains { $0.localizedCaseInsensitiveContains(query) }
    }
}

private extension Array where Element == Card {
    mutating func apply(_ event: LiveEvent<Card>) {
        switch event {
        case let .created(card):
            guard !contains(where: { $0.id == card.id }) else { return }
            append(card)
        case let .updated(card):
            guard let idx = firstIndex(where: { $0.id == card.id }) else { return }
            self[idx] = card
        case let .deleted(id):
            removeAll { $0.id == id }
        }
    }
}
