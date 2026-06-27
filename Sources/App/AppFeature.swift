import ComposableArchitecture
import Foundation

@Reducer
struct AppFeature {
    @ObservableState
    struct State: Equatable {
        var selectedTab: Tab = .library
        var library = LibraryFeature.State()
        var graph = GraphFeature.State()
        var search = SearchFeature.State()
        var spaces = SpacesFeature.State()
    }

    enum Action {
        case selectTab(Tab)
        case library(LibraryFeature.Action)
        case graph(GraphFeature.Action)
        case search(SearchFeature.Action)
        case spaces(SpacesFeature.Action)
    }

    enum Tab: String, CaseIterable, Equatable, Hashable {
        case library, graph, search, spaces

        var title: String {
            switch self {
            case .library: "Library"
            case .graph: "Graph"
            case .search: "Search"
            case .spaces: "Spaces"
            }
        }

        var icon: String {
            switch self {
            case .library: "rectangle.stack"
            case .graph: "circle.hexagongrid"
            case .search: "magnifyingglass"
            case .spaces: "folder"
            }
        }
    }

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .selectTab(tab):
                state.selectedTab = tab
                return .none
            case .library, .graph, .search, .spaces:
                return .none
            }
        }
        Scope(state: \.library, action: \.library) {
            LibraryFeature()
        }
        Scope(state: \.graph, action: \.graph) {
            GraphFeature()
        }
        Scope(state: \.search, action: \.search) {
            SearchFeature()
        }
        Scope(state: \.spaces, action: \.spaces) {
            SpacesFeature()
        }
    }
}
