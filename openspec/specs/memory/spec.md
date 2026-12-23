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
Recall SHALL return at most the number of Memories asked, 5 by default, the most relevant first, the more recent first among equals (R4, R6). By words, the relevance SHALL be the share of the query's words, and a Memory that shares none SHALL NOT be returned. Case, accents and punctuation SHALL NOT count, nor words shorter than three letters when the query has longer ones. A blank query or a number below 1 SHALL be refused; one with no word finds nothing, also by meaning.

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
- **GIVEN** Memories without a vector
- **WHEN** none shares a word with the query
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

### Requirement: Recall by meaning
When an embedding model is available, a Memory with a vector of that model SHALL be as relevant as the cosine similarity between its vector and the query's, and SHALL NOT be returned below 0.3, a constant of the project, even if it is the only one (R9). Any other Memory SHALL be compared by words as before. Vectors of different models SHALL never be compared. Number asked, order and Owner SHALL hold as before.

#### Scenario: No word in common (AC11)
- **GIVEN** simulated embeddings for which `vivo` and `abita` are close
- **WHEN** a Memory `L'utente abita a Valencia` is looked for with `città in cui vivo`
- **THEN** it is returned with its similarity as relevance

#### Scenario: Below the threshold (AC11)
- **GIVEN** one Memory only, whose similarity with the query is below 0.3
- **WHEN** it is looked for
- **THEN** nothing is returned

#### Scenario: Vector of another model (AC12)
- **GIVEN** a Memory whose vector was made by another model
- **WHEN** it is looked for with one of its words, and then without
- **THEN** only the first query returns it

#### Scenario: Same model as the documents (AC10)
- **WHEN** a command starts with `IRIS_EMBEDDING_MODEL` set
- **THEN** Memories and documents both use that model

### Requirement: Embeddings that fail
A Memory SHALL be kept also when its vector cannot be had, and SHALL then be found by words (R9). When the vector of a query cannot be had, Recall SHALL compare by words. The wait for the service SHALL be bounded and SHALL NOT keep the file busy.

#### Scenario: Failure while keeping (AC12)
- **GIVEN** embeddings that fail, or answer something that is not a vector
- **WHEN** a Memory is written
- **THEN** its identifier is returned and it is found by its words

#### Scenario: Failure while looking
- **GIVEN** a Memory with a vector and embeddings that now fail
- **WHEN** it is looked for with one of its words
- **THEN** it is returned

#### Scenario: No key
- **WHEN** a command runs without an OpenAI key
- **THEN** Memories are kept and found by words, with no error
