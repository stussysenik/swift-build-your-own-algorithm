import ComposableArchitecture
import SwiftUI

struct AppView: View {
    let store: StoreOf<AppFeature>

    var body: some View {
        TabView(selection: Binding(get: { store.selectedTab }, set: { store.send(.selectTab($0)) })) {
            LibraryView(store: store.scope(state: \.library, action: \.library))
                .tabItem { Label("Library", systemImage: "rectangle.stack") }
                .tag(AppFeature.Tab.library)

            GraphView(store: store.scope(state: \.graph, action: \.graph))
                .tabItem { Label("Graph", systemImage: "circle.hexagongrid") }
                .tag(AppFeature.Tab.graph)

            SearchView(store: store.scope(state: \.search, action: \.search))
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(AppFeature.Tab.search)

            SpacesView(store: store.scope(state: \.spaces, action: \.spaces))
                .tabItem { Label("Spaces", systemImage: "folder") }
                .tag(AppFeature.Tab.spaces)
        }
    }
}
