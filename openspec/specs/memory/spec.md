# memory Specification

## Purpose
What IRIS keeps of a person across programs: Memories, found with Recall, and the Profile, present in every request; each Owner's apart, in one local file (ADR-0010).

## Requirements

### Requirement: Memories kept across Conversations
A Memory SHALL hold an identifier, a content, a kind, an origin and the instant it was written, none of them empty, and SHALL outlive the program (R1, R2, R3). The messages of a Conversation SHALL NOT become Memories by themselves.

#### Scenario: Memory complete (AC2)
- **WHEN** a Memory is written
- **THEN** it is kept with content, kind, origin and date, and its identifier is returned

#### Scenario: Empty field refused
- **WHEN** a Memory with a blank content, kind or origin is written
- **THEN** it is refused with an explicit error and nothing is kept

#### Scenario: After a restart (AC1)
- **GIVEN** a Memory `bevanda preferita: tè`, written by a program that then ended
- **WHEN** another program on the same file looks for `bevanda preferita`
- **THEN** it finds that Memory

### Requirement: Recall of Memories
Recall SHALL return at most the number of Memories asked, 5 by default, those with the largest share of the query's words, the more recent first among equals; one that shares no word SHALL NOT be returned (R4, R6). Case, accents and punctuation SHALL NOT count, nor words shorter than three letters when the query has longer ones. A blank query or a number below 1 SHALL be refused; one with no word finds nothing.

#### Scenario: At most as many as asked (AC3)
- **GIVEN** 40 Memories that hold `dentista`
- **WHEN** 3 are asked for `dentista`
- **THEN** 3 are returned

#### Scenario: Recent before old (AC4)
- **GIVEN** two Memories equally relevant, written a month apart
- **WHEN** they are recalled
- **THEN** the more recent comes first

#### Scenario: More relevant before recent
- **GIVEN** an old Memory with both words of the query and a recent one with one of them
- **WHEN** they are recalled
- **THEN** the old one comes first, and each says its relevance

#### Scenario: Nothing relevant
- **WHEN** no Memory shares a word with the query
- **THEN** none is returned

### Requirement: Profile of the person
The Profile SHALL hold preferences and known people, as names with a value, and stable facts, as short sentences. A change SHALL add or replace only the names given, never repeat a fact already there whatever its case, and refuse unknown fields, empty changes and an entry too long, keeping the Profile as it was (R9). The Profile SHALL hold at most 60 entries, each name, value and sentence of at most 200 characters; past that a change SHALL be refused saying that it is full.

#### Scenario: One preference changed (AC10)
- **GIVEN** a Profile with `dieta: vegana` and `città: Valencia`
- **WHEN** it receives the preference `città: Torino`
- **THEN** it holds `dieta: vegana` and `città: Torino`

#### Scenario: Fact already there (AC10)
- **WHEN** a stable fact already in the Profile is given again, in capitals
- **THEN** the Profile holds it once

#### Scenario: Unknown field (AC10)
- **WHEN** a change holds a field that the Profile does not have, the Owner included
- **THEN** it is refused with an explicit error and the Profile does not change

#### Scenario: Profile full
- **GIVEN** a Profile with 60 entries
- **WHEN** a new one is added
- **THEN** it is refused saying that the Profile is full, and one already there can still be replaced

### Requirement: Each Owner's data apart
Every Memory and every Profile SHALL belong to one Owner. A view of the memory SHALL be bound to its Owner when it is made and never change; what it reads, writes and orders SHALL be of that Owner only, the filter coming before order and limit (R8). Asking a view for another Owner's Profile, to read or to change, SHALL fail with a permission error that holds none of its data.

#### Scenario: Two Owners (AC7)
- **GIVEN** different Memories and Profiles written for A and for B
- **WHEN** B looks for a word of A's Memories
- **THEN** none of A's is returned

#### Scenario: Limit applied to the Owner's only (AC7)
- **GIVEN** 20 recent Memories of A and an old one of B, all relevant
- **WHEN** B asks for 5
- **THEN** B's one is returned

#### Scenario: Profile of someone else (AC7)
- **WHEN** B's view is asked for A's Profile
- **THEN** it fails with a permission error and nothing of A's Profile is returned

### Requirement: Memory readable from outside
What is kept SHALL be in one SQLite file that a standard client opens, with readable values and the Owner in every row (R7, ADR-0010). The file SHALL be readable and writable by its owner on the computer only. A write that fails SHALL be reported as an error, never as done.

#### Scenario: Read with a client (AC5)
- **GIVEN** a Memory and a Profile kept for `local`
- **WHEN** the file is read with a SQLite client
- **THEN** content, kind, origin, date, preferences and Owner are readable as text

#### Scenario: Write that fails
- **GIVEN** a file that cannot be written
- **WHEN** a Memory is written
- **THEN** it fails with an error and no identifier is returned

#### Scenario: Two programs at once
- **GIVEN** two programs open on the same file
- **WHEN** each adds a different preference
- **THEN** the Profile holds both

### Requirement: Live run across Conversations
A live run SHALL check with the real model that a preference told in one program is used in another, and that a city told in passing enters the Profile. Its outcome SHALL be recorded in `docs/live-runs.md`, with model, input and result, whatever it is.

#### Scenario: Preference told and used (AC1, AC9)
- **GIVEN** a new file
- **WHEN** one program is told `Vivo a Valencia e sono vegana` and a second one is asked what to cook
- **THEN** the run records whether the Profile was changed and whether the answer takes it into account
