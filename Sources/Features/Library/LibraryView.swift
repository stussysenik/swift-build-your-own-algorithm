import ComposableArchitecture
import SwiftUI

struct LibraryView: View {
    let store: StoreOf<LibraryFeature>

    private var activeCards: [Card] { store.cards.filter(\.isActive) }

    var body: some View {
        NavigationStack {
            Group {
                if activeCards.isEmpty && !store.isConnected {
                    ContentUnavailableView(
                        "Your Library",
                        systemImage: "rectangle.stack",
                        description: Text("Saved items will appear here")
                    )
                } else if activeCards.isEmpty {
                    ContentUnavailableView(
                        "Nothing here yet",
                        systemImage: "rectangle.stack",
                        description: Text("Share or quick-add something to get started")
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(activeCards) { card in
                                CardRowView(card: card)
                                    .padding(.horizontal)
                            }
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Library")
            .toolbar {
                if let error = store.connectionError {
                    ToolbarItem(placement: .topBarLeading) {
                        Label("Offline – \(error)", systemImage: "wifi.slash")
                            .labelStyle(.iconOnly)
                            .foregroundStyle(.red)
                            .accessibilityLabel("Connection error: \(error)")
                    }
                }
            }
        }
        .onAppear { store.send(.onAppear) }
        .onDisappear { store.send(.onDisappear) }
    }
}

// MARK: - Card Row

private struct CardRowView: View {
    let card: Card

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: card.type.systemImage)
                .frame(width: 36, height: 36)
                .background(.quaternary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                if let title = card.title {
                    Text(title)
                        .font(.headline)
                        .lineLimit(2)
                }

                if let content = card.content {
                    Text(content)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }

                if !card.tags.isEmpty {
                    TagsRow(tags: card.tags)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .background(.background.secondary)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        var parts: [String] = [card.type.displayName]
        if let title = card.title { parts.append(title) }
        if !card.tags.isEmpty { parts.append("Tags: \(card.tags.joined(separator: ", "))") }
        return parts.joined(separator: ". ")
    }
}

private struct TagsRow: View {
    let tags: [String]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(tags, id: \.self) { tag in
                    Text(tag)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(.tint.opacity(0.12))
                        .foregroundStyle(.tint)
                        .clipShape(Capsule())
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Tags: \(tags.joined(separator: ", "))")
    }
}
