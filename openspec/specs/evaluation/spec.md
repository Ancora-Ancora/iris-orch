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
