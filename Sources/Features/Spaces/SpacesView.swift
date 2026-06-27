import ComposableArchitecture
import SwiftUI

struct SpacesView: View {
    let store: StoreOf<SpacesFeature>

    var body: some View {
        NavigationStack {
            Group {
                if store.spaces.isEmpty {
                    ContentUnavailableView(
                        "No Spaces",
                        systemImage: "folder",
                        description: Text("Create a space to organize your library")
                    )
                } else {
                    List {
                        ForEach(store.spaces) { space in
                            SpaceRow(space: space)
                        }
                        .onDelete { store.send(.deleteSpaces($0)) }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Spaces")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("New Space", systemImage: "plus") {
                        store.send(.createSpaceTapped)
                    }
                }
            }
        }
        .onAppear { store.send(.onAppear) }
        .onDisappear { store.send(.onDisappear) }
    }
}

private struct SpaceRow: View {
    let space: SavedSpace

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: space.kind == .smart ? "gearshape.fill" : "folder.fill")
                .foregroundStyle(space.kind == .smart ? .purple : .accentColor)
                .frame(width: 28)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(space.name)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(space.name). \(space.kind == .smart ? "Smart space" : "\(space.cardIDs.count) items")")
    }

    private var subtitle: String {
        switch space.kind {
        case .manual: "\(space.cardIDs.count) item\(space.cardIDs.count == 1 ? "" : "s")"
        case .smart: "Smart · auto-updates"
        }
    }
}
