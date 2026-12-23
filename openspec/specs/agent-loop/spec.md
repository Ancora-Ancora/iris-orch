# agent-loop Specification

## Purpose
The agent loop lets IRIS pursue a request on its own: it proposes, runs and feeds back Tool calls over several Turns, and always stops for one recorded Stop reason, with a trace of every Turn.

## Requirements

### Requirement: The loop pursues a request
A Run SHALL send the request with every registered Tool, handle the calls the model proposes, give their outcomes back to the model with the earlier messages, and repeat with a new Turn until the Run stops (R1). A Turn SHALL be one request to the model, the calls it proposes and their outcomes. What the model receives is the Context built for that request, as `context` says.

#### Scenario: Task of two steps (AC1)
- **GIVEN** a model that asks for a search, then for a note on its result, then answers
- **WHEN** a Run starts with a request
- **THEN** the search runs before the note, with no question to the person
- **AND** the Run has 3 Turns and stops as completed with the model's answer

#### Scenario: Earlier turns stay in the conversation
- **GIVEN** a model that asks for a Tool in two Turns, with results below the result threshold
- **WHEN** the third request is sent
- **THEN** it holds, in order, the identity, the request, both answers with their calls and both calls' outcomes

#### Scenario: Answer without calls at once
- **WHEN** the model answers the first request without calls and with finish reason `stop`
- **THEN** the Run has 1 Turn and stops as completed, and its final answer is the model's text

### Requirement: The model proposes, the loop decides
The loop SHALL hold no condition on the content of the person's request: which Tool runs and when is proposed by the model only; the loop decides only whether a proposed call runs (checks, Approval, limits) and when the Run stops (R2).

#### Scenario: Same request, different proposals (AC7)
- **GIVEN** the same request and two scripted models proposing different Tools
- **WHEN** a Run starts with each
- **THEN** each Run runs exactly the Tools its model proposed

### Requirement: Calls of a turn
The calls of a Turn SHALL be handled each on its own, in the order proposed, with the rules of the single Turn: at most 8 run, arguments checked first, a critical call only on a person's Approval, a failure or Denial being an outcome. A Denial SHALL NOT stop the calls after it in the same Turn.

#### Scenario: Critical call proposed inside the loop (AC5)
- **GIVEN** a model that proposes a message in its second Turn
- **WHEN** the person is asked and does not approve
- **THEN** no message is sent and the call's outcome is a Denial

#### Scenario: Calls after a denied one
- **GIVEN** a Turn proposing a message, a note and a second message
- **WHEN** the person denies the first message and approves the second
- **THEN** the note is saved, the second message is sent and the first is not

#### Scenario: Failing tool inside the loop
- **GIVEN** a Tool that fails while running
- **WHEN** the model proposes it and then answers
- **THEN** the next request holds its error and the Run goes on

#### Scenario: Truncated answer with calls
- **GIVEN** an answer with calls whose finish reason is `length`
- **WHEN** the Turn is handled
- **THEN** none of its calls runs, each outcome says the request was incomplete and the Run goes on

### Requirement: Stop reasons
Every Run SHALL end with exactly one Stop reason among completed, max turns, max time, max cost, error and denied, recorded in the Run (R3).

#### Scenario: Every stop reason reachable (AC3)
- **WHEN** scripted Runs reach an answer, the turn limit, the time limit, the token limit, a provider failure and a Denial
- **THEN** their Stop reasons are completed, max turns, max time, max cost, error and denied

### Requirement: Limits of a run
Before every request to the model, the Run SHALL check its limits: the number of Turns already done (always on, default 8), the seconds since it started, and the input plus output tokens used so far (both off by default). A limit reached SHALL stop the Run with its own Stop reason, without sending the request. A request already sent is never interrupted (R4).

#### Scenario: The loop always stops (AC2)
- **GIVEN** a turn limit of 3 and a model that always asks for a Tool that succeeds
- **WHEN** a Run starts
- **THEN** it has 3 Turns, the Tool ran 3 times and the Run stops as max turns

#### Scenario: Calls of the last turn run
- **GIVEN** a turn limit of 1 and a model that asks for a search
- **WHEN** a Run starts
- **THEN** the search runs, no second request is sent and the Run stops as max turns

#### Scenario: Time limit with a simulated clock (AC3)
- **GIVEN** a limit of 60 seconds and a clock that is 61 seconds past the start before the second request
- **WHEN** a Run starts with a model that asks for a Tool
- **THEN** the Run has 1 Turn and stops as max time

#### Scenario: Token limit with simulated usage (AC3)
- **GIVEN** a limit of 1000 tokens and a model whose first answer used 900 input and 200 output tokens
- **WHEN** a Run starts with a model that asks for a Tool
- **THEN** the Run has 1 Turn and stops as max cost

#### Scenario: Time and tokens off by default
- **GIVEN** no time or token limit and a model that answers at its fifth Turn after using 1 000 000 tokens in 3 hours of simulated clock
- **WHEN** a Run starts
- **THEN** the Run stops as completed

### Requirement: Denial inside the loop
After a Turn with at least one Denial, the Run SHALL send one more request with the conversation and no Tool, take its text as the final answer and stop as denied; calls approved or run in that Turn stay done and traced. The request SHALL be skipped when the time or token limit is already reached; the turn limit does not skip it. A request that fails, or an answer without visible text, SHALL give a fixed final answer that says the action was not performed.

#### Scenario: Denied action is declared not done (AC6)
- **GIVEN** a model that proposes a message, then answers "Non l'ho inviato"
- **WHEN** the person denies the message
- **THEN** the last request offered no Tool, the final answer is the model's text and the Run stops as denied

#### Scenario: Denial at the last allowed turn
- **GIVEN** a turn limit of 1 and a model that proposes a message the person denies
- **WHEN** a Run starts
- **THEN** one more request without Tools is sent and the Run stops as denied

#### Scenario: Final request after a denial fails
- **GIVEN** a Denial and a provider that fails at the request that follows
- **WHEN** the Run ends
- **THEN** it stops as denied and the final answer says that the action was not performed

### Requirement: Final answer written by the program
When the Run stops for a limit, an error or an incomplete answer, the final answer SHALL be written by the program, in English: a first line saying the Run stopped before finishing and why, then one line per call of the Run with its outcome, done, denied or failed. It SHALL NOT claim anything the outcomes do not confirm (R7).

#### Scenario: Stopped by the turn limit
- **GIVEN** a turn limit of 2 and a model that always asks for a search
- **WHEN** the Run stops
- **THEN** the final answer starts with "I stopped before finishing" and names the limit of 2 turns
- **AND** it lists both searches as done

#### Scenario: Answer without text
- **WHEN** the model answers without calls and without visible text
- **THEN** the Run stops as completed and the final answer is the program's list of the calls with their outcomes

### Requirement: Unrecoverable errors
A provider failure at any request SHALL end the Run as an error, keeping the Turns already done, with the failure in one line as stop detail; the Run SHALL NOT raise it. An answer without calls whose finish reason is `length`, `content_filter` or `other` SHALL end the Run as an error too, with the reason in the stop detail and the visible partial text after the first line of the final answer. An interruption by the person SHALL still stop the program.

#### Scenario: Provider fails at the third turn
- **GIVEN** a model that asks for a note, then a search, then fails
- **WHEN** a Run starts
- **THEN** the Run stops as error with 2 Turns, the note stays saved and the stop detail holds the failure
- **AND** the final answer lists the note and the search as done

#### Scenario: Truncated answer without calls
- **GIVEN** a model that answers without calls and with finish reason `length`
- **WHEN** a Run starts
- **THEN** the Run stops as error, the stop detail names `length` and the final answer says the answer was incomplete, followed by the partial text

### Requirement: Trace of a run
The Run SHALL record each Turn with its number from 1, the calls proposed, their outcomes in the same order, the model's text or nothing, its token usage and finish reason; and, for the Run, a `run_id`, the Turns, the final answer, the Stop reason, an optional stop detail, the total token usage and start and end times with UTC offset from an injectable clock (R6).

#### Scenario: Trace rebuilds the run (AC4)
- **WHEN** a Run of two Turns ends
- **THEN** each Turn holds its proposed calls, their outcomes, the model's text and its usage
- **AND** the Run's usage is the sum of its Turns'

#### Scenario: Distinct runs (AC8)
- **WHEN** two Runs end
- **THEN** their `run_id`s differ and each duration is its end time minus its start time

#### Scenario: Times from the injected clock
- **GIVEN** a clock fixed at 2026-12-18 10:00:00+01:00
- **WHEN** a Run ends
- **THEN** its start and end times are that instant with offset +01:00

### Requirement: Live runs of the loop
A Live run SHALL exist, apart from the tests, for a task of two steps and for a denied message inside the loop, through each Provider with credentials. Its outcome and trace SHALL be recorded.

#### Scenario: Live loop runs stay out of the tests
- **WHEN** the test suite runs with its defaults
- **THEN** neither Live run is executed
- **AND** both are available for each Provider when Live runs are requested

### Requirement: Context over budget in a run
When the Context of a request does not fit the Context budget, not even after a compaction and a Restart, the Run SHALL NOT send it and SHALL stop as error, keeping the Turns already done, with the tokens needed and the budget in the stop detail and the program's final answer. At the request that follows a Denial the Run SHALL stop as denied instead, with the fixed final answer.

#### Scenario: Budget exceeded at the first request (AC8)
- **GIVEN** an identity larger than the Context budget
- **WHEN** a Run starts
- **THEN** no request is sent and the Run stops as error with 0 Turns
- **AND** the final answer says that the context does not fit and that no action was taken

#### Scenario: Budget exceeded after some turns
- **GIVEN** a Run that saved a note and whose second request does not fit the budget, not even from a clean Context
- **WHEN** the Run ends
- **THEN** it stops as error with 1 Turn, the note stays saved and the final answer lists it as done

#### Scenario: Budget exceeded after a denial
- **GIVEN** a denied message, and a budget that the final request does not fit, not even from a clean Context
- **WHEN** the Run ends
- **THEN** no further request is sent, the Run stops as denied and the final answer says that the action was not performed

### Requirement: Run budget in the loop
A loop given a Run budget SHALL charge it with every answer of the model and ask it before every request. When it is used up the Run SHALL stop as max cost with the reason, without sending the request (R14). After a Denial with the budget used up the last request SHALL be skipped, as for the other limits. Without a budget nothing changes.

#### Scenario: Limit in money reached (AC16)
- **GIVEN** a limit of 0.0002, sample prices and a model that always asks for a Tool with a fixed usage of 0.00014
- **WHEN** a Run starts
- **THEN** it stops as max cost after two requests, the budget tells the limit in money, and the cost is the sum done by hand

#### Scenario: Budget shared and used up by another
- **GIVEN** a budget that another component used up
- **WHEN** a Run starts
- **THEN** no request is sent and it stops as max cost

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
