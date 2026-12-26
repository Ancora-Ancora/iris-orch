# Spec Delta

## MODIFIED Requirements

### Requirement: Initial tools
IRIS SHALL have five Tools everywhere (R4): `recall` and `search_web`, read-only; `save_note` and `set_reminder`, side effect; `send_message`, critical. In the agent loop it SHALL also have `read_archive`, read-only, which reads a portion of an archived result by reference, first line and number of lines, `read_document`, read-only, and, where a memory is given, `remember` and `update_profile`, side effect.

#### Scenario: Risk levels match the effects (AC2)
- **GIVEN** a new Mock store and valid arguments for each of the five Tools
- **WHEN** each one runs
- **THEN** the read-only ones leave the store unchanged
- **AND** the side-effect ones change only notes or reminders
- **AND** only the critical one adds a message to the Outbox

#### Scenario: Reading tool only in the agent loop
- **WHEN** `agent_hello` and `tools_hello` send their first request
- **THEN** the first offers nine Tools, `read_archive`, `read_document`, `remember` and `update_profile` included, and the second the five without them
- **AND** reading the Archive or a document asks nobody for an Approval

## ADDED Requirements

### Requirement: Origin of a note or a reminder
The model SHALL be told to write, in a note or a reminder taken from a document or an image, the name of the file it comes from.

#### Scenario: From a photo to reminders
- **GIVEN** a request with `appunti.png` attached and a scripted model that sets three reminders
- **WHEN** the Run ends
- **THEN** the store holds three reminders, each with `appunti.png` in its text
