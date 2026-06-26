## Why

The "build your own algorithm" / mymind-clone product family has many web spokes (Next.js, Nuxt, Redwood, Laravel) but no native iOS client. The data is moving off the Hetzner-hosted Postgres/Supabase layer onto **SurrealDB Cloud** (a multi-paradigm document + graph + vector engine) with Temporal workers owning ingestion. We need a native iOS **app-shell**: a thin, "dumb lens" client that renders the central library, lets the user discover by feel (haptic shuffle), explore relationships as a graph, and capture new content — all on top of the new engine instead of the legacy backend.

## What Changes

- Stand up a new native iOS app (SwiftUI + **The Composable Architecture**) structured as composable feature modules so the surface scales without a monolith.
- Connect the app directly to **SurrealDB** for reads (live queries over WebSocket) and enqueue **Temporal** workflows for heavy mutations (ingest/enrich), per the established hub-and-spoke architecture. **BREAKING** vs. legacy: the app targets the SurrealDB engine, not the Hetzner/Supabase REST layer.
- Render the saved-item **library** as a masonry grid of typed cards (article/image/note/product/book) with a detail surface, archive, and delete/restore.
- Add **shuffle mode**: a Core Haptics–driven discovery flow that reshuffles the deck on a flick/shake and punctuates each reveal with calibrated haptic feedback.
- Add an interactive **knowledge graph** view of card ↔ tag ↔ space relationships, sourced from SurrealDB graph edges.
- Add **semantic search** (text + vector "see similar") backed by SurrealDB full-text and vector indexes.
- Add **spaces**: manual collections and smart spaces (saved query strings).
- Add a **share extension** to capture URLs/images/text from other apps and enqueue an ingestion workflow.

## Capabilities

### New Capabilities
- `ios-app-shell`: Root TCA composition — feature-module boundaries, navigation/tab structure, dependency-client injection, theming, and app lifecycle/state restoration.
- `surreal-data-layer`: Typed SurrealDB client — session/auth, live queries, local cache for offline reads, and Temporal mutation enqueue contract.
- `card-library`: Masonry grid of typed cards, detail surface, and archive/delete/restore lifecycle.
- `shuffle-haptics`: Haptic-driven shuffle/discovery mode over the current card set.
- `knowledge-graph`: Interactive force-directed graph of card/tag/space relationships.
- `semantic-search`: Text and vector ("see similar") search over the library.
- `spaces`: Manual collections and smart (saved-query) spaces.
- `share-ingestion`: iOS share extension that captures content and enqueues an ingestion workflow.

### Modified Capabilities
<!-- Greenfield app; no existing specs in this repo to modify. -->

## Impact

- **New code**: Xcode project/workspace, SwiftUI + TCA app target, a share-extension target, and Swift Package modules per feature capability.
- **Dependencies**: `swift-composable-architecture` (TCA), SurrealDB Swift access (SDK or WebSocket/RPC client), Core Haptics, Swift Charts/Canvas for the graph.
- **External systems**: SurrealDB Cloud endpoint and Temporal entrypoint (owned by the separate engine repo). The app assumes those expose the card/space schema and an ingestion workflow; it does not provision them.
- **Out of scope**: the engine/worker repo, the SurrealDB schema migration itself, and web-spoke changes.
