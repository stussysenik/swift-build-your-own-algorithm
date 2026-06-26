## ADDED Requirements

### Requirement: Typed SurrealDB client
The app SHALL provide a single typed `SurrealClient` dependency that connects to the SurrealDB engine and decodes records into typed `Card` and `Space` models matching the canonical schema (id, type, title, content, url, imageURL, tags, metadata, timestamps, archived/deleted state).

#### Scenario: Decode cards
- **WHEN** the client fetches cards from SurrealDB
- **THEN** it returns typed `Card` values
- **AND** records that fail to decode are skipped and logged without crashing the app

#### Scenario: Connection failure is recoverable
- **WHEN** the SurrealDB endpoint is unreachable
- **THEN** the client surfaces a typed connection error
- **AND** the app continues to serve reads from local cache

### Requirement: Live query subscriptions
The client SHALL support live queries over WebSocket so that inserts, updates, and deletes to subscribed records push into feature state without manual refresh.

#### Scenario: Live insert reflected
- **WHEN** a new card appears in SurrealDB for a subscribed query
- **THEN** the subscribing feature receives the new card and updates its state
- **AND** the change is diffed by id so only the affected item re-renders

#### Scenario: Reconnect reconciliation
- **WHEN** the WebSocket reconnects after a drop
- **THEN** the client re-establishes active live queries and reconciles any missed changes against the cache

### Requirement: Mutations enqueue Temporal workflows
The app SHALL NOT write enrichable records directly to SurrealDB; instead, mutations that create or enrich content SHALL be submitted through an `IngestClient` that enqueues a Temporal workflow, and the resulting record SHALL arrive via live query.

#### Scenario: Create routes through Temporal
- **WHEN** the user saves new content
- **THEN** the app enqueues an ingestion workflow rather than writing the final record itself
- **AND** an optimistic pending card is shown until the enriched record arrives via live query

#### Scenario: Offline enqueue is queued
- **WHEN** the user submits a mutation while offline
- **THEN** the request is queued locally and flushed when connectivity returns

### Requirement: Local read cache
The app SHALL persist a local cache of cards and spaces so reads work offline and cold starts render instantly.

#### Scenario: Offline read
- **WHEN** the device has no network
- **THEN** the library, spaces, search-over-cache, and graph render from the local cache
- **AND** a clear indicator shows the data may be stale

### Requirement: Session and authentication
The client SHALL authenticate to SurrealDB using the engine's configured auth scope/token and SHALL keep credentials out of source control.

#### Scenario: Authenticated session
- **WHEN** the app starts with valid credentials
- **THEN** the client establishes an authenticated session before issuing queries

#### Scenario: Missing credentials
- **WHEN** credentials are absent or invalid
- **THEN** the client reports an auth error and the app stays in cache-only read mode rather than crashing
