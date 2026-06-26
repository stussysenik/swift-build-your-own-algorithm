## ADDED Requirements

### Requirement: Share extension capture
The app SHALL ship an iOS share extension that accepts URLs, images, and text shared from other apps and submits them for ingestion.

#### Scenario: Share a URL
- **WHEN** the user shares a URL from another app to the extension
- **THEN** the extension captures the URL and enqueues an ingestion workflow
- **AND** the share sheet dismisses promptly without blocking on enrichment

#### Scenario: Share an image or text
- **WHEN** the user shares an image or selected text
- **THEN** the extension captures the payload and enqueues ingestion with the appropriate card type

### Requirement: Asynchronous enrichment via Temporal
Captured content SHALL be enriched server-side (scrape, auto-tag, embed) through the ingestion workflow; the extension SHALL NOT perform enrichment itself.

#### Scenario: Enrichment completes later
- **WHEN** content is captured and the workflow is enqueued
- **THEN** the enriched card appears in the host app's library via live query once the workflow completes
- **AND** the host app may show an optimistic pending card in the interim

#### Scenario: Capture while offline
- **WHEN** the user shares content while the device is offline
- **THEN** the capture is queued locally and the ingestion request is submitted when connectivity returns

### Requirement: Shared core between extension and host app
The share extension and host app SHALL share model and client code (cards, `IngestClient`) through common Swift Package modules to avoid divergence.

#### Scenario: Single source of truth for models
- **WHEN** the card model or ingestion contract changes
- **THEN** both the host app and the extension consume the same updated module without duplicated definitions

### Requirement: Quick-add within the host app
The host app SHALL also provide an in-app quick-add entry point that uses the same ingestion path as the share extension.

#### Scenario: In-app quick add
- **WHEN** the user adds content via the in-app quick-add
- **THEN** it is submitted through the same `IngestClient` ingestion workflow as the share extension
