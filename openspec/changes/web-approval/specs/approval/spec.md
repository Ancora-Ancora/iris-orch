## MODIFIED Requirements

### Requirement: No approval without a terminal
In a command run at a terminal, when standard input or standard error is not a terminal, every critical call SHALL be denied without reading the input, and a line on standard error SHALL say so. No option SHALL approve automatically. The page of the Conversation is the only other place where a person approves (ADR-0008); a Run with neither SHALL deny every critical call.

#### Scenario: Yes from a pipe
- **GIVEN** standard input is a pipe holding `s`
- **WHEN** the model asks for a message
- **THEN** the call is denied and no message is sent
- **AND** standard error says that approval needs a terminal

#### Scenario: Question nobody can see
- **GIVEN** standard input is a terminal and standard error is redirected to a file
- **WHEN** the model asks for a message
- **THEN** the call is denied without reading the input and no message is sent

#### Scenario: Page server not at a terminal
- **GIVEN** the page server started with standard input not a terminal
- **WHEN** a Run started from the page asks for a message
- **THEN** the question is asked in the page, and nothing is read from standard input

## ADDED Requirements

### Requirement: Approval in the page
A critical call of a Run started from the page SHALL be asked in the page, on the same real effect as at the terminal: the recipient's full name, channel, address and whole text. Only the person's explicit yes in the page SHALL approve it, and one yes SHALL approve only the call shown.

#### Scenario: Yes in the page (ADR-0008)
- **GIVEN** a Run started from the page that asks for a message to `marta`
- **WHEN** the person chooses `Invia a Marta`
- **THEN** exactly one message to Marta Rossi enters the Outbox

#### Scenario: No in the page
- **GIVEN** a Run started from the page that asks for a message
- **WHEN** the person chooses `Non inviare`
- **THEN** no message is sent and the outcome's error is `DENIED`
