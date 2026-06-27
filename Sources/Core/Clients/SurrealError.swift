import Foundation

enum SurrealError: Error, LocalizedError, Sendable {
    case notConnected
    case disconnected
    case rpc(code: Int, message: String)
    case unexpectedResponse

    var errorDescription: String? {
        switch self {
        case .notConnected:
            "Not connected to SurrealDB"
        case .disconnected:
            "Disconnected from SurrealDB"
        case let .rpc(code, message):
            "SurrealDB RPC error \(code): \(message)"
        case .unexpectedResponse:
            "Unexpected response from SurrealDB"
        }
    }
}
