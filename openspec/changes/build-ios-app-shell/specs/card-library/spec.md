## ADDED Requirements

### Requirement: Masonry grid of typed cards
The library SHALL display saved items as a masonry (variable-height) grid of cards, rendering each of the supported types (article, image, note, product, book) with a type-appropriate layout.

#### Scenario: Mixed-type rendering
- **WHEN** the library contains cards of different types
- **THEN** each card renders with its type-specific presentation (e.g. image cards show the image, note cards show text, product cards show price metadata)
- **AND** the grid lays out without overlapping or clipping at common iPhone and iPad widths

#### Scenario: Empty state
- **WHEN** the user has no cards
- **THEN** the library shows an empty state inviting the user to capture their first item

### Requirement: Card detail surface
Selecting a card SHALL open a detail surface showing its full content, source URL, tags, and metadata, with actions to archive, delete, and open the source.

#### Scenario: Open detail
- **WHEN** the user taps a card
- **THEN** a detail surface presents the card's full content and metadata
- **AND** dismissing it returns to the prior scroll position in the grid

### Requirement: Archive, delete, and restore lifecycle
The library SHALL support archiving a card, soft-deleting a card, and restoring it, reflecting the canonical `archived_at` / `deleted_at` states.

#### Scenario: Archive hides from main grid
- **WHEN** the user archives a card
- **THEN** it is removed from the default library grid
- **AND** remains retrievable from an archived view

#### Scenario: Soft delete and restore
- **WHEN** the user deletes a card
- **THEN** it is soft-deleted (not permanently destroyed) and hidden from default views
- **AND** the user can restore it within the app before any server-side purge

### Requirement: Live library updates
The library SHALL update in place as cards change via the data layer's live queries, without requiring a manual pull-to-refresh.

#### Scenario: New card appears live
- **WHEN** a newly ingested card arrives via live query
- **THEN** it animates into the grid in the correct sort position without a full reload
