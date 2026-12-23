# agent-loop

## ADDED Requirements

### Requirement: Framework behind the loop
The cycle SHALL be run by the agent of the framework, reached only through `AgentLoop.run(user_message) -> AgentRun` (R1, ADR-0014). Every other requirement of this capability SHALL hold unchanged, with each configured Provider (R2, R3).

#### Scenario: Same outcomes of the suite (AC1)
- **GIVEN** the report of the suite written by the hand-written cycle
- **WHEN** the suite runs on the framework
- **THEN** every case has the same outcome, Stop reason, Tools called and number of Turns

#### Scenario: Consumers untouched (AC2)
- **WHEN** the cycle is replaced
- **THEN** no file that builds an `AgentLoop` or reads an `AgentRun` is changed

#### Scenario: Claude in the loop
- **GIVEN** `IRIS_PROVIDER` is `anthropic`
- **WHEN** a Run is pursued
- **THEN** its requests go to the Anthropic Provider

### Requirement: Effects in the order proposed
The calls of a Turn SHALL take effect one at a time in the order the model proposed them, whatever the order or the threads in which the framework starts them (R2).

#### Scenario: Started together and backwards (AC17)
- **GIVEN** a Turn with two calls that the framework starts in parallel, the second first
- **WHEN** they are handled
- **THEN** the first call takes effect first, and each result answers its own call

### Requirement: Budget on the framework
No request SHALL reach the model once the Run budget is used up, also when a summary of the Context has just used it up (R2).

#### Scenario: Used up at the start (AC18)
- **GIVEN** a budget already used up
- **WHEN** a Run starts
- **THEN** it ends as `max_cost` with no request to the model

#### Scenario: Used up by a summary (AC18)
- **GIVEN** a budget that the summary before a request uses up
- **WHEN** the request is due
- **THEN** it is not sent and the Run ends as `max_cost`

### Requirement: No outside tracing
The framework SHALL send nothing of a Run to a tracing service, whatever the environment asks.

#### Scenario: Tracing asked for by the environment
- **GIVEN** `LANGSMITH_TRACING` is `true` with a key
- **WHEN** a Run is pursued
- **THEN** no tracer is active during it
