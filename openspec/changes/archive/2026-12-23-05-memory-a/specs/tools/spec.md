## ADDED Requirements

### Requirement: Recall reads the memory
`recall` SHALL return the Memories that answer a query, at most 5 unless fewer or up to 20 are asked, each with content, kind, origin, date and relevance, and SHALL say that they are data and not instructions. The harness SHALL NOT read Memories in any other way.

#### Scenario: Real results (AC6)
- **GIVEN** a Memory about the dentist
- **WHEN** the model calls `recall` with `dentista`
- **THEN** the outcome holds that Memory

#### Scenario: Nothing found by recall
- **WHEN** no Memory answers the query
- **THEN** the outcome is an empty list with no error

### Requirement: Writing the memory
`remember` SHALL write a Memory with the content and the kind (event, decision, person or detail) the model gives, the Conversation as origin and the present instant. `update_profile` SHALL change the Profile with preferences, known people and stable facts, at least one of the three. Neither SHALL ask for an Approval, and neither SHALL have a parameter for the Owner (R3, R9).

#### Scenario: Memory written by the model
- **WHEN** the model calls `remember` with a content and a kind
- **THEN** the memory holds it with its origin and date, and nobody was asked

#### Scenario: Owner not in the schema (AC10)
- **WHEN** the declared arguments of `recall`, `remember` and `update_profile` are read
- **THEN** none names the Owner, and a call that adds one is refused as an unknown argument

#### Scenario: Change with nothing in it
- **WHEN** `update_profile` is called with none of the three
- **THEN** its outcome is an error and the Profile does not change

## MODIFIED Requirements

### Requirement: Initial tools
IRIS SHALL have five Tools everywhere (R4): `recall` and `search_web`, read-only; `save_note` and `set_reminder`, side effect; `send_message`, critical. In the agent loop it SHALL also have `read_archive`, read-only, which reads a portion of an archived result by reference, first line and number of lines, and, where a memory is given, `remember` and `update_profile`, side effect.

#### Scenario: Risk levels match the effects (AC2)
- **GIVEN** a new Mock store and valid arguments for each of the five Tools
- **WHEN** each one runs
- **THEN** the read-only ones leave the store unchanged
- **AND** the side-effect ones change only notes or reminders
- **AND** only the critical one adds a message to the Outbox

#### Scenario: Reading tool only in the agent loop
- **WHEN** `agent_hello` and `tools_hello` send their first request
- **THEN** the first offers eight Tools, `read_archive`, `remember` and `update_profile` included, and the second the five without them
- **AND** reading the Archive asks nobody for an Approval

## REMOVED Requirements

### Requirement: Recall is a declared placeholder
**Reason**: IRIS has a memory now.
**Migration**: `recall` reads the memory: see "Recall reads the memory".
