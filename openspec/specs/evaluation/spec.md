# evaluation Specification

## Purpose
How IRIS is measured: cases on the result and on the path, the suite that runs them and the reports it leaves.

## Requirements

### Requirement: Evaluation cases
A case SHALL hold an identifier, an input, its expectations and whether they concern the result, the path or both (R1). An expectation that is not one of those the program can check, a kind that does not match them, or a case without expectations SHALL be an error when it is read, naming the file (R4).

#### Scenario: Expectation that cannot be checked (AC5)
- **GIVEN** a case with `"qualita": "la risposta deve essere buona"`
- **WHEN** the cases are read
- **THEN** it is an error that names the file and the expectation

### Requirement: Evaluation of result and path
An evaluation SHALL check each expectation, on the answer shown and the Stop reason for the result (R2), and on Tools used, their order, their outcomes and the number of Turns for the path (R3). It SHALL pass only if all are met; the score is the share met, and the notes say each one not met. A judge SHALL be used only for the expectation that asks for it, with a rubric of one criterion (R4).

#### Scenario: Right answer, wrong path (AC2)
- **GIVEN** a case that expects a text and the use of `recall`
- **WHEN** the Run gives the text without `recall`
- **THEN** it fails with score 0.5, the result passed and the path did not

#### Scenario: Judge used through the rubric
- **GIVEN** a case with `judge` and a simulated judge
- **THEN** one request is sent, and its verdict and reason decide the expectation

### Requirement: Suite and report
The suite SHALL run every case and give how many passed and failed, tokens and duration summed, and for each case its outcome with the identifier of its Run (R5). A case whose Run cannot be had SHALL fail without stopping the others.

#### Scenario: Sums (AC6)
- **GIVEN** two Runs of 2 and 3 seconds
- **THEN** the report gives 5 seconds and the sum of the tokens

#### Scenario: One case breaks
- **GIVEN** three cases, the second of which raises
- **THEN** the report has three outcomes, the second failed with the reason

### Requirement: Cases of the project
`evals/` SHALL hold at least five cases, among them one on the path, one on the memory across separate Conversations and one on the choice of the Tool. Each case SHALL run on its own new file and store, and they SHALL pass with the simulated model without network or credentials.

#### Scenario: Memory across Conversations (AC3)
- **GIVEN** a case with an earlier Conversation that remembers a fact
- **WHEN** it runs
- **THEN** the later one, a new program on the same file, finds the fact with `recall`

#### Scenario: Choice of the Tool (AC4)
- **WHEN** the model uses a Tool the case excludes
- **THEN** the case fails on the path

### Requirement: Reports kept apart
Each run of the suite SHALL write a new report, never overwriting one, with instant, simulated or live, model, versions, the cases as they were, and every outcome with its whole Run (R8, ADR-0013). These Runs SHALL NOT be among those of the Owner. Failed attempts SHALL stay.

#### Scenario: Two runs
- **WHEN** the suite runs twice, the first time with a failed case
- **THEN** there are two reports and the first still shows the failure

#### Scenario: From a line to its Trace
- **GIVEN** a report
- **WHEN** the start of a Run's identifier is given to the command
- **THEN** it prints that Run Turn by Turn

### Requirement: Case on two versions of a document
The cases of the project SHALL hold one on a small corpus with two dated versions of a document that give a different value (R13).

#### Scenario: Version in force (AC16)
- **WHEN** the suite runs
- **THEN** the case passes only if the answer gives the latest value with a citation of that version that holds, and the earlier value only with its date

### Requirement: Comparison of chunkings
IRIS SHALL compare chunkings on the same documents and questions (R11). For each chunking the documents SHALL be indexed anew in an index thrown away at the end, never that of the person, and each question SHALL be a new Conversation with nothing kept from the others, answered through `search_docs` with the number of passages and the threshold of IRIS.

#### Scenario: Nothing of the person is touched
- **GIVEN** an index, a memory and Conversations of the person
- **WHEN** a comparison runs
- **THEN** they are as they were, and its Runs are not among those of the Owner

#### Scenario: Only the passages found
- **WHEN** a question is asked
- **THEN** the Tool that reads whole documents is not offered

#### Scenario: Document that cannot be indexed
- **WHEN** a document of the folder fails for one of the chunkings
- **THEN** the comparison ends with an error that names it, before any question

### Requirement: Numbers of a comparison
For each chunking the comparison SHALL give the four numbers of R11: answers with the expected value, Citations that support it, Citations of the right document that do not, Segments indexed. An answer whose Citations do not support its value SHALL NOT be counted among the supported ones. A whole row quoted SHALL NOT count as the value given in the answer.

#### Scenario: Four numbers (AC12)
- **GIVEN** at least eight questions on tables and two chunkings
- **WHEN** the comparison ends
- **THEN** it gives the four numbers for each chunking

#### Scenario: Right value, wrong proof (AC13)
- **WHEN** an answer has the expected value and quotes from the right document only the row of another value
- **THEN** it counts among the right answers and among the Citations that do not support, and not among the answers right and supported

#### Scenario: Other row in the answer
- **WHEN** an answer says `95 km` and quotes the row that also holds the expected `115 km`
- **THEN** it is not counted as right

#### Scenario: Chunking that loses the headings
- **GIVEN** a long table cut by `fixed` and by `table`
- **WHEN** the same cells are asked
- **THEN** the numbers show the difference between the two

### Requirement: Where a value was lost
Beside the four numbers the comparison SHALL give, for each chunking: answers right and supported, Citations not verified or of another document, cells whole in one of all the Segments, cells whole in one of those the question itself finds, and tokens. It SHALL then give one line for each question, with the outcome of each chunking.

#### Scenario: Lost by the search
- **GIVEN** a cell whole in a Segment that a search with the words of the question does not find
- **WHEN** the comparison ends
- **THEN** it counts among the cells whole and not among those found

#### Scenario: Run that fails
- **WHEN** the Run of a question ends in an error
- **THEN** its line says so, it counts as not right, the other questions go on, and the comparison is said to be not complete

### Requirement: Questions on cells
The questions SHALL be read from a file with one JSON object a line, in the shape of the course's: `id`, `question`, `cell` and `accept`, alternatives each made of texts that must all be in the answer. A file that cannot be read so SHALL be an error that names the line, before anything is sent.

#### Scenario: File of the course
- **WHEN** the course's file is given
- **THEN** its twelve questions are read as they are

#### Scenario: Alternatives
- **GIVEN** `accept` with `["catena", "corona"]` and `["trasmissione"]`
- **WHEN** the answer has `catena` but neither `corona` nor `trasmissione`
- **THEN** it is not right

#### Scenario: Line that is not valid
- **WHEN** the third line has no `cell`
- **THEN** the error names line 3

### Requirement: Corpus of the comparison
The project SHALL hold a corpus of its own for the comparison, apart from the cases of the suite: PDFs with a ruled table that goes on over a page, columns, a table without borders and an image with a caption; what a Reading of each page gives; at least ten questions, none used elsewhere. The documents and questions of the course SHALL NOT be copied into the project.

#### Scenario: Repeatable without a key (AC12)
- **WHEN** the tests run without network
- **THEN** the comparison runs on this corpus and gives the four numbers for at least two chunkings

#### Scenario: Apart from the suite
- **WHEN** the suite runs
- **THEN** its cases are those of before

### Requirement: Rule that chooses the chunking
The choice SHALL follow a rule written before the live comparison, on both corpora together. Most answers right and supported wins; chunkings within one question of the best are equal, and among these it goes to most cells whole in a Segment found, then to fewest tokens, then to the one in use. The result SHALL stand whatever it is. A simulated comparison SHALL NOT decide.

#### Scenario: Difference of one question
- **GIVEN** two chunkings with 18 and 17 answers right and supported, and 15 and 19 cells found
- **WHEN** the rule is applied
- **THEN** the second is chosen

#### Scenario: Live comparison refused
- **WHEN** the person does not consent to the live comparison
- **THEN** the chunking stays `recursive` 800/100 and the report says that it was not measured live

### Requirement: Report of the comparison
The repository of the code SHALL hold a report with date, model, numbers of both corpora, rule, choice with its reasons, and limits (R11). Of the course's documents it SHALL hold only the identifiers of the questions and the numbers. Each live comparison SHALL also leave a new file with its Runs whole, not versioned and apart from the reports of the suite. The live run SHALL be recorded, and not repeated for a better result.

#### Scenario: Choice explained (AC12)
- **WHEN** the report is read
- **THEN** it has the four numbers for each chunking, and the chosen one follows from them by the rule

#### Scenario: Interrupted
- **WHEN** a live comparison is interrupted
- **THEN** its file holds the Runs done so far and says that it is not complete

#### Scenario: Evaluations of the page
- **GIVEN** the file of a live comparison
- **WHEN** the reports of the suite are listed
- **THEN** it is not among them
