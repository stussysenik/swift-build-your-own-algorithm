import ComposableArchitecture
import SwiftUI

struct SearchView: View {
    let store: StoreOf<SearchFeature>

    var body: some View {
        NavigationStack {
            List {
                if store.isSearching {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                    .listRowSeparator(.hidden)
                } else if store.results.isEmpty && !store.query.isEmpty {
                    ContentUnavailableView.search(text: store.query)
                        .listRowSeparator(.hidden)
                } else {
                    ForEach(store.results) { card in
                        SearchResultRow(card: card)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Search")
            .searchable(
                text: Binding(get: { store.query }, set: { store.send(.queryChanged($0)) }),
                prompt: "Title, content, or tag…"
            )
        }
        .onAppear { store.send(.onAppear) }
        .onDisappear { store.send(.onDisappear) }
    }
}

private struct SearchResultRow: View {
    let card: Card

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: card.type.systemImage)
                .foregroundStyle(.secondary)
                .frame(width: 24)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(card.title ?? card.type.displayName)
                    .font(.headline)
                    .lineLimit(1)

                if let content = card.content {
                    Text(content)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                if !card.tags.isEmpty {
                    Text(card.tags.map { "#\($0)" }.joined(separator: " "))
                        .font(.caption)
                        .foregroundStyle(.tint)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel([card.type.displayName, card.title, card.content].compactMap { $0 }.joined(separator: ". "))
    }
}
