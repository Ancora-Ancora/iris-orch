# Spec Delta

## MODIFIED Requirements

### Requirement: Ingestion of documents
`ingest(paths)` SHALL segment and index Markdown and text files by a configurable `ChunkPolicy` and report files and segments indexed and an error for each path that failed (R4). A failed file SHALL NOT count. One that cannot be read as a document SHALL leave no segments; one whose embeddings cannot be had SHALL keep those it had. A file indexed again SHALL replace its earlier segments.

#### Scenario: Missing path (AC7)
- **WHEN** a path that does not exist is given with a good one
- **THEN** it is in the errors, and the counts are those of the good one

#### Scenario: No paths
- **WHEN** no path is given
- **THEN** the counts are zero and there is no error

#### Scenario: Indexed again
- **GIVEN** a file already indexed and then shortened
- **WHEN** it is indexed again
- **THEN** none of its earlier segments is found

#### Scenario: No longer a document that can be read
- **GIVEN** a file already indexed, whose date is then made not valid
- **WHEN** it is indexed again
- **THEN** it is in the errors and none of its segments is found

#### Scenario: Embeddings that cannot be had
- **GIVEN** a file already indexed and then changed
- **WHEN** it is indexed again and its embeddings cannot be had
- **THEN** it is in the errors, and a search still finds its earlier segments
