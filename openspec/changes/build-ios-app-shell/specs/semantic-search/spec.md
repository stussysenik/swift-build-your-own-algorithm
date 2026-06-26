## ADDED Requirements

### Requirement: Text search over the library
The app SHALL provide a search surface that matches cards by title, content, and tags using SurrealDB full-text search, with results updating as the user types.

#### Scenario: Incremental text results
- **WHEN** the user types a query
- **THEN** matching cards appear, ranked by relevance
- **AND** results update incrementally as the query changes (debounced)

#### Scenario: No matches
- **WHEN** a query matches no cards
- **THEN** the search surface shows a clear no-results state

### Requirement: Semantic "see similar"
From a given card, the app SHALL surface semantically similar cards using SurrealDB vector similarity over embeddings.

#### Scenario: See similar from detail
- **WHEN** the user requests "see similar" on a card
- **THEN** the app returns the most similar cards by embedding distance, excluding the source card

#### Scenario: Card without an embedding
- **WHEN** the source card has no embedding yet
- **THEN** the app indicates similarity is unavailable for that card rather than showing an error

### Requirement: Offline search over cache
When offline, search SHALL fall back to local text matching over the cached card set.

#### Scenario: Offline query
- **WHEN** the user searches while offline
- **THEN** the app matches against cached cards by title, content, and tags
- **AND** indicates that results are limited to cached items
