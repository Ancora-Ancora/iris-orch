# memory

## ADDED Requirements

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

## MODIFIED Requirements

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
