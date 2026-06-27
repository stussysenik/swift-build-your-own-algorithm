import ComposableArchitecture
import Foundation
import CoreGraphics

@Reducer
struct GraphFeature {
    @ObservableState
    struct State: Equatable {
        var nodes: [GraphNode] = []
        var edges: [GraphEdge] = []
        var isConnected = false
    }

    struct GraphNode: Identifiable, Equatable, Sendable {
        let id: String
        let label: String
        let kind: NodeKind

        enum NodeKind: Equatable, Sendable {
            case card(CardType)
            case tag
            case space
        }
    }

    struct GraphEdge: Identifiable, Equatable, Sendable {
        let id: String
        let sourceID: String
        let targetID: String
    }

    enum Action {
        case onAppear
        case onDisappear
        case liveEvent(LiveEvent<Card>)
    }

    private enum CancelID { case liveSubscription }

    @Dependency(\.surrealClient) var surrealClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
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
                state.isConnected = true
                switch event {
                case let .created(card), let .updated(card):
                    let node = GraphNode(id: card.id, label: card.title ?? card.type.displayName, kind: .card(card.type))
                    if let idx = state.nodes.firstIndex(where: { $0.id == node.id }) {
                        state.nodes[idx] = node
                    } else {
                        state.nodes.append(node)
                    }
                    for tag in card.tags {
                        let tagID = "tag:\(tag)"
                        if !state.nodes.contains(where: { $0.id == tagID }) {
                            state.nodes.append(GraphNode(id: tagID, label: "#\(tag)", kind: .tag))
                        }
                        let edgeID = "\(card.id)→\(tagID)"
                        if !state.edges.contains(where: { $0.id == edgeID }) {
                            state.edges.append(GraphEdge(id: edgeID, sourceID: card.id, targetID: tagID))
                        }
                    }
                case let .deleted(id):
                    state.nodes.removeAll { $0.id == id }
                    state.edges.removeAll { $0.sourceID == id || $0.targetID == id }
                }
                return .none
            }
        }
    }
}
