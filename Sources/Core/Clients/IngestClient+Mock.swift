import Foundation

extension IngestClient {
    static let mock = IngestClient(
        enqueueCard: { payload in
            try await Task.sleep(for: .milliseconds(300))
            return PendingCard(
                id: "card:pending-\(Int.random(in: 1000...9999))",
                type: payload.type,
                status: .pending
            )
        },
        archiveCard: { _ in
            try await Task.sleep(for: .milliseconds(100))
        },
        deleteCard: { _ in
            try await Task.sleep(for: .milliseconds(100))
        },
        restoreCard: { _ in
            try await Task.sleep(for: .milliseconds(100))
        },
        createSpace: { payload in
            try await Task.sleep(for: .milliseconds(200))
            return SavedSpace(
                id: "space:new-\(Int.random(in: 1000...9999))",
                name: payload.name,
                kind: payload.kind,
                cardIDs: [],
                savedQuery: payload.savedQuery,
                createdAt: .now,
                updatedAt: .now
            )
        },
        addCardToSpace: { _, _ in
            try await Task.sleep(for: .milliseconds(100))
        },
        removeCardFromSpace: { _, _ in
            try await Task.sleep(for: .milliseconds(100))
        }
    )
}
