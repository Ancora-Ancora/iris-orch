# Spec Delta

## ADDED Requirements

### Requirement: Created documents at the terminal
`iris.agent_hello`, `iris.chat` and `iris.web` SHALL list on standard error, with the effects at their end, each Created document with its full path, apart from the simulated effects and said to be real files. They SHALL NOT say that there were no effects when one was created, also when the Run fails or is interrupted. `iris.chat` SHALL also say it as soon as the document is there.

#### Scenario: Document of a run
- **GIVEN** a scripted model that creates `riepilogo.pdf` and answers
- **WHEN** `iris.agent_hello` runs
- **THEN** standard error holds the full path of the file, not among the simulated effects, and does not say that there were no effects
- **AND** standard output holds only the answer

#### Scenario: Document refused
- **WHEN** the only call to `crea_documento` fails
- **THEN** no document is listed and the Turn's line says `crea_documento failed`

#### Scenario: Document created from the page
- **GIVEN** a document created in the page, and then a new Conversation
- **WHEN** the person presses Ctrl-C
- **THEN** its full path is listed

### Requirement: Workspace and documents demos without a key
`iris.demo_multimodale` SHALL accept `cartella`, which tries five paths on a Workspace of its own, one allowed and four refused with the reason, and `documenti`, which creates a PDF and a DOCX and then is refused the same name. Without an argument it SHALL do what it did. Neither SHALL need a key or the network, nor touch the files of the Owner.

#### Scenario: Five paths
- **WHEN** `cartella` runs
- **THEN** only `riepilogo.pdf` is allowed, the refused ones include a link with a harmless name, and the exit code is 0

#### Scenario: Two documents and a refusal
- **WHEN** `documenti` runs
- **THEN** it shows the text of the PDF and of the DOCX created, then the error for the same name, and the exit code is 0

#### Scenario: No argument
- **WHEN** the demo runs without an argument
- **THEN** its output is that of the Readings, as before

## MODIFIED Requirements

### Requirement: Page demo without a key
`python -m iris.demo_pagina` SHALL serve the same page with a simulated model, without credentials nor network, and say at start that the model is simulated. Its answers SHALL let the person see a search saved in a note, a reminder, a message asked and then sent or not according to the decision, a note and a message in the same Turn, a stop at a limit, an unreachable model, a Created document and a summary of older messages. It SHALL accept `--port`.

#### Scenario: Demo without credentials
- **GIVEN** no key and no network
- **WHEN** the demo runs and the person sends each request it suggests
- **THEN** each of those situations shows in the page

#### Scenario: Demo answer follows the decision
- **GIVEN** the demo's request to write to Marta
- **WHEN** the person chooses `Non inviare`
- **THEN** the simulated answer says that the message was not sent because the person chose so
