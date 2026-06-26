## ADDED Requirements

### Requirement: Haptic shuffle discovery mode
The app SHALL provide a full-screen shuffle mode that presents one card at a time from the current set and lets the user reshuffle the deck, accompanied by haptic feedback on each reshuffle and reveal.

#### Scenario: Enter shuffle mode
- **WHEN** the user activates shuffle from the library
- **THEN** a full-screen shuffle surface presents a single randomly chosen card from the active set (respecting the current filter/space)

#### Scenario: Reshuffle on gesture
- **WHEN** the user flicks or shakes the device in shuffle mode
- **THEN** the deck is reshuffled and a new card is revealed
- **AND** a haptic pattern fires to punctuate the reveal

### Requirement: Unbiased shuffle ordering
The shuffle SHALL use an unbiased Fisher–Yates algorithm over the active card set so every ordering is equally likely.

#### Scenario: No immediate repeat
- **WHEN** the user reshuffles
- **THEN** the next revealed card is not the same card just shown, provided the active set has more than one card

#### Scenario: Single-card set
- **WHEN** the active set has exactly one card
- **THEN** shuffle reveals that card and reshuffling is a no-op without error

### Requirement: Haptic feedback calibration and graceful degradation
Haptic feedback SHALL use the device haptics engine when available and SHALL degrade gracefully when haptics are unavailable or disabled by the user or system.

#### Scenario: No haptics hardware or setting disabled
- **WHEN** the device lacks a haptics engine or the user/system has haptics disabled (e.g. Reduce Motion or system haptics off)
- **THEN** shuffle mode still functions visually
- **AND** no error is shown and no crash occurs

#### Scenario: Reveal feedback
- **WHEN** a card is revealed via shuffle on a haptics-capable device with haptics enabled
- **THEN** a calibrated haptic "reveal" pattern plays in sync with the visual transition
