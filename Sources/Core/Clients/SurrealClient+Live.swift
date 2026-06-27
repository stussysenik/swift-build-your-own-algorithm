import Foundation

// MARK: - Live SurrealClient

extension SurrealClient {
    static var live: SurrealClient {
        let rpc = SurrealRPC()
        return SurrealClient(
            connect: { config in try await rpc.connect(config: config) },
            disconnect: { await rpc.disconnect() },
            query: { sql in try await rpc.query(sql: sql) },
            liveCards: {
                let (stream, continuation) = AsyncThrowingStream<LiveEvent<Card>, Error>.makeStream()
                let task = Task {
                    do {
                        let rawStream = try await rpc.live(table: "card")
                        let decoder = JSONDecoder.surrealDB
                        for try await raw in rawStream {
                            if let event: LiveEvent<Card> = raw.asLiveEvent(decoder: decoder) {
                                continuation.yield(event)
                            }
                        }
                        continuation.finish()
                    } catch {
                        continuation.finish(throwing: error)
                    }
                }
                continuation.onTermination = { _ in task.cancel() }
                return stream
            },
            liveSpaces: {
                let (stream, continuation) = AsyncThrowingStream<LiveEvent<SavedSpace>, Error>.makeStream()
                let task = Task {
                    do {
                        let rawStream = try await rpc.live(table: "space")
                        let decoder = JSONDecoder.surrealDB
                        for try await raw in rawStream {
                            if let event: LiveEvent<SavedSpace> = raw.asLiveEvent(decoder: decoder) {
                                continuation.yield(event)
                            }
                        }
                        continuation.finish()
                    } catch {
                        continuation.finish(throwing: error)
                    }
                }
                continuation.onTermination = { _ in task.cancel() }
                return stream
            }
        )
    }
}

// MARK: - LiveRawMessage → typed LiveEvent

private struct DeleteResult: Decodable {
    let id: String
}

extension SurrealRPC.LiveRawMessage {
    func asLiveEvent<T: Codable & Sendable>(decoder: JSONDecoder) -> LiveEvent<T>? {
        switch action.uppercased() {
        case "CREATE":
            guard let value = try? decoder.decode(T.self, from: data) else { return nil }
            return .created(value)
        case "UPDATE":
            guard let value = try? decoder.decode(T.self, from: data) else { return nil }
            return .updated(value)
        case "DELETE":
            guard let result = try? decoder.decode(DeleteResult.self, from: data) else { return nil }
            return .deleted(id: result.id)
        default:
            return nil
        }
    }
}

// MARK: - Flexible JSON (avoids Any across boundaries)

private indirect enum JRPC: Codable, Sendable {
    case null
    case bool(Bool)
    case int(Int)
    case double(Double)
    case string(String)
    case array([JRPC])
    case object([String: JRPC])

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .null; return }
        if let v = try? c.decode(Bool.self) { self = .bool(v); return }
        if let v = try? c.decode(Int.self) { self = .int(v); return }
        if let v = try? c.decode(Double.self) { self = .double(v); return }
        if let v = try? c.decode(String.self) { self = .string(v); return }
        if let v = try? c.decode([JRPC].self) { self = .array(v); return }
        if let v = try? c.decode([String: JRPC].self) { self = .object(v); return }
        throw DecodingError.dataCorruptedError(in: c, debugDescription: "Unrecognised JSON type")
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .null: try c.encodeNil()
        case .bool(let v): try c.encode(v)
        case .int(let v): try c.encode(v)
        case .double(let v): try c.encode(v)
        case .string(let v): try c.encode(v)
        case .array(let v): try c.encode(v)
        case .object(let v): try c.encode(v)
        }
    }

    var stringValue: String? { if case .string(let s) = self { return s }; return nil }
    var objectValue: [String: JRPC]? { if case .object(let d) = self { return d }; return nil }
}

// MARK: - SurrealDB Frame types

private struct SurrealMessage: Decodable {
    let id: String?
    let result: JRPC?
    let error: RPCError?

    struct RPCError: Decodable {
        let code: Int
        let message: String
    }
}

private struct RPCRequest: Encodable {
    let id: String
    let method: String
    let params: [String]
}

// MARK: - SurrealDB WebSocket RPC Actor

actor SurrealRPC {
    private var webSocketTask: URLSessionWebSocketTask?
    private var pendingContinuations: [String: CheckedContinuation<Data, Error>] = [:]
    private var liveStreams: [String: AsyncThrowingStream<LiveRawMessage, Error>.Continuation] = [:]
    private var requestCount = 0
    private var receiveTask: Task<Void, Never>?

    struct LiveRawMessage: Sendable {
        let action: String
        let data: Data
    }

    // MARK: Public interface

    func connect(config: SurrealConfig) async throws {
        let task = URLSession(configuration: .default).webSocketTask(with: config.endpoint)
        webSocketTask = task
        task.resume()

        receiveTask = Task { [weak self] in await self?.receiveLoop() }

        _ = try await rpc(method: "use", params: [config.namespace, config.database])
        if !config.token.isEmpty {
            _ = try await rpc(method: "authenticate", params: [config.token])
        }
    }

    func disconnect() {
        receiveTask?.cancel()
        receiveTask = nil
        webSocketTask?.cancel(with: .normalClosure, reason: nil)
        webSocketTask = nil
        drain(with: SurrealError.disconnected)
    }

    func query(sql: String) async throws -> Data {
        try await rpc(method: "query", params: [sql])
    }

    func live(table: String) async throws -> AsyncThrowingStream<LiveRawMessage, Error> {
        let response = try await rpc(method: "live", params: [table])

        struct LiveResult: Decodable { let result: String }
        let liveID = try JSONDecoder().decode(LiveResult.self, from: response).result

        let (stream, continuation) = AsyncThrowingStream<LiveRawMessage, Error>.makeStream()
        liveStreams[liveID] = continuation
        continuation.onTermination = { [weak self, liveID] _ in
            Task { await self?.killLive(id: liveID) }
        }
        return stream
    }

    // MARK: Private

    private func killLive(id: String) async {
        liveStreams.removeValue(forKey: id)?.finish()
        _ = try? await rpc(method: "kill", params: [id])
    }

    @discardableResult
    private func rpc(method: String, params: [String] = []) async throws -> Data {
        requestCount += 1
        let id = "\(requestCount)"

        guard let wsTask = webSocketTask else { throw SurrealError.notConnected }

        let payload = try JSONEncoder().encode(RPCRequest(id: id, method: method, params: params))

        return try await withCheckedThrowingContinuation { continuation in
            pendingContinuations[id] = continuation
            wsTask.send(.data(payload)) { [weak self, id] error in
                guard let error else { return }
                Task { await self?.failPending(id: id, error: error) }
            }
        }
    }

    private func failPending(id: String, error: Error) {
        pendingContinuations.removeValue(forKey: id)?.resume(throwing: error)
    }

    private func drain(with error: Error) {
        for cont in pendingContinuations.values { cont.resume(throwing: error) }
        pendingContinuations.removeAll()
        for cont in liveStreams.values { cont.finish(throwing: error) }
        liveStreams.removeAll()
    }

    private func receiveLoop() async {
        while !Task.isCancelled {
            guard let wsTask = webSocketTask else { break }
            do {
                let message = try await wsTask.receive()
                let data: Data
                switch message {
                case .data(let d): data = d
                case .string(let s): data = Data(s.utf8)
                @unknown default: continue
                }
                handleIncoming(data: data)
            } catch {
                drain(with: error)
                break
            }
        }
    }

    private func handleIncoming(data: Data) {
        guard let msg = try? JSONDecoder().decode(SurrealMessage.self, from: data) else { return }

        // Live query notifications carry a result object with "action" and "result" keys.
        if let id = msg.id,
           let resultObj = msg.result?.objectValue,
           let action = resultObj["action"]?.stringValue,
           let innerResult = resultObj["result"],
           let resultData = try? JSONEncoder().encode(innerResult) {
            liveStreams[id]?.yield(LiveRawMessage(action: action, data: resultData))
            return
        }

        guard let id = msg.id else { return }
        if let error = msg.error {
            pendingContinuations.removeValue(forKey: id)?.resume(
                throwing: SurrealError.rpc(code: error.code, message: error.message)
            )
        } else {
            pendingContinuations.removeValue(forKey: id)?.resume(returning: data)
        }
    }
}
