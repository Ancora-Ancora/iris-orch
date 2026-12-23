## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Local only
The store SHALL work without network or credentials. The one in memory SHALL use no file, and its content is lost when the program ends.

#### Scenario: Separate stores
- **WHEN** an element is added to one store
- **THEN** another store in the same program does not hold it
