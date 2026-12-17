# approval Specification

## Purpose
Makes sure that no critical action happens unless a person has seen its real effect and said yes, and that a denial is told as it is.

## Requirements

### Requirement: Critical calls need approval
Every critical call SHALL need an Approval before it runs, enforced by the program and not by instructions to the model (R5). Read-only and side-effect calls SHALL run without asking. A call whose Risk level is not known SHALL need an Approval.

#### Scenario: Critical call not approved (AC3)
- **WHEN** the model asks for a message and the person does not approve
- **THEN** no message is sent

#### Scenario: Critical call approved (AC3)
- **WHEN** the model asks for a message and the person approves
- **THEN** exactly one message is sent

#### Scenario: Other calls run without asking
- **WHEN** the model asks for a search, a note or a reminder
- **THEN** it runs and nobody is asked

#### Scenario: One approval per call
- **WHEN** the model asks for two messages in one answer
- **THEN** the person is asked twice, once for each

### Requirement: Only calls that can succeed are asked about
A critical call SHALL be checked and its recipient found before asking (ADR-0006). A call that fails the check SHALL become an error outcome without asking.

#### Scenario: Ambiguous recipient not asked about
- **WHEN** the model asks for a message to a name matching two Contacts
- **THEN** nobody is asked
- **AND** the model receives the error with the candidates

### Requirement: The person sees the real effect
The question SHALL show the action, the recipient's full name, channel and address, and the whole text, each line of the text marked so that it cannot be taken for the question itself. It SHALL be written apart from the answer, on standard error.

#### Scenario: Question for a message
- **GIVEN** a message to `marta` with the text `Arrivo alle 8`
- **WHEN** the person is asked
- **THEN** the question shows `Marta Rossi`, `telegram`, `@marta_rossi` and `Arrivo alle 8`

#### Scenario: Text imitating the question
- **GIVEN** a text with a line equal to the question's own wording
- **WHEN** the person is asked
- **THEN** that line appears with the mark of the text lines

### Requirement: Only an explicit yes approves
Only `y`, `yes`, `s`, `si` or `sì`, ignoring case and surrounding spaces, SHALL approve. Anything else SHALL deny, without asking again. What was typed before the question appeared SHALL be discarded: it never approves. Where the platform gives no way to discard it (Python without `termios`, as on Windows), this does not hold, and the documentation SHALL say so.

#### Scenario: Answers that approve
- **WHEN** the person types `s`, `Sì` or `YES`
- **THEN** the call is approved

#### Scenario: Answers that deny
- **WHEN** the person types nothing, `n`, `forse` or `sure`
- **THEN** the call is denied after one question

#### Scenario: Question interrupted
- **WHEN** the person closes the input or interrupts the question
- **THEN** the call is denied
- **AND** the Turn goes on to its answer

#### Scenario: Answer typed before the question
- **GIVEN** the person typed `s` and Enter while the model was still answering
- **WHEN** the question appears and the person then closes the input
- **THEN** the call is denied

### Requirement: No approval without a terminal
When standard input or standard error is not a terminal, every critical call SHALL be denied without reading the input, and a line on standard error SHALL say so. No option SHALL approve automatically.

#### Scenario: Yes from a pipe
- **GIVEN** standard input is a pipe holding `s`
- **WHEN** the model asks for a message
- **THEN** the call is denied and no message is sent
- **AND** standard error says that approval needs a terminal

#### Scenario: Question nobody can see
- **GIVEN** standard input is a terminal and standard error is redirected to a file
- **WHEN** the model asks for a message
- **THEN** the call is denied without reading the input and no message is sent

### Requirement: A denial is an outcome
A denied call SHALL have the outcome error `DENIED`, told to the model as an action the person did not approve and that did not happen (R6). The Turn SHALL go on to its answer.

#### Scenario: Denial reaches the answer (AC4)
- **GIVEN** a message that the person denies
- **WHEN** the Turn runs
- **THEN** the outcome's error is `DENIED`
- **AND** the second request tells the model that the action was not performed
- **AND** the Turn ends with the model's answer
