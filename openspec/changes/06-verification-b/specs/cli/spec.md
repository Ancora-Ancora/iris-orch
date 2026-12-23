# cli

## ADDED Requirements

### Requirement: Suite command
`python -m iris.runtime.verification` SHALL run the cases of `evals/` with the simulated model, without network or credentials, print one line for each and one of totals, and write the report. `--dir` takes the cases from another folder; `--live` uses the configured model; `--trace` with the start of an identifier prints a Run of the reports. It SHALL exit with 1 when a case fails or cannot be read.

#### Scenario: Without network (AC1, AC8)
- **WHEN** it runs with no key
- **THEN** all cases pass and it prints outcomes, tokens and duration

#### Scenario: Broken case
- **GIVEN** `--dir` with a case that expects a wrong time
- **THEN** it prints the expectation not met in full and exits with 1

#### Scenario: Live (AC8)
- **WHEN** `--live` is given
- **THEN** the configured model is asked and the report names model and versions

### Requirement: Verification of a request
`iris.agent_hello --verify` SHALL ask the model for the completion marker and, after the Run, print on standard error the outcome of its verification and each failure. Answer and exit code SHALL NOT change.

#### Scenario: Declared but not done
- **GIVEN** a model that declares completion after a failed call
- **THEN** standard error says that the verification failed naming the Tool, and the answer has no marker

### Requirement: Verification demos without a key
`iris.demo_verifica percorso` SHALL show a right answer with a wrong path; `completamento` SHALL show a failed call declared done, a failed check with the judge never asked, and the same Run without marker, with a criterion failed and with all passed.

#### Scenario: Demos (AC2, AC9, AC12, AC13)
- **WHEN** they run without network
- **THEN** they show score 0.50, and the three outcomes with the number of requests to the judge
