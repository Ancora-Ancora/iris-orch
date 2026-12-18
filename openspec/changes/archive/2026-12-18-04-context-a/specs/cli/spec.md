# Spec Delta

## ADDED Requirements

### Requirement: Measures of the context in a run
With `--verbose`, `agent_hello` SHALL print on standard error one line per request with its estimated tokens and the prefix reused, and after the Run one line with the number of requests, the peak and the total. With `--trace`, the JSON object SHALL hold the same measures under a key of their own, beside the Run's fields, which do not change. Without these options nothing about the Context is printed.

#### Scenario: Verbose measures
- **GIVEN** a Run of three requests
- **WHEN** the command runs with `--verbose`
- **THEN** standard error holds three lines with tokens and prefix reused and one with requests, peak and total

#### Scenario: Measures in the trace
- **WHEN** the command runs with `--trace`
- **THEN** the JSON object holds the Run's fields as before and a `context` key with each request's tokens and prefix reused, the peak and the total

#### Scenario: No measures by default
- **WHEN** the command runs without `--verbose` and `--trace`
- **THEN** no line about the Context is printed

### Requirement: Context demo without a key
`python -m iris.demo_contesto` SHALL show the Context at work with a scripted model, without network or credentials: `archivio` a huge report, its Excerpt, and the portion the model then reads to answer; `budget` a Context that does not fit. A missing or unknown scenario SHALL be a usage error with exit code 2.

#### Scenario: Archive shown
- **WHEN** the command runs with `archivio`
- **THEN** it shows the Excerpt with its reference and size, a `read_archive` call whose result holds the detail asked for, the size of each request and `completed`
- **AND** the exit code is 0

#### Scenario: Budget error shown
- **WHEN** the command runs with `budget`
- **THEN** it shows `error` with the tokens needed and the budget, and 0 requests sent to the model

## MODIFIED Requirements

### Requirement: Pursue a request
`python -m iris.agent_hello "<request>"` SHALL run one Run through the configured provider with IRIS's Tools on a new Mock store, its identity, the configured Context policy and the current local date and time at the start of the person's message, and print only the final answer on standard output.

#### Scenario: Task completed
- **GIVEN** a provider that asks for a search, then for a note, then answers
- **WHEN** the command runs
- **THEN** standard output holds only the final answer
- **AND** the exit code is 0

#### Scenario: Context over budget
- **GIVEN** `IRIS_CONTEXT_MAX_TOKENS` set to 10
- **WHEN** the command runs
- **THEN** no request is sent, the program's final answer and `stop: error` with the tokens needed and the budget are printed and the exit code is 1
