# web-app

## ADDED Requirements

### Requirement: Evaluations in the page
`Valutazioni` SHALL show the latest 20 reports of the suite, newest first, each with date, simulated or which model, cases passed, tokens and duration. A report opened SHALL show each case with its outcome, score, result and path apart, and the expectations not met. It SHALL be read only and name the command that runs the suite. A report that cannot be read SHALL be skipped, without hiding the others.

#### Scenario: Result and path apart (AC2)
- **GIVEN** a report with a case that passed on the result and failed on the path
- **WHEN** the person opens it
- **THEN** both are said, with the expectation not met

#### Scenario: No report yet
- **WHEN** the suite never ran
- **THEN** the view says what will be there and how to run it

#### Scenario: Report written while the page is open
- **WHEN** the suite ends in a terminal
- **THEN** its report appears first

## MODIFIED Requirements

### Requirement: Entries not yet available
An entry whose feature does not exist yet, and `Allega` in the box, SHALL be visible in its place, dimmed but legible (contrast at least 4.5 to 1), outside the order of the keyboard and with no effect when chosen. It SHALL say `Non ancora disponibile` on hover and to assistive technology. Only `Nuova conversazione`, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria`, `Esecuzioni`, `Valutazioni` and `Tema` are available.

#### Scenario: Entry chosen before its time
- **WHEN** the person clicks `Conoscenza`
- **THEN** nothing changes and the server receives nothing

#### Scenario: Read by assistive technology
- **WHEN** a screen reader reads the menu
- **THEN** it reads `Conoscenza` followed by `Non ancora disponibile`, and Tab never stops on it

### Requirement: Views of the page
The Conversation, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria`, `Esecuzioni` and `Valutazioni` SHALL be views of the one page, each with an address that reloading keeps and that the browser's Back returns to. An unknown address SHALL show the Conversation. Changing view SHALL NOT stop a Run, lose the text being written or stop the updates. The title at the top SHALL be the name of the view; for the Conversation, its first request, or `Nuova conversazione` when empty.

#### Scenario: Back to the Conversation
- **GIVEN** a text being written in the box
- **WHEN** the person opens `Posta in uscita` and then goes back with the browser
- **THEN** the Conversation is shown with the text still in the box

#### Scenario: View brought up to date
- **GIVEN** the page on `Archivio` and a Run in progress
- **WHEN** the Run saves a note
- **THEN** the note appears without any action of the person

#### Scenario: Unknown address
- **WHEN** the page is opened at an address that names no view
- **THEN** it shows the Conversation
