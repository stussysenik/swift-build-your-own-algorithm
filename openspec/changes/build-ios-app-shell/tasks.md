## 1. Project scaffold and toolchain

- [ ] 1.1 Create the Xcode workspace and app target (iOS 17+, Swift 6) with FlowDeck build configuration
- [ ] 1.2 Add `swift-composable-architecture` and define the SPM module structure (one local package per feature capability + a shared `Core` module)
- [ ] 1.3 Create the `Core` module with `Card` and `Space` models matching the canonical schema (id, type, title, content, url, imageURL, tags, metadata, createdAt/updatedAt, archivedAt, deletedAt)
- [ ] 1.4 Stand up the root `AppFeature` reducer with a `TabView` (Library, Graph, Search, Spaces) and verify an empty shell builds and runs in the simulator

## 2. Data layer (surreal-data-layer)

- [ ] 2.1 Define the `SurrealClient` dependency interface (session/auth, one-shot `query`, live-query subscription) with a mock fixture implementation
- [ ] 2.2 Implement the live `SurrealClient` (SurrealDB Swift SDK or a thin WebSocket RPC client) behind the interface; decode into `Card`/`Space`, skip+log undecodable records
- [ ] 2.3 Implement live-query subscriptions that push id-diffed inserts/updates/deletes into feature state, with reconnect reconciliation
- [ ] 2.4 Implement the local cache (SwiftData or Codable snapshot) for offline reads and instant cold start
- [ ] 2.5 Define the `IngestClient` dependency that enqueues Temporal ingestion/enrichment workflows, with a local offline queue that flushes on reconnect
- [ ] 2.6 Wire authentication/session bootstrap; keep credentials out of source control; verify cache-only fallback on auth/connection failure
- [ ] 2.7 Unit-test the client against fixtures (decode, live diff, offline queue) using TestStore

## 3. Card library (card-library)

- [ ] 3.1 Build the `LibraryFeature` reducer (load from cache, subscribe to live query, sort/paginate)
- [ ] 3.2 Implement the masonry grid with per-type card views (article/image/note/product/book) responsive across iPhone/iPad widths
- [ ] 3.3 Implement the card detail surface (full content, source URL, tags, metadata, open-source action) with scroll-position restoration
- [ ] 3.4 Implement archive / soft-delete / restore actions reflecting `archived_at` / `deleted_at`, plus an archived view
- [ ] 3.5 Implement live in-place grid updates with insert animation; add the empty state
- [ ] 3.6 Unit-test library reducer (load, live insert, archive, delete/restore)

## 4. Shuffle mode (shuffle-haptics)

- [ ] 4.1 Implement an unbiased Fisher–Yates shuffle over the active card set in `ShuffleFeature`, with no-immediate-repeat and single-card no-op handling
- [ ] 4.2 Build the full-screen shuffle presentation launched from Library, scoped to the current filter/space
- [ ] 4.3 Integrate Core Haptics reveal patterns + `SensoryFeedback`, triggered by flick gesture and device shake
- [ ] 4.4 Add graceful degradation when haptics are unavailable/disabled (Reduce Motion, system haptics off); verify on a no-haptics simulator path
- [ ] 4.5 Unit-test shuffle ordering (unbiased, no immediate repeat, single-card)

## 5. Knowledge graph (knowledge-graph)

- [ ] 5.1 Define the graph data query (card↔tag, card↔space, card↔card relations) in `SurrealClient` and decode into nodes/edges
- [ ] 5.2 Implement the force-directed layout simulation running off the main actor, publishing node positions
- [ ] 5.3 Render nodes/edges with `Canvas`, distinguishing card/tag/space nodes; support pan and zoom
- [ ] 5.4 Implement node-count capping/clustering for large sets to keep interactivity
- [ ] 5.5 Implement drill-in: tap card node → detail; tap tag/space node → emphasize neighborhood; add empty state
- [ ] 5.6 Verify main-thread responsiveness during layout (no jank) via Instruments/profiling notes

## 6. Search (semantic-search)

- [ ] 6.1 Build the `SearchFeature` with debounced incremental text search via SurrealDB full-text, ranked results, and no-results state
- [ ] 6.2 Implement "see similar" via SurrealDB vector similarity from a card, excluding the source; handle cards without embeddings
- [ ] 6.3 Implement offline fallback to local text matching over the cache with a "cached only" indicator
- [ ] 6.4 Unit-test search reducer (debounce, ranking order, see-similar exclusion, offline path)

## 7. Spaces (spaces)

- [ ] 7.1 Build `SpacesFeature`: list, create, rename, delete manual spaces; add/remove cards (without deleting cards)
- [ ] 7.2 Implement smart spaces from a saved query string with dynamically computed, auto-updating membership
- [ ] 7.3 Allow a selected space to scope shuffle mode and focus the knowledge graph
- [ ] 7.4 Unit-test spaces (manual membership, smart-query recompute, shuffle scoping)

## 8. Capture (share-ingestion)

- [ ] 8.1 Add the share-extension target consuming the shared `Core`/`IngestClient` modules
- [ ] 8.2 Implement capture for URL, image, and text → enqueue ingestion with the correct card type; dismiss promptly
- [ ] 8.3 Implement the in-app quick-add entry point using the same ingestion path
- [ ] 8.4 Show optimistic pending cards in the library that reconcile when the enriched record arrives via live query
- [ ] 8.5 Verify offline capture queues and flushes on reconnect

## 9. Integration, polish, and verification

- [ ] 9.1 Wire state restoration: restore last tab + open detail on cold start from cache
- [ ] 9.2 Add feature flags so each capability can fall back to read-only/cache-only if the engine or Temporal entrypoint is unavailable
- [ ] 9.3 Theming pass and accessibility (Dynamic Type, VoiceOver labels, Reduce Motion respected across shuffle/graph)
- [ ] 9.4 End-to-end run against fixtures, then against the live SurrealDB endpoint once the engine schema is available
- [ ] 9.5 Maestro UI flows for capture → library appearance, shuffle, search, and space browsing
- [ ] 9.6 `openspec validate build-ios-app-shell --strict` passes and the build/test/lint suite is green before handoff
