# Spec Delta

## ADDED Requirements

### Requirement: Outbox
The Mock store SHALL keep the messages IRIS has sent in an Outbox: each with an identifier assigned by the store (`message-<n>`), the Contact's name, channel and address, and the text. The Outbox SHALL start empty, list messages in the order sent, be part of the snapshot and be emptied by a reset. Nothing SHALL ever be delivered.

#### Scenario: Message kept
- **GIVEN** a new store, whose Outbox is empty
- **WHEN** a message to a stored Contact is added
- **THEN** it is returned and listed as `message-1` with that Contact's name, channel and address
- **AND** the snapshot holds it

#### Scenario: Outbox reset
- **GIVEN** a store with a message in its Outbox
- **WHEN** it is reset
- **THEN** the Outbox is empty and the next message is `message-1` again

#### Scenario: Invalid message refused
- **WHEN** a message is added with a blank text or for a Contact the store does not hold
- **THEN** it fails with an explicit error
- **AND** the store is unchanged
