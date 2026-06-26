## ADDED Requirements

### Requirement: Composable feature architecture
The app SHALL be structured as independent TCA `Reducer` features composed into a single root store, with each capability (library, shuffle, graph, search, spaces, capture) living in its own isolated module that can be built and tested in isolation.

#### Scenario: Feature isolation
- **WHEN** a developer builds or unit-tests a single feature module
- **THEN** that module compiles and its tests run without depending on sibling feature modules
- **AND** the feature exposes a `State`, `Action`, and `Reducer` with no shared mutable global state

#### Scenario: Root composition
- **WHEN** the app launches
- **THEN** the root reducer composes the feature reducers into one state tree
- **AND** all cross-feature communication flows through reducer actions and effects, not direct view-to-view calls

### Requirement: Root navigation structure
The app SHALL present a root `TabView` with Library, Graph, Search, and Spaces tabs, and SHALL drive intra-tab navigation and modal presentation from feature state.

#### Scenario: Tab switching preserves state
- **WHEN** the user switches from one tab to another and back
- **THEN** each tab's navigation stack and scroll position are preserved as held in feature state

#### Scenario: Modal presentation from state
- **WHEN** a feature sets its presentation state (e.g. a detail or shuffle presentation)
- **THEN** the corresponding screen is presented, and dismissing it clears that presentation state

### Requirement: Dependency injection for clients
The app SHALL access external services (SurrealDB reads, ingestion/mutation enqueue, haptics) only through TCA dependency clients, each with a live implementation and a test/preview implementation.

#### Scenario: Previewable and testable
- **WHEN** a feature is rendered in an Xcode preview or exercised in a unit test
- **THEN** its dependencies resolve to mock implementations returning fixtures
- **AND** no preview or test performs real network or hardware calls

### Requirement: App lifecycle and state restoration
The app SHALL restore the user's last-viewed tab and any open detail context on cold start when a cached snapshot exists.

#### Scenario: Cold start restoration
- **WHEN** the user relaunches the app after it was terminated
- **THEN** the app restores the previously selected tab
- **AND** renders cached content immediately before live data arrives
