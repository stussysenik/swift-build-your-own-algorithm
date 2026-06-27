import Foundation

private struct IngestHTTP: Sendable {
    let baseURL: URL
    let session: URLSession

    init() {
        let env = ProcessInfo.processInfo.environment["INGEST_URL"] ?? "http://127.0.0.1:3000"
        baseURL = URL(string: env)!
        session = .shared
    }

    func post<B: Encodable, R: Decodable>(path: String, body: B, as _: R.Type) async throws -> R {
        var req = URLRequest(url: baseURL.appending(path: path))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(body)
        let (data, _) = try await session.data(for: req)
        return try JSONDecoder.surrealDB.decode(R.self, from: data)
    }

    func send(method: String = "POST", path: String) async throws {
        var req = URLRequest(url: baseURL.appending(path: path))
        req.httpMethod = method
        _ = try await session.data(for: req)
    }
}

private struct EmptyResponse: Decodable {}

extension IngestClient {
    static var live: IngestClient {
        let http = IngestHTTP()

        return IngestClient(
            enqueueCard: { payload in
                struct Body: Encodable { let type: String; let url: URL?; let text: String?; let tags: [String] }
                struct Resp: Decodable { let id: String; let status: String }
                let resp = try await http.post(
                    path: "/api/cards/ingest",
                    body: Body(type: payload.type.rawValue, url: payload.url, text: payload.text, tags: payload.tags),
                    as: Resp.self
                )
                return PendingCard(
                    id: resp.id,
                    type: payload.type,
                    status: PendingCard.PendingStatus(rawValue: resp.status) ?? .pending
                )
            },
            archiveCard: { id in
                try await http.send(path: "/api/cards/\(id)/archive")
            },
            deleteCard: { id in
                try await http.send(method: "DELETE", path: "/api/cards/\(id)")
            },
            restoreCard: { id in
                try await http.send(path: "/api/cards/\(id)/restore")
            },
            createSpace: { payload in
                struct Body: Encodable { let name: String; let kind: String; let savedQuery: String? }
                return try await http.post(
                    path: "/api/spaces",
                    body: Body(name: payload.name, kind: payload.kind.rawValue, savedQuery: payload.savedQuery),
                    as: SavedSpace.self
                )
            },
            addCardToSpace: { cardID, spaceID in
                struct Body: Encodable { let cardID: String }
                _ = try await http.post(path: "/api/spaces/\(spaceID)/cards", body: Body(cardID: cardID), as: EmptyResponse.self)
            },
            removeCardFromSpace: { cardID, spaceID in
                try await http.send(method: "DELETE", path: "/api/spaces/\(spaceID)/cards/\(cardID)")
            }
        )
    }
}
