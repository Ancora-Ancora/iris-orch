# Spec Delta

## MODIFIED Requirements

### Requirement: Index command
`iris.rag.ingest` SHALL make the index hold the documents of the folder, removing those no longer there, and print files, segments and errors; with paths, only those SHALL be indexed. It SHALL say that the texts are sent to the embedding service, and how many pages are to be sent to the model, before sending any; with more than 50, or than `--max-pages`, it SHALL send nothing. It SHALL exit 1 when a file failed.

#### Scenario: Document taken away
- **GIVEN** a folder indexed and then a file removed
- **WHEN** the command runs again
- **THEN** its segments are no longer in the index

#### Scenario: Pages to look at
- **GIVEN** a folder with a scan of 3 pages never read
- **WHEN** the command runs
- **THEN** it says that 3 pages are sent to the model, before the first is

#### Scenario: Too many pages
- **GIVEN** a folder with 60 pages to look at
- **WHEN** the command runs without `--max-pages`
- **THEN** nothing is sent, the index stays as it was, and the error names the option

## ADDED Requirements

### Requirement: Attaching from the terminal
`iris.agent_hello` SHALL attach the files given with `--allegato`, one for each use of the option. In `iris.chat` `/attach FILE` SHALL attach a file to the next request and say so on standard error. A file that cannot be attached SHALL be an error before any request.

#### Scenario: Photo with a request
- **WHEN** `iris.agent_hello --allegato appunti.png "Salva le attività"` runs
- **THEN** the first request to the model holds the image and its name

#### Scenario: Attached in the chat
- **WHEN** the person writes `/attach appunti.png` and then a request
- **THEN** that request holds the image and the one after adds none

#### Scenario: File missing
- **WHEN** the file does not exist
- **THEN** `agent_hello` exits 1 with no stack trace, and the chat goes on

### Requirement: Reading demo without a key
`iris.demo_multimodale` SHALL show, with a simulated model, both Readings of the same table, the Reading chosen for each fixture with its rule, and its cost.

#### Scenario: Without network
- **WHEN** the demo runs with no credentials and no network
- **THEN** it ends with exit 0
