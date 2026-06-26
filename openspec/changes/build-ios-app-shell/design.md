## Context

This is the native iOS spoke in a hub-and-spoke product. The hub is the SurrealDB "engine" (document + graph + vector) plus a Temporal worker fleet that owns scraping, auto-tagging, and embeddings — both deployed on robust infrastructure (Hetzner / Temporal Cloud). The legacy data layer (Hetzner-hosted Postgres/Supabase) is being retired; the canonical schema is `cards` (typed saved items with tags, metadata, vector embedding, soft-delete/archive) and `spaces` (manual + smart/saved-query collections), now expressed in SurrealDB as records plus graph edges.

The iOS app is a **dumb lens**: it reads from SurrealDB and enqueues mutations as Temporal workflows. It must scale across many surfaces (library, shuffle, graph, search, spaces, capture) without collapsing into a monolithic view controller, which is why TCA is the spine.

Constraints: iOS 17+ (Observation, `@Observable`, Swift Charts, `SensoryFeedback`), Swift 6 concurrency, a share extension that shares code with the host app, and a network layer that tolerates flaky connectivity (live queries + local cache).

## Goals / Non-Goals

**Goals:**
- A composable TCA architecture where each capability is an isolated `Reducer` feature wired into a root store, so features can be built and tested in parallel.
- A single typed data client (`SurrealClient`) injected via TCA dependencies, mockable for previews and tests.
- Discovery-by-feel (haptic shuffle) and relationship exploration (graph) as first-class surfaces, not afterthoughts.
- Reads stay responsive offline via a local cache; mutations are durable via Temporal.

**Non-Goals:**
- Building or migrating the SurrealDB schema, the Temporal workers, or the engine repo (owned elsewhere).
- Real-time multi-user collaboration / presence.
- Android or web (other spokes already exist).
- On-device embedding generation (embeddings come from the engine).

## Decisions

1. **The Composable Architecture (TCA) over vanilla MVVM/Observation.**
   Rationale: the app has 8 interacting surfaces sharing one data layer; TCA gives a single state tree, explicit effects, dependency injection, and exhaustive testability. Alternatives: plain `@Observable` MVVM (less ceremony, but ad-hoc effect/DI story that frays at this surface count) and Redux-on-Combine (TCA supersedes it with structured concurrency). Each capability is a `@Reducer` feature; the root composes them and owns navigation.

2. **Navigation via a root `TabView` + per-tab `StackState`/`@Presents`.**
   Tabs: Library, Graph, Search, Spaces. Shuffle is a full-screen presentation launched from Library; capture is the share extension + a quick-add sheet. Tree-based navigation state lives in feature reducers so deep-link and state restoration are mechanical.

3. **One `SurrealClient` dependency, two access modes.**
   Reads use SurrealDB **live queries** over WebSocket (push updates into feature state); one-shot reads use RPC `query`. Mutations do **not** write SurrealDB directly — they call an `IngestClient` that enqueues a Temporal workflow (e.g. `ingestCard`, `enrichCard`) and then rely on the live query to reflect the result. This preserves the "UI never owns heavy logic" rule. Alternative considered: direct SurrealDB writes from the app — rejected because enrichment (scrape/tag/embed) must run server-side and durably.

4. **Local cache via a lightweight store (SwiftData or a Codable snapshot) keyed by card id.**
   The cache backs offline reads and instant cold-start; live queries reconcile on reconnect. SwiftData is the default for queryable local persistence; a plain Codable cache is the fallback if SwiftData friction with TCA proves high.

5. **Shuffle = Fisher–Yates over the in-memory deck + Core Haptics.**
   Deterministic, unbiased shuffle (mirrors the `fisher-yates-shuffle` family work). Haptics use `CHHapticEngine` for the reveal "thunk" and `SensoryFeedback` for lighter ticks; a flick gesture or device shake triggers a reshuffle. Graceful no-op on devices without haptics.

6. **Graph rendering with a Canvas + a force-directed layout computed off the main actor.**
   Nodes = cards/tags/spaces; edges = SurrealDB graph relations. Layout (a small spring/repulsion simulation) runs in a background `Task` and publishes positions; `Canvas` draws. Swift Charts is insufficient for arbitrary node-link graphs, so we hand-roll the layout but keep it bounded (cap node count, cluster by space/tag).

7. **Share extension shares a Swift Package core with the host app.**
   The extension captures URL/image/text, writes a minimal pending record, and enqueues the ingestion workflow via the shared `IngestClient`; enrichment completes server-side. Shared code (models, clients) lives in SPM modules consumed by both targets.

## Risks / Trade-offs

- **SurrealDB Swift access maturity** → If a first-class Swift SDK is unavailable/unstable, implement a thin WebSocket RPC client against SurrealDB's documented protocol behind the `SurrealClient` interface; the rest of the app is insulated.
- **Live-query churn re-rendering large grids** → Batch/debounce live updates and diff by id so only changed cards re-render; cap graph node count.
- **Temporal-mediated mutations feel laggy** (no optimistic local write) → Show an optimistic "pending" card immediately, reconcile when the live query returns the enriched record.
- **Engine contract drift** (schema/workflow names change upstream) → Pin the contract in `surreal-data-layer` specs and a single types module; a mismatch fails in one place, not across features.
- **Haptics/Core Haptics availability and battery** → Feature-detect, degrade to `SensoryFeedback`, and respect Reduce Motion / system haptic settings.
- **Offline mutations** → Queue enqueue-requests locally and flush on reconnect; reads always work from cache.

## Migration Plan

1. Scaffold the Xcode workspace, SPM feature modules, and the `SurrealClient`/`IngestClient` dependency interfaces with mock live implementations (app runs against fixtures end-to-end before the engine is reachable).
2. Point `SurrealClient` at the SurrealDB Cloud endpoint once the engine repo's schema is live; validate the card/space contract against fixtures.
3. Ship read surfaces (library, search, graph, spaces) first; they only need read access and degrade gracefully.
4. Wire mutations (quick-add, share extension, archive/delete) to Temporal once the ingestion workflow is published.
5. Rollback: feature-flag each capability; the app can fall back to cache-only/read-only if the engine or Temporal entrypoint is unavailable. No legacy Hetzner/Supabase path is added — this app is SurrealDB-only by design.

## Open Questions

- Which SurrealDB auth model (scope/token) will the engine expose to public clients, and does it support per-user row scoping for a future multi-user mode?
- Is there a first-class SurrealDB Swift SDK we should adopt, or do we own a WebSocket RPC client?
- Does the engine expose graph edges (card↔tag, card↔space, card↔card "similar") as queryable relations, or must the app derive some client-side?
- Temporal entrypoint shape for clients: direct Temporal client, or a thin BFF endpoint that enqueues on the app's behalf?
