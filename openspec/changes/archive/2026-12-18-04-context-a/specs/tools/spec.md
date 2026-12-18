# Spec Delta

## ADDED Requirements

### Requirement: Results that can always be sent
Characters that cannot be encoded as UTF-8, in the text a Tool returns, SHALL each be replaced by `U+FFFD` before the outcome is recorded; everything else SHALL pass unchanged and the outcome stays a success.

#### Scenario: Result with an unpaired surrogate
- **GIVEN** a Tool that returns a text holding the unpaired surrogate `U+DCFF`
- **WHEN** it is called
- **THEN** its outcome has no error and holds `U+FFFD` in that place, with the rest identical
- **AND** the next request can be encoded and sent

## MODIFIED Requirements

### Requirement: Initial tools
IRIS SHALL have exactly five Tools (R4): `recall` and `search_web`, read-only; `save_note` and `set_reminder`, side effect; `send_message`, critical. In the agent loop it SHALL also have a sixth, `read_archive`, read-only, which reads a portion of an archived result by reference, first line and number of lines.

#### Scenario: Risk levels match the effects (AC2)
- **GIVEN** a new Mock store and valid arguments for each of the five Tools
- **WHEN** each one runs
- **THEN** the read-only ones leave the store unchanged
- **AND** the side-effect ones change only notes or reminders
- **AND** only the critical one adds a message to the Outbox

#### Scenario: Reading tool only in the agent loop
- **WHEN** `agent_hello` and `tools_hello` send their first request
- **THEN** the first offers six Tools, `read_archive` included, and the second the five without it
- **AND** reading the Archive asks nobody for an Approval
