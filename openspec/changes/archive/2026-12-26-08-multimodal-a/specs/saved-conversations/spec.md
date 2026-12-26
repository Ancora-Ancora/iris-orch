# Spec Delta

## ADDED Requirements

### Requirement: Attachments of a saved Conversation
A Checkpoint SHALL hold the names of the Attachments, not their content. Taken up again, the Conversation SHALL send the images still in its messages. One whose file is no longer there SHALL be replaced, for the model, by a line that says so.

#### Scenario: Taken up again with its image
- **GIVEN** a saved Conversation with an image
- **WHEN** another program takes it up and a request is sent
- **THEN** the request holds the image

#### Scenario: File deleted meanwhile
- **GIVEN** the same Conversation, whose file the person deleted
- **WHEN** a request is sent
- **THEN** the Run goes on, and the model is told that `appunti.png` is no longer there

#### Scenario: Saved before the Attachments
- **WHEN** a Conversation saved by an earlier version is taken up
- **THEN** its messages are the same
