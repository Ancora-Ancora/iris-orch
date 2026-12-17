# Spec Delta

## ADDED Requirements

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
