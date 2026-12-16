# Spec Delta

## ADDED Requirements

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
