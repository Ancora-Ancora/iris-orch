# mock-store Specification

## Purpose

Gives IRIS a local, deliberately fictitious archive of notes, reminders and contacts, so that tools, exercises and tests act on controlled data and always get the same results.

## Requirements

### Requirement: Known initial state
The Mock store SHALL start from a fixed initial state holding notes, reminders and Contacts with fixed identifiers and dates, and SHALL be able to return to it at any time (R5).

#### Scenario: Initial content
- **WHEN** a new store is created
- **THEN** it holds the declared notes, reminders and contacts, with their exact identifiers and dates
- **AND** each of the three kinds has at least two elements

#### Scenario: Reset
- **GIVEN** a store on which elements were added and a reminder was completed
- **WHEN** it is reset
- **THEN** its content equals that of a new store
- **AND** the next added element gets the same identifier and date as in a new store

### Requirement: Same operations, same results
From the same initial state, the same sequence of operations SHALL produce identical results, whatever the machine, the day or the time zone (R6).

#### Scenario: Repeated sequence (AC5)
- **GIVEN** a known sequence of reads and writes
- **WHEN** it runs, the store is reset, and it runs again
- **THEN** the results of every operation and the final content are identical, identifiers and dates included

#### Scenario: Real clock not used
- **WHEN** a note is added
- **THEN** its creation date comes from the store's own clock, which starts at a fixed instant and advances one minute per note added

### Requirement: Adding elements
The store SHALL add notes (content, tags), reminders (text, due date) and Contacts (name, channel, address), assign the identifier itself, in sequence per kind (`note-<n>`, `reminder-<n>`, `contact-<n>`), and return the stored element.

#### Scenario: Identifier assigned by the store
- **GIVEN** a new store
- **WHEN** two notes are added
- **THEN** they get the two numbers following the highest one of the initial notes

#### Scenario: New reminder is not done
- **WHEN** a reminder is added
- **THEN** it is returned and listed as not done

#### Scenario: Invalid element refused
- **WHEN** an element is added with a blank text, a date without offset or an unknown channel
- **THEN** it fails with an explicit error
- **AND** the store is unchanged, and the next valid element gets the identifier and date it would have had

### Requirement: Listing in a declared order
The store SHALL list notes by creation date, reminders by due date and Contacts by name ignoring case, with ties in order of insertion.

#### Scenario: Reminders by due date
- **GIVEN** reminders added out of order, with due dates in different offsets
- **WHEN** reminders are listed
- **THEN** they come ordered by instant, done ones included

#### Scenario: Ties
- **GIVEN** more than ten reminders with the same due date
- **WHEN** they are listed
- **THEN** they come in the order they were added

### Requirement: Searching notes and contacts
The store SHALL find notes by text contained in their content or tags, and Contacts by text contained in their name, ignoring case, in listing order.

#### Scenario: Note found by content or tag
- **WHEN** notes are searched for a word present in the content of one and in a tag of another, with different case
- **THEN** both are returned

#### Scenario: Contact found by name
- **WHEN** contacts are searched for part of a name, with different case
- **THEN** every contact whose name contains it is returned

#### Scenario: Nothing found
- **WHEN** a search matches nothing
- **THEN** an empty list is returned

#### Scenario: Blank search
- **WHEN** a search text is blank
- **THEN** it fails with an explicit error

### Requirement: Completing a reminder
The store SHALL mark a reminder as done by its identifier and return it; completing it again SHALL leave it done.

#### Scenario: Reminder completed
- **WHEN** an existing reminder is completed, once or twice
- **THEN** it is returned and listed as done

#### Scenario: Unknown reminder
- **WHEN** an identifier that does not exist is completed
- **THEN** it fails with an explicit error naming the identifier
- **AND** the store is unchanged

### Requirement: Stored data protected
Changing a value received from the store SHALL NOT change the store's content.

#### Scenario: Returned value changed
- **GIVEN** an element or a snapshot obtained from the store
- **WHEN** the caller changes it, for example adding a tag to its list
- **THEN** reading the store again gives the original content

### Requirement: Snapshot
The store SHALL return its whole content as plain data that can be written as JSON and compared for equality.

#### Scenario: Snapshot compared
- **WHEN** the snapshots of two new stores are taken
- **THEN** they are equal and can be written as JSON

### Requirement: Local only
The store SHALL work without network or credentials. The one in memory SHALL use no file, and its content is lost when the program ends.

#### Scenario: Separate stores
- **WHEN** an element is added to one store
- **THEN** another store in the same program does not hold it

### Requirement: Determinism check without a key
`python -m iris.mock_backend` SHALL run a known sequence twice, with a reset in between, and say whether the results are identical.

#### Scenario: Determinism shown
- **WHEN** the command runs
- **THEN** it prints the content after the sequence and `Identical results: True`
- **AND** the exit code is 0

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

### Requirement: Kept store
A second store with the same operations, rules and initial state SHALL keep its content in the file of the memory, for one Owner (R10). Its notes SHALL be dated with the real clock. The store in memory SHALL stay the one of the tests, of the demos and of `tools_hello`.

#### Scenario: Note after a restart (AC11)
- **GIVEN** a note, a reminder done, a Contact and a message added by a program that then ended
- **WHEN** another program opens the store of the same Owner
- **THEN** it lists them as they were, and the next note gets the next identifier

#### Scenario: Stores of two Owners (AC11)
- **WHEN** A adds a note
- **THEN** B's store does not hold it

#### Scenario: Same rules
- **WHEN** the operations of the store in memory are repeated on a kept one
- **THEN** results and errors are the same, dates of the notes aside, and an operation refused leaves the file unchanged
