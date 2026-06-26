## ADDED Requirements

### Requirement: Relationship graph visualization
The app SHALL render an interactive node-link graph where nodes represent cards, tags, and spaces, and edges represent the relationships between them sourced from SurrealDB graph relations.

#### Scenario: Render graph
- **WHEN** the user opens the graph tab
- **THEN** the app displays nodes for cards, tags, and spaces with edges connecting related items
- **AND** node appearance distinguishes cards from tags from spaces

#### Scenario: Empty or sparse graph
- **WHEN** there are no relationships to display
- **THEN** the graph shows an empty/encouraging state rather than a blank canvas

### Requirement: Force-directed layout computed off the main thread
The graph layout SHALL be computed with a force-directed simulation that runs off the main actor and publishes node positions for rendering, keeping the UI responsive.

#### Scenario: Responsive during layout
- **WHEN** the layout simulation is running
- **THEN** the main thread remains responsive to user input (panning, zooming)
- **AND** node positions update smoothly as the simulation settles

#### Scenario: Bounded node count
- **WHEN** the relationship set is large
- **THEN** the graph caps or clusters nodes (e.g. by space or tag) to maintain interactivity rather than rendering an unbounded number of nodes

### Requirement: Graph navigation and drill-in
The user SHALL be able to pan, zoom, and select a node, and selecting a card node SHALL open that card's detail.

#### Scenario: Select a card node
- **WHEN** the user taps a card node
- **THEN** the app opens that card's detail surface

#### Scenario: Focus a tag or space node
- **WHEN** the user taps a tag or space node
- **THEN** the graph emphasizes that node's neighborhood (its connected cards)
