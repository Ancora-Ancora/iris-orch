# cli Specification

## Purpose

The command line is IRIS's minimal entry point: it asks the model one question, with the configured identity, and prints the answer, with no orchestration in between.

## Requirements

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

### Requirement: Command-line options
The entry point SHALL accept `--model` and `--identity` to override the configured model and identity for one run, and `--verbose` to print, after the answer, one line on standard error of the form `[provider=<provider> model=<model> identity=<file> tokens in=<n> out=<n> finish=<reason>]`, where `<provider>` is the name of the provider selected by configuration.

#### Scenario: Verbose line
- **GIVEN** a provider answering with 12 input tokens, 5 output tokens and finish reason `stop`
- **WHEN** the entry point runs with `--verbose` and the default provider, identity and model
- **THEN** standard output holds only the answer
- **AND** standard error holds `[provider=openai model=gpt-6-luna identity=SOUL.md tokens in=12 out=5 finish=stop]`

#### Scenario: Verbose line names the selected provider
- **GIVEN** the configured provider is `anthropic` and no model is configured
- **WHEN** the entry point runs with `--verbose`
- **THEN** the line on standard error starts with `[provider=anthropic model=claude-opus-5-5 `

#### Scenario: Model override
- **WHEN** the entry point runs with `--model gpt-6.1-sol`
- **THEN** the request names the model `gpt-6.1-sol`

#### Scenario: Identity override
- **WHEN** the entry point runs with `--identity tests/fixtures/identity_b.md`
- **THEN** the system message holds that file's content

### Requirement: Non-stop finish is not an error
An answer whose finish reason is not `stop` SHALL still be printed with exit code 0; the finish reason is visible with `--verbose`.

#### Scenario: Truncated answer
- **GIVEN** a provider answering with finish reason `length`
- **WHEN** the entry point runs with `--verbose`
- **THEN** the partial answer is printed
- **AND** the verbose line shows `finish=length`
- **AND** the exit code is 0

### Requirement: Errors without stack traces
A missing question SHALL be a usage error with exit code 2; a configuration, identity or provider error SHALL print one line on standard error with exit code 1, without a stack trace.

#### Scenario: Missing question
- **WHEN** the entry point runs with no question
- **THEN** a usage message is printed and the exit code is 2

#### Scenario: Provider failure
- **GIVEN** the provider fails the call
- **WHEN** the entry point runs
- **THEN** standard error holds one line describing the error, with no stack trace
- **AND** the exit code is 1

### Requirement: Ask for a structured answer
`python -m iris.structured_hello "<question>"` SHALL ask the model through the configured provider for an agent's answer (a message, its Proposed actions, whether approval is needed) and print the validated value on standard output as one JSON object and nothing else.

#### Scenario: Structured answer printed
- **GIVEN** a configured provider that answers with a conforming agent's answer
- **WHEN** `python -m iris.structured_hello "Ricordami di chiamare Marta domani alle 10"` runs
- **THEN** standard output is one JSON object with `message`, `actions` and `needs_approval`, accented letters intact
- **AND** the exit code is 0

#### Scenario: Corrected answer printed
- **GIVEN** a provider that answers first with malformed output, then with a conforming answer
- **WHEN** the command runs
- **THEN** standard output holds only the conforming answer
- **AND** the exit code is 0

### Requirement: Context of a structured question
The request SHALL hold one system message with the identity, the instructions for the answer's shape and the current local date and time with its UTC offset and weekday, followed by the question as user message.

#### Scenario: System message content
- **GIVEN** the current time is Tuesday 2026-12-15 22:00 at offset +01:00
- **WHEN** the command runs
- **THEN** the system message starts with the identity file's content
- **AND** it names the fields of the answer
- **AND** it holds `2026-12-15T22:00:00+01:00` and `Tuesday`

### Requirement: Options of the structured command
The command SHALL accept `--model` and `--identity` as `llm_hello` does, `--max-attempts` for the total number of attempts (2 by default), and `--verbose` to print on standard error the provider, model and identity, then the log line of each attempt.

#### Scenario: Attempts limit from the command line
- **GIVEN** a provider that always answers with malformed output
- **WHEN** the command runs with `--max-attempts 3`
- **THEN** exactly three requests are sent

#### Scenario: Invalid attempts limit
- **WHEN** the command runs with `--max-attempts 0` or a value that is not a number
- **THEN** a usage message is printed and the exit code is 2
- **AND** no request is sent

#### Scenario: Verbose structured command
- **GIVEN** a provider that answers first with malformed output, then with a conforming answer
- **WHEN** the command runs with `--verbose`
- **THEN** standard error holds one line with provider, model and identity, then one line per attempt
- **AND** standard output holds only the JSON object

#### Scenario: Quiet by default
- **WHEN** the command succeeds without `--verbose`
- **THEN** standard error is empty

### Requirement: Failure of the structured command
When no valid answer is obtained within the limit, the command SHALL print one line on standard error with the number of attempts, the last error and the tokens spent, plus the last answer's finish reason when it is not `stop` (a truncated or refused answer), print nothing on standard output and exit with code 1. Other errors SHALL behave as for `llm_hello`.

#### Scenario: Attempts exhausted
- **GIVEN** a provider that always answers with malformed output
- **WHEN** the command runs
- **THEN** standard output is empty
- **AND** standard error is one `iris: ` line with the attempts, the last error and the token totals
- **AND** when the last answer was truncated or refused, that line names its finish reason
- **AND** the exit code is 1

#### Scenario: Configuration or provider error
- **WHEN** the provider fails, or the configuration or the identity is invalid
- **THEN** one `iris: ` line is printed on standard error, without a stack trace
- **AND** the exit code is 1

### Requirement: Ask with tools
`python -m iris.tools_hello "<request>"` SHALL run one Turn through the configured provider with IRIS's Tools on a new Mock store, and print only the answer on standard output.

#### Scenario: Reminder asked for
- **GIVEN** a provider that asks for a reminder and then answers
- **WHEN** the command runs
- **THEN** standard output holds only the answer
- **AND** the exit code is 0

#### Scenario: Message denied
- **GIVEN** a provider that asks for a message and then answers
- **WHEN** the command runs and the person answers `n`
- **THEN** the answer is printed, the effects hold no message and the exit code is 0

### Requirement: Context of a request with tools
The request SHALL hold one system message with the identity and the current local date and time with its UTC offset and weekday, followed by the request as user message.

#### Scenario: System message of a request with tools
- **GIVEN** the current time is Thursday 2026-12-17 22:00 at offset +01:00
- **WHEN** the command runs
- **THEN** the system message starts with the identity file's content
- **AND** it holds `2026-12-17T22:00:00+01:00` and `Thursday`

### Requirement: Effects always shown
After the Turn, the command SHALL print on standard error what the run added to the Mock store (notes, reminders, messages), or that there were no effects, and that these effects are simulated and not kept. It SHALL do so also when the Turn fails. The answer SHALL NOT be able to hide or change these lines: its control characters other than line feed and tab, and its other refused invisible characters, SHALL be printed as spaces.

#### Scenario: Effects of a run
- **WHEN** a run saves a note and sends an approved message
- **THEN** standard error lists both, with the message's recipient, and says they are simulated and not kept

#### Scenario: Read-only run
- **WHEN** a run only searches
- **THEN** standard error says that there were no effects

#### Scenario: Failure after an action
- **GIVEN** a message approved and sent, and a provider that fails at the second request
- **WHEN** the command runs
- **THEN** standard error lists the message and holds one `iris: ` line with the failure
- **AND** standard output is empty and the exit code is 1

#### Scenario: Answer with control characters
- **GIVEN** a run that saved a note and an answer holding terminal codes that move the cursor up and clear the screen
- **WHEN** the command prints the answer
- **THEN** the codes are printed without their control characters and the lines of the effects stay

### Requirement: Options of the command with tools
The command SHALL accept `--model` and `--identity` as `llm_hello` does, `--nega` to deny every critical call without asking, and `--verbose` to print on standard error the provider, model and identity, then one line per call. It SHALL have no option that approves.

#### Scenario: Deny without asking
- **GIVEN** a provider that asks for a message
- **WHEN** the command runs with `--nega`
- **THEN** nobody is asked and no message is sent
- **AND** the exit code is 0

#### Scenario: Verbose command with tools
- **WHEN** the command runs with `--verbose` and the model asks for one Tool
- **THEN** standard error holds a line with provider, model and identity and a line naming the Tool and its result
- **AND** standard output holds only the answer

### Requirement: Errors of the command with tools
A missing request SHALL be a usage error with exit code 2. A configuration, identity or provider error SHALL print one `iris: ` line on standard error with exit code 1, without a stack trace.

#### Scenario: Missing request
- **WHEN** the command runs with no request
- **THEN** a usage message is printed and the exit code is 2

#### Scenario: Provider failure at the first request
- **WHEN** the provider fails at the first request
- **THEN** one `iris: ` line is printed on standard error and the exit code is 1

### Requirement: Tools demo without a key
`python -m iris.demo_strumenti` SHALL show a Turn with a simulated model, without network or credentials: by default a denied message, with `approva` an approved one, with `lettura` a search, with `errore` a Tool error, with `segnaposto` the placeholder `recall`, with `chiedi` a message for which the person at the terminal is really asked. Except for `chiedi`, the answer to the question is simulated and shown.

#### Scenario: Denied message shown
- **WHEN** the command runs with no argument
- **THEN** it shows the five Tools offered at the first request and none at the second, the outcome `DENIED` and 0 messages sent
- **AND** the exit code is 0

#### Scenario: Approved message shown
- **WHEN** the command runs with `approva`
- **THEN** it shows the question and 1 message sent

#### Scenario: Read-only tool shown
- **WHEN** the command runs with `lettura`
- **THEN** it shows the search's outcome and no question

#### Scenario: Error and placeholder shown
- **WHEN** the command runs with `errore` or `segnaposto`
- **THEN** it shows respectively the error of a reminder due `domani` and the empty result of `recall`

#### Scenario: Question to the person
- **GIVEN** a terminal
- **WHEN** the command runs with `chiedi` and the person answers `s`
- **THEN** it shows 1 message sent, and 0 with any other answer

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

### Requirement: Progress of a run
While the Run goes on, the command SHALL print on standard error one line per Turn as it ends, naming its number and each call with its outcome (`turn 2: save_note done`) or `answer` when it had no call; then `stop: <stop reason>`, with the stop detail when there is one; then the effects on the Mock store as `tools_hello` does, also when the Run fails.

#### Scenario: Lines of a run
- **GIVEN** a provider that asks for a search, then for a note, then answers
- **WHEN** the command runs
- **THEN** standard error holds `turn 1: search_web done`, `turn 2: save_note done`, `turn 3: answer` and `stop: completed`, in this order
- **AND** it lists the note among the effects

### Requirement: Exit code of a run
The command SHALL exit with 0 when the Run stops as completed, max turns, max time, max cost or denied, and with 1 when it stops as error, after printing the final answer and the lines of the Run. A configuration or identity error SHALL print one `iris: ` line with exit code 1 and start no Run; a missing request SHALL be a usage error with exit code 2.

#### Scenario: Run stopped by a limit
- **WHEN** the Run stops as max turns
- **THEN** the program's final answer is printed and the exit code is 0

#### Scenario: Run ended by a provider failure
- **WHEN** the provider fails at the second request
- **THEN** the final answer and `stop: error` with the failure are printed and the exit code is 1

#### Scenario: Invalid limit on the command line
- **WHEN** the command runs with `--max-turns 0`
- **THEN** one `iris: ` line is printed, no request is sent and the exit code is 1

### Requirement: Options of the run command
The command SHALL accept `--model`, `--identity`, `--nega` and `--verbose` as `tools_hello` does (with `--verbose` also printing the `run_id`), `--max-turns`, `--max-seconds` and `--max-tokens` over the limit settings, and `--trace` to print on standard error the whole Run as JSON. It SHALL have no option that approves.

#### Scenario: Trace of the run
- **WHEN** the command runs with `--trace`
- **THEN** standard error holds a JSON object with the `run_id`, the Turns with their calls and outcomes, the Stop reason, the usage and the start and end times
- **AND** standard output holds only the final answer

#### Scenario: Turn limit from the command line
- **GIVEN** a provider that always asks for a search
- **WHEN** the command runs with `--max-turns 2`
- **THEN** two searches run and standard error holds `stop: max_turns`

#### Scenario: Deny without asking in a run
- **GIVEN** a provider that asks for a message
- **WHEN** the command runs with `--nega`
- **THEN** nobody is asked, no message is sent and standard error holds `stop: denied`

### Requirement: Loop demo without a key
`python -m iris.demo_ciclo` SHALL show a Run with a scripted model, without network or credentials, printing each request, each Turn and the Stop reason: by default a task of two steps; `limite` a model that never stops asking (turn limit 3); `diniego` a denied message; `errore` a provider failure; `tempo` a simulated clock past the time limit; `costo` a simulated usage past the token limit; `chiedi` a message for which the person at the terminal is really asked.

#### Scenario: Two-step task shown
- **WHEN** the command runs with no argument
- **THEN** it shows a search, then a note, 3 Turns and `completed`
- **AND** the exit code is 0

#### Scenario: Each stop reason shown
- **WHEN** the command runs with `limite`, `diniego`, `errore`, `tempo` or `costo`
- **THEN** it shows respectively `max_turns` after 3 Turns, `denied`, `error`, `max_time` and `max_cost`, each with the final answer

#### Scenario: Question to the person in the loop demo
- **GIVEN** a terminal
- **WHEN** the command runs with `chiedi` and the person answers `s`
- **THEN** it shows 1 message sent and `completed`, and with any other answer 0 messages and `denied`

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
