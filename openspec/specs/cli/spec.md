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
