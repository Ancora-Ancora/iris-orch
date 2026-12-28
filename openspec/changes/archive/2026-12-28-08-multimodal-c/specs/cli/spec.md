# Spec Delta

## ADDED Requirements

### Requirement: Comparison command
`iris.rag.compare_chunking FOLDER --questions FILE` SHALL compare `fixed` 800/100, `recursive` 800/100, `table` 800/100 and `table` 1200/100, or in their place those given with `--policy strategy:size:overlap`, at least two. It SHALL print the numbers of each and a line for each question. It SHALL exit 1 when a document, the questions or a Run failed.

#### Scenario: Chunkings of one's own
- **WHEN** it runs with `--policy recursive:300:50 --policy table:300:0`
- **THEN** only those two are compared

#### Scenario: Chunking not valid
- **WHEN** `--policy table:300` or `--policy other:300:0` is given
- **THEN** it ends with an error that names the option, before anything is read

### Requirement: Comparison without a key
Without `--live` the comparison SHALL need neither key nor network: simulated embeddings, the pages transcribed in the file of `--transcriptions`, and a simulated model that quotes the row of the value when a Segment found holds it. It SHALL say that it is simulated and decides nothing. A page to be looked at that the file does not have SHALL be an error.

#### Scenario: Simulated
- **WHEN** it runs on the corpus of the project without credentials and network
- **THEN** it prints the numbers, says that they are simulated, and exits 0

#### Scenario: Page not transcribed
- **WHEN** a page to be looked at is missing from the file
- **THEN** the error names document and page

### Requirement: Live comparison
With `--live` the comparison SHALL use the configured model and embeddings and the kept Readings. Before sending anything it SHALL say how many pages, Runs and texts leave the computer. At the end it SHALL name the file with its Runs.

#### Scenario: Told before
- **GIVEN** a folder with 5 pages never read, 10 questions and 4 chunkings
- **WHEN** it runs with `--live`
- **THEN** it says 5 pages and 40 Runs before the first request

#### Scenario: No key
- **WHEN** it runs with `--live` and without credentials
- **THEN** it exits 1 with no stack trace, and nothing is sent

### Requirement: Citations demo without a key
`iris.demo_multimodale citazioni` SHALL show, without key or network, four Citations of a value of a table, three of the right document and one that supports it, each with the reason.

#### Scenario: One in four
- **WHEN** it runs
- **THEN** only the Citation with row, column and value is said to support, the others say what is missing, and the exit code is 0

### Requirement: Headings beside a source at the terminal
Where the Citations of an answer are printed, one whose extract has headings that were not quoted SHALL be followed by them, after its words.

#### Scenario: Row of a table
- **GIVEN** an answer that quotes a row of a table without its headings
- **WHEN** its sources are printed
- **THEN** the line has the words quoted and then the headings of the columns

#### Scenario: Sentence
- **WHEN** the words quoted are not in a table
- **THEN** the line is as before
