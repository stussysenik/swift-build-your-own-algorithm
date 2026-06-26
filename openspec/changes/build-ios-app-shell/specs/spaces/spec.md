## ADDED Requirements

### Requirement: Manual spaces
The app SHALL let users create named spaces (collections) and add or remove cards from them, reflecting the canonical `spaces` schema.

#### Scenario: Create and populate a space
- **WHEN** the user creates a space and adds cards to it
- **THEN** the space lists exactly those cards
- **AND** removing a card from a space does not delete the card from the library

#### Scenario: Browse a space
- **WHEN** the user opens a space
- **THEN** the app shows that space's cards in the masonry grid

### Requirement: Smart spaces
The app SHALL support smart spaces defined by a saved query string (e.g. `type:article tag:design`) whose membership is computed dynamically rather than stored as a fixed list.

#### Scenario: Smart space auto-updates
- **WHEN** a new card matches a smart space's query
- **THEN** the card appears in that smart space without manual assignment

#### Scenario: Edit smart query
- **WHEN** the user edits a smart space's query
- **THEN** the space's membership recomputes to match the new query

### Requirement: Spaces drive shuffle and graph scope
A selected space SHALL be usable as the active scope for shuffle mode and as a focus in the knowledge graph.

#### Scenario: Shuffle within a space
- **WHEN** the user enters shuffle mode from within a space
- **THEN** the shuffle deck is limited to that space's cards
