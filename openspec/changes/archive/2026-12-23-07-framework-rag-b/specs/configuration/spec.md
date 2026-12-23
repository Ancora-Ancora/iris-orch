# configuration

## ADDED Requirements

### Requirement: Settings of the knowledge
`IRIS_EMBEDDING_MODEL` (default `text-embedding-3-small`), `IRIS_RETRIEVAL_MIN_SCORE` (default 0.3, a number from -1 to 1), `IRIS_DOCS` (default `documenti/` in the project) and `IRIS_INDEX` (default `data/knowledge/`) SHALL be read like the other settings. A threshold that is not such a number SHALL stop the start with an error.

#### Scenario: Threshold not valid (AC10)
- **WHEN** `IRIS_RETRIEVAL_MIN_SCORE` is `2` or `molto`
- **THEN** the command ends with an error naming it, before any request
