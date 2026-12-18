# Spec Delta

## ADDED Requirements

### Requirement: Pursue a request
`python -m iris.agent_hello "<request>"` SHALL run one Run through the configured provider with IRIS's Tools on a new Mock store, its identity and the current local date and time as in `tools_hello`, and print only the final answer on standard output.

#### Scenario: Task completed
- **GIVEN** a provider that asks for a search, then for a note, then answers
- **WHEN** the command runs
- **THEN** standard output holds only the final answer
- **AND** the exit code is 0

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
