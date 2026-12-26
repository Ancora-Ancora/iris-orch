# saved-conversations Specification

## Purpose
Conversations kept in the file with their Archive, each Owner's apart, to be taken up again by any program of IRIS without passing anything to a new one.

## Requirements

### Requirement: Checkpoint of a Conversation
IRIS SHALL save a Conversation, when asked by the program, under an identifier for its Owner: its messages, with their calls and Protected marks, when it was saved, and its Archive (R2). Saving again under the same identifier SHALL replace the whole Checkpoint or, when it fails, leave the one before. A write that fails SHALL be an error, never a save reported as done.

#### Scenario: After a restart (AC8)
- **GIVEN** a Conversation saved with a message that names an archived result
- **WHEN** the file is opened by another program and the Conversation is loaded
- **THEN** its messages are the same and `read_archive` reads the archived result

#### Scenario: Conversation never saved
- **WHEN** an identifier never saved is loaded
- **THEN** nothing is returned, and its Archive is empty

#### Scenario: Save that fails
- **GIVEN** a saved Conversation and a file that cannot be written any more
- **WHEN** it is saved again
- **THEN** it fails with an error and the Checkpoint of before is still there

#### Scenario: Readable from outside
- **WHEN** the file is read with a SQLite client
- **THEN** messages, archived texts and Owner are readable as text

### Requirement: No program erases what another saved
A program going on with a saved Conversation SHALL NOT replace a Checkpoint that another program saved after it read its own. The page SHALL then go on as a new Conversation, saved with all its messages; the chat SHALL say so and ask for a new name.

#### Scenario: Page and chat on the same Conversation
- **GIVEN** a Conversation open in the page, taken up again and saved by another program meanwhile
- **WHEN** the next Run of the page ends
- **THEN** both are saved, each with its own messages, and the page goes on with its own

### Requirement: Nothing passes to a new Conversation
A new Conversation SHALL start with no messages and an empty Archive, whatever is saved.

#### Scenario: New one after a saved one (AC8)
- **GIVEN** a saved Conversation with an archived result
- **WHEN** a new Conversation sends its first request
- **THEN** the request holds none of the saved messages, and the reference of the archived result is unknown to it

### Requirement: Each Owner's Conversations apart
Loading, saving and listing SHALL reach only the Conversations of the Owner, also when two Owners use the same identifier (R8).

#### Scenario: Same identifier (AC7)
- **GIVEN** A and B who each saved a Conversation as `cena`, with an archived text each
- **WHEN** each loads and lists after a restart
- **THEN** each finds only their own messages, archived text and list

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
