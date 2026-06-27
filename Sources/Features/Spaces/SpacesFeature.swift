import ComposableArchitecture
import Foundation

@Reducer
struct SpacesFeature {
    @ObservableState
    struct State: Equatable {
        var spaces: [SavedSpace] = []
        var isConnected = false
    }

    enum Action {
        case onAppear
        case onDisappear
        case liveEvent(LiveEvent<SavedSpace>)
        case createSpaceTapped
        case deleteSpaces(IndexSet)
    }

    private enum CancelID { case liveSubscription }

    @Dependency(\.surrealClient) var surrealClient
    @Dependency(\.ingestClient) var ingestClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .run { send in
                    for try await event in surrealClient.liveSpaces() {
                        await send(.liveEvent(event))
                    }
                } catch: { _, _ in }
                .cancellable(id: CancelID.liveSubscription, cancelInFlight: true)

            case .onDisappear:
                return .cancel(id: CancelID.liveSubscription)

            case let .liveEvent(event):
                state.isConnected = true
                switch event {
                case let .created(space):
                    guard !state.spaces.contains(where: { $0.id == space.id }) else { break }
                    state.spaces.append(space)
                case let .updated(space):
                    guard let idx = state.spaces.firstIndex(where: { $0.id == space.id }) else { break }
                    state.spaces[idx] = space
                case let .deleted(id):
                    state.spaces.removeAll { $0.id == id }
                }
                return .none

            case .createSpaceTapped:
                return .run { _ in
                    _ = try await ingestClient.createSpace(
                        CreateSpacePayload(name: "New Space", kind: .manual, savedQuery: nil)
                    )
                } catch: { _, _ in }

            case let .deleteSpaces(offsets):
                let ids = offsets.map { state.spaces[$0].id }
                state.spaces.remove(atOffsets: offsets)
                return .run { _ in
                    for id in ids {
                        try? await ingestClient.deleteCard(id)
                    }
                }
            }
        }
    }
}
