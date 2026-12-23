# tools

## ADDED Requirements

### Requirement: Real search
With the real search, `search_web` SHALL keep name, parameters, risk and form of the results of the simulated one (R10, ADR-0016). Each result SHALL hold title, address and text of a source, and a text without an address SHALL be left out. Its outcome SHALL say that it is not simulated. A search with no source SHALL say so in its outcome, with no result. A failure of the service SHALL be a failed outcome, never an empty one.

#### Scenario: Same declaration (AC13)
- **WHEN** the two versions are compared
- **THEN** name, parameters and risk are equal

#### Scenario: Pages with their address
- **GIVEN** an injected transport whose answer ties two passages to two addresses and leaves one without
- **WHEN** the model searches
- **THEN** the outcome holds the two with title, address and text, and not the third

#### Scenario: Nothing found (AC13)
- **GIVEN** an injected transport whose answer names no source
- **WHEN** the model searches
- **THEN** the outcome holds no result and says that no source was found and that nothing must be made up

#### Scenario: Service down
- **GIVEN** a transport that fails
- **WHEN** the model searches
- **THEN** the outcome is failed, without the text of the service's error

### Requirement: Live run of the search
A live run SHALL ask for a recent fact with the real search and check that the answer gives a source with its address. Its outcome SHALL be recorded in `docs/live-runs.md`, whatever it is.

#### Scenario: Recent fact
- **WHEN** the live run asks for a recent fact
- **THEN** the record holds model, question, addresses and outcome
