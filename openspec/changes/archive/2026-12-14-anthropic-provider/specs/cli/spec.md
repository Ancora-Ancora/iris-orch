# Spec Delta

## MODIFIED Requirements

### Requirement: Ask one question from the command line
`python -m iris.llm_hello "<question>"` SHALL send the identity and the question to the model in one request and print the answer's content on standard output as returned, with no intermediate processing (R1).

#### Scenario: Answer printed (AC1)
- **GIVEN** a configured provider that answers "Ciao"
- **WHEN** `python -m iris.llm_hello "Chi sei?"` runs
- **THEN** standard output is the answer's content
- **AND** exactly one request was sent, holding the identity as system message and the question as user message
- **AND** the exit code is 0

#### Scenario: Live answer (AC1)
- **GIVEN** real credentials for a provider
- **WHEN** a question is asked in a live run through that provider
- **THEN** a non-empty answer is printed
- **AND** the run's provider, model and outcome are recorded

#### Scenario: Live runs per provider
- **GIVEN** credentials for one provider and none for the other
- **WHEN** the live runs are started
- **THEN** they run for the provider with credentials
- **AND** they are skipped, not failed, for the provider without
