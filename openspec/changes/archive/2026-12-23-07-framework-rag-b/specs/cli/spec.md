# cli

## ADDED Requirements

### Requirement: Index command
`iris.rag.ingest` SHALL make the index hold the documents of the folder, removing those no longer there, and print files, segments and errors; with paths, only those SHALL be indexed. It SHALL say that the texts are sent to the embedding service, and exit 1 when a file failed.

#### Scenario: Document taken away
- **GIVEN** a folder indexed and then a file removed
- **WHEN** the command runs again
- **THEN** its segments are no longer in the index

### Requirement: Knowledge demo without a key
`iris.demo_conoscenza` SHALL show, with a simulated model and simulated embeddings, an answer with a citation that holds, a question without an answer in the documents, and two versions of a document, with and without a date limit.

#### Scenario: Without network
- **WHEN** the demo runs with no credentials and no network
- **THEN** it ends with exit 0
